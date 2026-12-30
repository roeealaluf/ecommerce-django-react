# Django 3.2 supports Python up to 3.10 (added in 3.2.9), so 3.10-slim is
# the newest runtime this pinned stack can use without an app upgrade.
# Both Django 3.2 and Python 3.10 are end-of-life; upgrading Django to a
# supported LTS is tracked as a separate step, not mixed into this change.
FROM python:3.10-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

# Install dependencies first so this layer is cached unless requirements change.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# Collect static files at build time (WhiteNoise serves them in production).
# A throwaway key is enough here; the real one is injected at runtime.
RUN mkdir -p staticfiles media \
    && DJANGO_SECRET_KEY=build-only-not-a-real-secret \
       python manage.py collectstatic --noinput \
    && useradd --create-home appuser \
    && chown -R appuser:appuser /app \
    && chmod +x docker-entrypoint.sh

USER appuser

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/', timeout=4)" || exit 1

ENTRYPOINT ["./docker-entrypoint.sh"]
CMD ["gunicorn", "backend.wsgi:application", "--bind", "0.0.0.0:8000", "--workers", "2", "--timeout", "60"]
