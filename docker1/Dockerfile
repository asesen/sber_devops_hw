FROM python:3.12.7-alpine3.20 AS builder
WORKDIR /build
COPY app.py .

FROM python:3.12.7-alpine3.20 AS runtime
RUN addgroup -S app && adduser -S app -G app
WORKDIR /app
COPY --from=builder --chown=app:app /build/app.py /app/app.py
USER app
ENV APP_PORT=8080
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/health')"]
ENTRYPOINT ["python", "/app/app.py"]
