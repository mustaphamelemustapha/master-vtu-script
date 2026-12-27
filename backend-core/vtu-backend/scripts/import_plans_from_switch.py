"""Pull all active plans from Central VTU Switch and add any missing ones to this app's DB.

Existing active Switch plans keep their custom retail/agent/api prices untouched.

Usage (inside Coolify backend container):
    python -m scripts.import_plans_from_switch --dry-run
    python -m scripts.import_plans_from_switch
"""
import argparse
from decimal import Decimal
import httpx

from app.core.config import get_settings
from app.core.database import SessionLocal
from app.models.data_plan import DataPlan


def main() -> None:
    parser = argparse.ArgumentParser(description="Import active Switch catalog plans into local DataPlan table")
    parser.add_argument("--dry-run", action="store_true", help="Preview changes without committing")
    args = parser.parse_args()

    settings = get_settings()
    base_url = str(getattr(settings, "switch_base_url", "") or "").strip().rstrip("/")
    api_key = str(getattr(settings, "switch_api_key", "") or "").strip()
    if not base_url or not api_key:
        raise RuntimeError("SWITCH_BASE_URL and SWITCH_API_KEY must be configured")

    with httpx.Client(timeout=20.0) as client:
        resp = client.get(
            f"{base_url}/v1/plans",
            headers={"X-API-Key": api_key, "Accept": "application/json"},
        )
        resp.raise_for_status()
        switch_plans = resp.json()

    db = SessionLocal()
    try:
        existing_rows = db.query(DataPlan).all()
        by_switch_code = {
            str(r.provider_plan_id or "").strip(): r
            for r in existing_rows
            if (r.provider or "").strip().lower() == "switch" and r.provider_plan_id
        }
        by_plan_code = {str(r.plan_code or "").strip(): r for r in existing_rows}

        created = 0
        reactivated = 0
        skipped_existing = 0

        for item in switch_plans:
            code = str(item.get("plan_code") or "").strip()
            if not code:
                continue

            if code in by_switch_code and by_switch_code[code].is_active:
                skipped_existing += 1
                continue

            price = Decimal(str(item.get("price") or "0"))
            name = str(item.get("name") or code).strip()
            network = str(item.get("network") or "mtn").strip().lower()
            data_size = str(item.get("data_size") or name).strip()
            validity = str(item.get("validity") or "30 Days").strip()

            existing = by_switch_code.get(code) or by_plan_code.get(code)
            if existing:
                if args.dry_run:
                    print(f"DRY-RUN REACTIVATE: {code} | {name} | ₦{price}")
                else:
                    existing.provider = "switch"
                    existing.provider_plan_id = code
                    existing.base_price = price
                    existing.is_active = True
                reactivated += 1
            else:
                if args.dry_run:
                    print(f"DRY-RUN CREATE: {code} | {network.upper()} | {name} | ₦{price}")
                else:
                    db.add(
                        DataPlan(
                            network=network,
                            plan_code=code,
                            plan_name=name,
                            data_size=data_size,
                            validity=validity,
                            base_price=price,
                            provider="switch",
                            provider_plan_id=code,
                            is_active=True,
                        )
                    )
                created += 1

        if not args.dry_run:
            db.commit()

        mode = "DRY-RUN" if args.dry_run else "COMMITTED"
        print(
            f"[{mode}] created={created}, reactivated={reactivated}, "
            f"already_active={skipped_existing}, switch_total={len(switch_plans)}"
        )
    finally:
        db.close()


if __name__ == "__main__":
    main()
