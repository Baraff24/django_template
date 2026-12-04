FROM python:3.14.8-slim-trixie

COPY --from=ghcr.io/astral-sh/uv:0.13.13 /uv /usr/local/bin/uv

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    UV_PYTHON_DOWNLOADS=never \
    UV_PROJECT_ENVIRONMENT=/opt/venv \
    PATH="/opt/venv/bin:$PATH" \
    DJANGO_SETTINGS_MODULE=config.settings.development \
    STATIC_ROOT=/vol/staticfiles \
    MEDIA_ROOT=/vol/mediafiles \
    LOG_ROOT=/data/logs

ARG UV_NO_DEV=false
COPY pyproject.toml uv.lock .python-version /
RUN uv sync --project / --locked --no-cache \
    && uv pip check --python /opt/venv/bin/python

WORKDIR /app

COPY ./scripts /scripts/
COPY ./app /app/
COPY ./templates /templates/

RUN adduser --disabled-password --gecos '' celeryuser \
    && mkdir -p "$STATIC_ROOT" "$MEDIA_ROOT" "$LOG_ROOT" /data/celery \
    && chown -R celeryuser /app /data/celery "$STATIC_ROOT" "$MEDIA_ROOT" "$LOG_ROOT" \
    && chmod +x /scripts/docker/*.sh

EXPOSE 8000
CMD ["/scripts/docker/starter.sh"]
