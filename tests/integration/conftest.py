import os

import pytest
import redis

from app import app, buat_klien


@pytest.fixture
def redis_nyata():
    # test ini menjalankan FLUSHDB, jadi kunci ke DB 15 agar data lain aman
    if os.getenv("REDIS_DB") != "15":
        pytest.fail("integration test wajib memakai REDIS_DB=15")
    r = buat_klien()
    try:
        r.ping()
    except redis.exceptions.ConnectionError as e:
        # sengaja fail (bukan skip) supaya Redis mati tidak terlihat hijau
        pytest.fail(f"Redis tidak dapat dihubungi: {e}")
    r.flushdb()
    yield r
    r.flushdb()
    r.close()


@pytest.fixture
def client_nyata(redis_nyata):
    app.config["TESTING"] = True
    app.config["REDIS_KLIEN"] = redis_nyata
    yield app.test_client()
    app.config["REDIS_KLIEN"] = None
