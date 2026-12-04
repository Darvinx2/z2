# syntax=docker/dockerfile:1

# В CI используем wheel из Build; обычный docker build собирает его из исходников.
ARG APP_SOURCE=source

FROM python:3.13-slim AS source
WORKDIR /build
RUN pip install --no-cache-dir build==1.3.0
COPY requirements.txt pyproject.toml ./
COPY app ./app
RUN python -m build --wheel --outdir /dist

FROM python:3.13-slim AS artifact
COPY dist/*.whl /dist/

FROM ${APP_SOURCE} AS builder
WORKDIR /build
COPY requirements.txt ./
# Устанавливаем готовый wheel, без повторной сборки в режиме artifact.
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt \
    && pip install --no-cache-dir --prefix=/install --no-deps /dist/*.whl

# --- Стадия 2: минимальный рантайм -------------------------------------------
FROM python:3.13-slim AS runtime

# непривилегированный пользователь: приложение не должно работать от root
RUN useradd --create-home --uid 10001 appuser

COPY --from=builder /install /usr/local

WORKDIR /app
COPY --chown=appuser:appuser migrations ./migrations
COPY --chown=appuser:appuser alembic.ini ./alembic.ini

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    STORAGE_ROOT=/data

RUN mkdir -p /data && chown appuser:appuser /data

USER appuser
VOLUME ["/data"]
EXPOSE 8080

CMD ["python", "-m", "app.main"]
