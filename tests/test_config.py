"""Секрет подключения обязателен только для операций с БД."""

import pytest

from app.config import load_settings


def test_missing_database_url_has_no_embedded_credentials(monkeypatch):
    monkeypatch.delenv("DATABASE_URL", raising=False)
    settings = load_settings()
    assert settings.database_url == ""
    with pytest.raises(ValueError, match="DATABASE_URL"):
        settings.require_database_url()


def test_database_url_is_read_from_environment(monkeypatch):
    url = "postgresql+psycopg://test@localhost/example"
    monkeypatch.setenv("DATABASE_URL", url)
    assert load_settings().require_database_url() == url


def test_blank_database_url_is_rejected(monkeypatch):
    monkeypatch.setenv("DATABASE_URL", "   ")
    with pytest.raises(ValueError, match="DATABASE_URL"):
        load_settings().require_database_url()
