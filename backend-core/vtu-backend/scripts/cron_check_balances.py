import os
import sys
import glob
import logging

# Ensure site-packages are always discoverable across all container runner environments
for sp in glob.glob("/usr/local/lib/python3.*/site-packages") + glob.glob("/app/.venv/lib/python3.*/site-packages") + glob.glob("/root/.local/lib/python3.*/site-packages"):
    if sp not in sys.path:
        sys.path.insert(0, sp)

# Add the project root to the python path so we can import 'app'
project_root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if project_root not in sys.path:
    sys.path.insert(0, project_root)

from app.core.database import SessionLocal
from app.services.monitoring import check_provider_balances

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

def main():
    logger.info("Starting cron job: check_provider_balances")
    db = SessionLocal()
    try:
        results = check_provider_balances(db)
        logger.info(f"Cron job finished. Results: {results}")
    except Exception as e:
        logger.error(f"Error during cron job: {e}")
    finally:
        db.close()

if __name__ == "__main__":
    main()
