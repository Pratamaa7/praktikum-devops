import fakeredis
import pytest

from app import app


@pytest.fixture
def redis_palsu():
    # tiap test dapat server tiruan sendiri, jadi angka kunjungan mulai dari nol
    return fakeredis.FakeRedis(server=fakeredis.FakeServer(),
                               decode_responses=True)


@pytest.fixture
def client(redis_palsu):
    app.config["TESTING"] = True
    app.config["REDIS_KLIEN"] = redis_palsu
    yield app.test_client()
    # kosongkan lagi supaya test berikutnya tidak memakai klien sisa
    app.config["REDIS_KLIEN"] = None
