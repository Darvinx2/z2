"""УЧЕБНАЯ УЯЗВИМОСТЬ для проверки стадии SAST. Удалить после демонстрации."""

from __future__ import annotations

import subprocess


def ping_host(host: str) -> int:
    # command injection: ввод пользователя попадает в командную оболочку
    return subprocess.run(f"ping -c 1 {host}", shell=True, check=False).returncode
