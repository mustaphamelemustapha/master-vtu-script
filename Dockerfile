FROM python:3.11-slim-bookworm

WORKDIR /app

# Install dependencies
COPY backend-core/vtu-backend/requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

# Copy the backend code into the container
COPY backend-core/vtu-backend/app ./app
COPY backend-core/vtu-backend/alembic ./alembic
COPY backend-core/vtu-backend/alembic.ini ./alembic.ini
COPY backend-core/vtu-backend/scripts ./scripts

ENV PYTHONPATH=/app
ENV PYTHONUNBUFFERED=1
ENV FORWARDED_ALLOW_IPS="*"

EXPOSE 8000

CMD ["sh", "-c", "alembic upgrade head || true; exec python -u -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --access-log --proxy-headers"]
