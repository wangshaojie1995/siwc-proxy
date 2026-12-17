FROM ghcr.io/astral-sh/uv:0.9.10-python3.12-bookworm AS build

WORKDIR /app
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev --no-install-project

COPY README.md LICENSE ./
COPY siwc_proxy/ ./siwc_proxy/
RUN uv sync --locked --no-dev --no-editable

FROM python:3.12-slim-bookworm

ENV PATH="/app/.venv/bin:$PATH" \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    SIWC_PROXY_DATA_DIR=/data \
    SIWC_PROXY_HOST=0.0.0.0 \
    SIWC_PROXY_PORT=28787

RUN useradd --system --user-group --create-home --home-dir /data siwc
COPY --from=build /app/.venv /app/.venv
USER siwc

EXPOSE ${SIWC_PROXY_PORT}
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:${SIWC_PROXY_PORT}/healthz', timeout=3).close()"
CMD ["siwc-proxy", "serve"]
