# syntax=docker/dockerfile:1

FROM python:3.12.12-slim-bookworm AS builder

WORKDIR /src

RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

RUN --mount=type=bind,source=requirements.txt,target=requirements.txt \
    --mount=type=cache,target=/root/.cache/pip \
    pip install --no-compile -r requirements.txt

COPY app ./app

FROM python:3.12.12-slim-bookworm AS runtime

WORKDIR /app

RUN groupadd --gid 1001 appgroup \
    && useradd --uid 1001 --gid appgroup --create-home --shell /usr/sbin/nologin appuser

COPY --from=builder --link --chown=1001:1001 /opt/venv /opt/venv
COPY --from=builder --link --chown=1001:1001 /src/app /app/app

ENV PATH="/opt/venv/bin:$PATH" \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    APP_PORT=8080

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
    CMD ["python", "-c", "import os,urllib.request; urllib.request.urlopen('http://127.0.0.1:%s/health' % os.environ.get('APP_PORT', '8080'), timeout=3)"]

USER appuser

LABEL org.opencontainers.image.source="https://github.com/asesen/sber_devops_hw" \
      org.opencontainers.image.title="sber-devops-app" \
      org.opencontainers.image.description="Lab application with a /health endpoint"

ENTRYPOINT ["python", "-m", "app.server"]
