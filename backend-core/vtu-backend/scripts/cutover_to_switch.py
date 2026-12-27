"""Bulk-flip active DataPlans to route through Central VTU Switch.

Supports both:
1. Direct Switch-supported upstream providers (smeplug, simplug, amigo, telecom_abode, etc.)
2. Plans currently pointing to provider='meledata' (maps MeleData's DataPlan.id -> Switch plan_code)

Usage (inside Coolify backend container):
    python -m scripts.cutover_to_switch --dry-run
    python -m scripts.cutover_to_switch
"""
import argparse
import os
import httpx

from app.core.database import SessionLocal
from app.models.data_plan import DataPlan

SUPPORTED_SWITCH_PROVIDERS = {
    "smeplug",
    "simplug",
    "autosync",
    "boltnet",
    "amigo",
    "telecom_abode",
    "bbkdata",
}


def fetch_meledata_id_to_switch_code() -> dict[str, str]:
    url = os.environ.get("MELEDATA_PLANS_URL", "https://api.meledata.ng/api/v1/data/plans").strip()
    try:
        with httpx.Client(timeout=20.0) as client:
            resp = client.get(url)
            resp.raise_for_status()
            items = resp.json()
            if isinstance(items, dict):
                items = items.get("plans") or items.get("data") or []
            mapping: dict[str, str] = {}
            for item in items:
                pid = str(item.get("id") or "").strip()
                pcode = str(item.get("plan_code") or "").strip()
                if pid and pcode:
                    mapping[pid] = pcode
            return mapping
    except Exception as exc:
        print(f"WARNING: Could not fetch MeleData plans from {url}: {exc}")
        return {}


def main() -> None:
    parser = argparse.ArgumentParser(description="Cut over active data plans to provider='switch'")
    parser.add_argument("--dry-run", action="store_true", help="Preview changes without committing")
    parser.add_argument(
        "--pause-unmatched",
        action="store_true",
        help="Pause active provider='meledata' plans that are inactive/missing on MeleData",
    )
    args = parser.parse_args()

    meledata_map: dict[str, str] | None = None
    db = SessionLocal()
    try:
        rows = db.query(DataPlan).filter(DataPlan.is_active.is_(True)).order_by(DataPlan.id).all()
        updated = 0
        paused = 0
        skipped_already_switch = 0
        skipped_unsupported = 0

        for p in rows:
            prov = (p.provider or "").strip().lower()
            if prov == "switch":
                skipped_already_switch += 1
                continue

            target_switch_code: str | None = None
            if prov in SUPPORTED_SWITCH_PROVIDERS:
                target_switch_code = p.plan_code.strip()
            elif prov == "meledata":
                if meledata_map is None:
                    meledata_map = fetch_meledata_id_to_switch_code()
                ext_id = str(p.provider_plan_id or "").strip()
                target_switch_code = meledata_map.get(ext_id)
                if not target_switch_code:
                    if args.pause_unmatched:
                        if args.dry_run:
                            print(f"DRY-RUN PAUSE (inactive on meledata id={ext_id}): {p.plan_code} ({p.plan_name})")
                        else:
                            p.is_active = False
                        paused += 1
                    else:
                        skipped_unsupported += 1
                        print(f"SKIP (meledata id={ext_id} not found in active MeleData plans): {p.plan_code}")
                    continue
            else:
                skipped_unsupported += 1
                print(f"SKIP (unsupported provider '{prov}'): {p.plan_code}")
                continue

            if args.dry_run:
                print(f"DRY-RUN: {p.plan_code} ({prov}:{p.provider_plan_id} -> switch:{target_switch_code})")
            else:
                p.provider = "switch"
                p.provider_plan_id = target_switch_code
            updated += 1

        if not args.dry_run:
            db.commit()

        mode = "DRY-RUN" if args.dry_run else "COMMITTED"
        print(
            f"[{mode}] updated={updated}, paused={paused}, already_switch={skipped_already_switch}, "
            f"skipped_unsupported={skipped_unsupported}"
        )
    finally:
        db.close()


if __name__ == "__main__":
    main()
