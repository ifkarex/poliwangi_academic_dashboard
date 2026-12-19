# Tabel uji MVP (modul 07)

Isi kolom **Hasil aktual** setelah menjalankan aplikasi. Ulangi seluruh tabel
setelah setiap perbaikan issue prioritas 1.

| No | Kasus | Langkah | Hasil diharapkan | Hasil aktual | Lulus? |
|---|---|---|---|---|---|
| 1 | Tambah tugas | Daftar 2 tugas, tambah "Kerjakan laporan", Simpan | 3 tugas, judul tanpa spasi di tepi | | |
| 2 | Judul kosong | Judul kosong, Simpan, lalu Batal | Pesan "Judul minimal 4 karakter.", daftar tetap 2 | | |
| 3 | Pemilihan dibatalkan | Pilih berkas lalu tutup pemilih | Judul tetap, muncul pesan pembatalan | | |
| 4 | Lebar layar | Judul panjang pada lebar sekitar 632 dp | Satu kolom di bawah ambang, dua kolom di atasnya, tanpa overflow | | |
| 5 | Izin lokasi diberikan | Pilih lokasi, izinkan, simpan, buka detail | Detail menampilkan "Lampiran: Lokasi ..." sama dengan form | | |
| 6 | Izin lokasi ditolak permanen | Pilih lokasi, izin ditolak permanen | Pesan izin ditolak dan tombol "Buka pengaturan", judul tetap | | |

Catatan: kasus 5 dan 6 dicatat sebagai dijalankan di perangkat, emulator, atau
`PerangkatTiruan`.

## Batas versi

Data hanya ada di memori. Setelah aplikasi ditutup dan dijalankan lagi, daftar
kembali ke dua tugas awal (lihat `docs/adr/0001-simpan-tugas-di-memori.md`).

## Daftar periksa code review (8 butir)

1. Tidak ada `default` pada `switch` atas `HasilPilih`.
2. Validasi judul memakai satu fungsi `galatJudul`.
3. Setelah `await` di layar, ada pemeriksaan `mounted`.
4. `TextEditingController` dilepas di `dispose()`.
5. Daftar tidak dibuat ulang di dalam `build()`.
6. Hasil `null` dari `push<Tugas>` (Batal) ditangani.
7. Pesan galat ditulis untuk pengguna, bukan pesan teknis.
8. Tidak ada kode atau berkas yang tidak terpakai.

## Issue (isi sendiri, minimal tiga, prioritas 1 sampai 3)

| ID | Temuan (berkas dan baris) | Dampak | Frekuensi | Prioritas | Status |
|---|---|---|---|---|---|
| | | | | | |
