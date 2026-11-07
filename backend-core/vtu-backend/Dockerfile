FROM python:3.11-slim-bookworm

WORKDIR /app

COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

COPY app ./app
COPY alembic ./alembic
COPY alembic.ini ./alembic.ini
COPY scripts ./scripts

ENV PYTHONPATH=/app
ENV PYTHONUNBUFFERED=1
ENV FORWARDED_ALLOW_IPS="*"

EXPOSE 8000

CMD ["sh", "-c", "alembic upgrade head || true; exec python -u -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --access-log --proxy-headers"]
