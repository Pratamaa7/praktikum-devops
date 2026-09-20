Pada pelaksanaan simulasi rilis aplikasi microservice PT Sentra Digital Batam, tim Operations mengalami kegagalan total deployment akibat pustaka aplikasi (Flask) belum terpasang di sistem target. Alur rilis manual terhenti total hingga ambang batas toleransi (timeout 15 menit) terlampaui tanpa menghasilkan respons HTTP yang valid.

## Kronologi (Timeline)
* **11:28 WIB** - Artefak rilis manual (`src/` dan `HANDOVER.md`) diserah-terimakan ke direktori tim Ops.
* **11:29 WIB** - Tim Ops membaca dokumen `HANDOVER.md` dan mengeksekusi `python3 src/app.py` sesuai instruksi poin nomor 2.
* **11:29 WIB** - Eksekusi gagal seketika dengan galat `ModuleNotFoundError: No module named 'flask'`.
* **11:30 - 11:43 WIB** - Tim Ops tertahan (blocked) karena ketiadaan berkas manifes dependensi (`requirements.txt`), absennya panduan isolasi lingkungan (`venv`), serta larangan komunikasi lisan untuk klarifikasi.
* **11:43 WIB** - Batas waktu 15 menit tercapai; status deployment resmi dinyatakan GAGAL.

## Dampak
* **Waktu Terbuang (Wait Time):** 15 menit waktu produktif terbuang akibat hambatan kerja (*blocked*).
* **Efisiensi Aliran (Flow Efficiency):** Hanya 37.5%, dengan 62.5% siklus terbuang pada waktu tunggu dan investigasi buntu.
* **Stabilitas Rilis:** 1 kegagalan fatal (*Change Failure Rate* 100% pada metode manual).

## Akar Masalah pada SISTEM
1. **Absennya Standar Kontrak Artefak:** Tidak ada mekanisme verifikasi otomatis yang memvalidasi kelengkapan berkas pendukung (`requirements.txt`, konfigurasi port) sebelum artefak diserahkan.
2. **Ketergantungan pada Instruksi Manual:** Prosedur rilis mengandalkan dokumen teks bebas (`HANDOVER.md`) yang rentan terhadap kelalaian manusia (*human error*) dan asumsi sepihak pengembang.
3. **Ketiadaan Isolasi Lingkungan Baku:** Sistem tidak menyediakan mekanisme otomatis untuk mengisolasi dependensi (*virtual environment*), memicu friksi klasik *"it works on my machine"*.

## Tindakan Perbaikan (Action Items)
| No | Tindakan Perbaikan | Peran Penanggung Jawab | Status |
| :---: | :--- | :---: | :---: |
| 1 | Mengunci seluruh versi pustaka aplikasi ke dalam `requirements.txt` | Developer | Selesai |
| 2 | Menambahkan berkas `.gitignore` untuk mencegah berkas sampah dan `.venv` bocor ke repositori | Developer & Ops | Selesai |
| 3 | Mengganti seluruh panduan manual dengan skrip otomasi `setup.sh` berspesifikasi *fail-fast* (`set -euo pipefail`) | DevOps Engineer | Selesai |
| 4 | Menyematkan pengujian kesehatan otomatis (*smoke test* `/health`) saat deployment | Operations | Selesai |
| 5 | Mengintegrasikan pipeline version control terpusat menggunakan Git dan GitHub Projects | Tim DevOps | Selesai |

## Pelajaran yang Diambil
* **Executable Code > Documentation:** Skrip otomatis yang dieksekusi mesin jauh lebih akurat dan teruji daripada dokumen instruksi manual setebal apa pun.
* **Prinsip Fail-Fast:** Skrip yang langsung berhenti saat prasyarat hilang memangkas waktu tunggu investigasi secara masif.
* **Keamanan K3:** Penerapan akun *non-root*, izin berkas aman (`chmod +x`), dan penyaringan token lewat `.gitignore` wajib ditanam sejak awal siklus pengembangan.
