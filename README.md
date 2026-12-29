# Praktikum DevOps: dari skrip manual ke pipeline otomatis

[![CI](https://github.com/Pratamaa7/praktikum-devops/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/Pratamaa7/praktikum-devops/actions/workflows/ci.yml)

Repo ini berisi hasil praktikum mata kuliah DevOps (RKS305) di Politeknik Negeri Batam. Satu aplikasi web kecil dikembangkan dari minggu ke minggu. Awalnya aplikasi ini dirilis manual dan gagal. Sekarang setiap perubahan diuji, dikemas menjadi image Docker, dan dikirim ke staging secara otomatis.

| | |
|---|---|
| **Nama** | Fharel Aditya Pratama |
| **NIM** | 4332511011 |
| **Program studi** | Rekayasa Keamanan Siber, Politeknik Negeri Batam |
| **Mata kuliah** | DevOps (RKS305), semester 3, 2026/2027 |
| **Dosen pengampu** | Antoni Haikal |
| **Image Docker** | [pratafix7/sentra](https://hub.docker.com/r/pratafix7/sentra) |

**Mau mencoba?** Lihat [Menjalankan aplikasi](#menjalankan-aplikasi). **Mau menilai?** Lihat [Hasil per minggu](#hasil-per-minggu), yang menautkan setiap materi ke berkas dan pull request-nya.

## Ceritanya

Studi kasusnya adalah PT Sentra Digital Batam, perusahaan fiktif dengan tim developer dan tim operasional yang terpisah. Pada simulasi rilis pertama, tim operasional hanya menerima folder kode dan [instruksi singkat](HANDOVER.md). Aplikasi gagal menyala karena Flask belum terpasang, dan batas waktu 15 menit habis tanpa hasil. Kejadian itu dicatat di [POSTMORTEM.md](POSTMORTEM.md).

Praktikum berikutnya menutup penyebab kegagalan itu satu per satu:

| Masalah | Penyelesaian di repo ini |
|---|---|
| Langkah instalasi bergantung pada ingatan orang | [`setup.sh`](setup.sh) menyiapkan dan memeriksa aplikasi dengan satu perintah |
| "Di laptop saya jalan" | [`Dockerfile`](Dockerfile) mengemas aplikasi beserta dependensinya |
| Aplikasi dan database harus dinyalakan berurutan | [`compose.yaml`](compose.yaml) menunggu Redis siap sebelum menyalakan aplikasi |
| Kode rusak baru ketahuan setelah dirilis | [`ci.sh`](ci.sh) dan [GitHub Actions](.github/workflows/ci.yml) menguji setiap perubahan |

## Aplikasinya

Aplikasi `sentra` adalah layanan web Flask yang menghitung kunjungan halaman dan menyimpan angkanya di Redis. Kodenya sengaja dibuat kecil, karena yang dipelajari adalah proses di sekelilingnya.

| Endpoint | Fungsi | Respons |
|---|---|---|
| `GET /` | Identitas layanan | `200` |
| `GET /health` | Pemeriksaan kesehatan | `200` |
| `POST /kunjungan/<halaman>` | Menambah hitungan sebesar satu | `200` |
| `GET /kunjungan/<halaman>` | Membaca hitungan | `200` |

Dua endpoint kunjungan menjawab `400` jika nama halaman tidak valid dan `503` jika Redis mati. Nama halaman hanya boleh berisi huruf kecil, angka, dan tanda hubung, paling panjang 32 karakter.

## Alur pipeline

```mermaid
flowchart LR
    A[Push atau<br/>pull request] --> B[lint-test<br/>Python 3.11 dan 3.12]
    B --> C[integration<br/>Redis sungguhan]
    C --> D[image<br/>build dan smoke test]
    D -->|push ke main<br/>atau tag v*| E[(Docker Hub)]
    E -->|hanya main| F[promote-staging]
```

Pemeriksaan yang cepat dijalankan lebih dulu, dan pipeline berhenti begitu ada yang gagal. Pada pull request, image dibangun dan diuji tetapi tidak dipublikasikan. Branch `main` dilindungi, sehingga perubahan baru bisa masuk setelah `lint-test`, `integration`, dan `image` lulus.

"Staging" di sini berarti tag `staging` di Docker Hub dan catatan deployment di GitHub. Tidak ada server yang menjalankannya.

## Menjalankan aplikasi

Prasyaratnya Git dan Docker dengan plugin Compose. Python hanya diperlukan untuk menjalankan test.

```bash
git clone https://github.com/Pratamaa7/praktikum-devops.git
cd praktikum-devops
docker compose up -d --build --wait
```

Aplikasi tersedia di <http://localhost:8080>. Coba tambahkan satu kunjungan:

```bash
curl http://localhost:8080/health
curl -X POST http://localhost:8080/kunjungan/beranda
# {"halaman":"beranda","total":1}
```

Hentikan dengan `docker compose down`. Hitungan kunjungan tetap tersimpan di volume dan terbaca lagi saat aplikasi dinyalakan ulang.

Jika port 8080 sudah terpakai, salin `.env.example` menjadi `.env` lalu ubah `APP_PORT`.

<details>
<summary>Menjalankan dengan konfigurasi produksi</summary>

```bash
docker compose -f compose.yaml -f compose.prod.yaml up -d --build --wait
```

Mode ini memakai kode di dalam image, membatasi memori aplikasi hingga 256 MB, dan menyalakan ulang container yang berhenti. Mode bawaan di atas memakai [`compose.override.yaml`](compose.override.yaml), yang membaca kode langsung dari folder `src/` untuk pengembangan.

</details>

## Menjalankan test

Selain Docker, tahap ini membutuhkan Bash, Python 3.11 atau lebih baru, `curl`, dan `shellcheck`.

```bash
./ci.sh                   # semua tahap: lint, test, integration, build, smoke
./ci.sh lint test         # hanya tahap yang disebut
```

| Jenis | Jumlah | Yang diperiksa |
|---|---:|---|
| Unit test | 16 | Logika aplikasi dengan Redis tiruan, termasuk respons `503` saat Redis gagal |
| Integration test | 4 | Penyimpanan ke Redis sungguhan, termasuk 200 kunjungan bersamaan tanpa ada yang hilang |

Coverage unit test saat ini 93%, dan pipeline menolak kode dengan coverage di bawah 90%.

Agar lint dan test berjalan otomatis sebelum setiap push, aktifkan hook dengan `git config core.hooksPath hooks`.

## Hasil per minggu

| Minggu | Materi | Hasil | Pull request |
|---|---|---|---|
| 1 | Budaya DevOps dan otomasi pertama | [`setup.sh`](setup.sh), [`POSTMORTEM.md`](POSTMORTEM.md) | |
| 2 | Shell scripting | [`sysreport.sh`](sysreport.sh), [`buat-log.sh`](buat-log.sh), [`lib/common.sh`](lib/common.sh) | |
| 3-4 | Git dan kolaborasi | Dikerjakan di repo tim yang terpisah | |
| 5 | Container dan Docker Engine | Alamat dan port aplikasi dibaca dari variabel lingkungan | [#18](https://github.com/Pratamaa7/praktikum-devops/pull/18) |
| 6 | Dockerfile dan registry | [`Dockerfile`](Dockerfile), [`.dockerignore`](.dockerignore), image di Docker Hub | [#19](https://github.com/Pratamaa7/praktikum-devops/pull/19) |
| 7 | Docker Compose | [`compose.yaml`](compose.yaml), [override](compose.override.yaml), [prod](compose.prod.yaml) | [#20](https://github.com/Pratamaa7/praktikum-devops/pull/20) |
| 8 | Ujian tengah semester | | |
| 9 | Konsep CI/CD | [`ci.sh`](ci.sh), [`hooks/pre-push`](hooks/pre-push), workflow pertama | [#21](https://github.com/Pratamaa7/praktikum-devops/pull/21), [#22](https://github.com/Pratamaa7/praktikum-devops/pull/22) |
| 10 | Pipeline GitHub Actions | Matrix, cache, publikasi image, staging, [rilis v1.0.0](https://github.com/Pratamaa7/praktikum-devops/tree/v1.0.0) | [#23](https://github.com/Pratamaa7/praktikum-devops/pull/23), [#26](https://github.com/Pratamaa7/praktikum-devops/pull/26), [#27](https://github.com/Pratamaa7/praktikum-devops/pull/27), [#28](https://github.com/Pratamaa7/praktikum-devops/pull/28) |
| 11 | Automated testing | [`tests/`](tests), batas coverage, integration test | [#29](https://github.com/Pratamaa7/praktikum-devops/pull/29) |

Riwayat commit memuat beberapa kode yang sengaja dirusak lalu dikembalikan. Contohnya PR #22, yang membuktikan bahwa pipeline benar-benar menolak kode rusak.

## Keputusan teknis

- **Image dibangun dua tahap dan tidak berjalan sebagai root.** Tahap kedua hanya menerima paket yang sudah terpasang. Jika aplikasi dibobol, penyerang tidak langsung mendapat hak root di dalam container.
- **Redis tidak membuka port ke host.** Di Compose utama, Redis hanya bisa dijangkau dari jaringan internal container.
- **Satu skrip dipakai di laptop dan di GitHub Actions.** Keduanya menjalankan `ci.sh`, sehingga kegagalan di pipeline bisa diulang di laptop.
- **Staging tidak membangun ulang image.** Pipeline menyalin image yang sudah lulus uji, jadi isi staging sama persis dengan yang diuji.
- **Token Docker Hub disimpan di GitHub Secrets.** Token pipeline untuk repo ini juga hanya diberi izin membaca.

## Keterbatasan

- Aplikasi masih memakai server bawaan Flask, yang ditujukan untuk pengembangan. Produksi sungguhan memerlukan server WSGI seperti Gunicorn.
- Redis di Compose tidak memakai password. Pengamannya hanya isolasi jaringan.
- Push tag rilis membangun ulang image, sehingga image rilis tidak identik byte demi byte dengan image staging dari commit yang sama.
- Image `1.0.0` dan `latest` di Docker Hub dirilis pada minggu ke-10, sebelum fitur kunjungan ada. Versi terbaru memakai tag `main`.
