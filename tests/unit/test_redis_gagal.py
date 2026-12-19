from unittest import mock

import redis

from app import app


def test_redis_tidak_tersedia_503(client):
    # Arrange: klien tiruan yang selalu gagal terhubung saat incr dipanggil
    rusak = mock.Mock()
    rusak.incr.side_effect = redis.exceptions.ConnectionError("ditolak")
    app.config["REDIS_KLIEN"] = rusak
    # Act
    r = client.post("/kunjungan/beranda")
    # Assert: status, pesan, dan cara klien dipanggil
    assert r.status_code == 503
    assert r.get_json()["error"] == "penyimpanan tidak tersedia"
    rusak.incr.assert_called_once_with("sentra:kunjungan:beranda")
