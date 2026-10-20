import pytest
import secrets
from unittest.mock import patch
from fastapi.testclient import TestClient
from app.main import app
from app.core.database import SessionLocal, Base, engine
from app.models import User, VirtualAccount, VirtualAccountProvider, VirtualAccountStatus
from app.models.integration import PaymentGateway
from app.core.config import get_settings

Base.metadata.create_all(bind=engine)
settings = get_settings()

@pytest.fixture
def client():
    return TestClient(app)

def test_billstack_safehaven_generation():
    db = SessionLocal()
    try:
        email = f"test_billstack_sh_{secrets.token_hex(4)}@example.com"
        user = User(
            email=email,
            hashed_password="pw",
            full_name="Safehaven Test User",
            phone_number="08012345678",
            referral_code=f"REF-{secrets.token_hex(4)}"
        )
        db.add(user)
        db.commit()
        db.refresh(user)

        # Enable billstack
        gw = db.query(PaymentGateway).filter(PaymentGateway.identifier == "billstack").first()
        if not gw:
            gw = PaymentGateway(name="Billstack", identifier="billstack", secret_key="test_billstack_key", is_active=True)
            db.add(gw)
        else:
            gw.is_active = True
            gw.secret_key = "test_billstack_key"
        db.commit()

        # Mock generate_billstack_virtual_account
        def mock_generate(*, email, reference, phone, first_name, last_name, bank, **kwargs):
            if bank == "9PSB":
                return {
                    "status": True,
                    "message": "Account reserved",
                    "data": {
                        "reference": f"ref_9psb_{secrets.token_hex(4)}",
                        "account": [{
                            "account_number": "1234567890",
                            "account_name": f"Mele-{first_name}",
                            "bank_name": "9PSB Bank",
                            "bank_id": "9PSB"
                        }]
                    }
                }
            elif bank == "SAFEHAVEN":
                return {
                    "status": True,
                    "message": "Account reserved",
                    "data": {
                        "reference": f"ref_safehaven_{secrets.token_hex(4)}",
                        "account": [{
                            "account_number": "9876543210",
                            "account_name": f"Mele-{first_name}",
                            "bank_name": "Safehaven MFB",
                            "bank_id": "SAFEHAVEN"
                        }]
                    }
                }
            return {"status": False, "message": "Unknown bank"}

        with patch("app.api.v1.endpoints.wallet.generate_billstack_virtual_account", side_effect=mock_generate):
            from app.api.v1.endpoints.wallet import get_bank_transfer_accounts
            res = get_bank_transfer_accounts(user=user, db=db)
            
            # Verify accounts list contains both 9PSB and Safehaven MFB
            bank_names = [a["bank_name"] for a in res["accounts"]]
            assert "9PSB Bank" in bank_names
            assert "Safehaven MFB" in bank_names

            # Verify saved in VirtualAccount table
            saved = db.query(VirtualAccount).filter(
                VirtualAccount.user_id == user.id,
                VirtualAccount.provider == VirtualAccountProvider.BILLSTACK,
                VirtualAccount.status == VirtualAccountStatus.ACTIVE
            ).all()
            saved_banks = [a.bank_name for a in saved]
            assert "9PSB Bank" in saved_banks
            assert "Safehaven MFB" in saved_banks
    finally:
        db.close()
