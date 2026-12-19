# ADR-0001: Simpan tugas di memori (field State)

- **Status:** Diterima (modul 07). Digantikan pada modul 12 (penyimpanan lokal).
- **Tanggal:** 2026-12-19

## Konteks

MVP harus selesai sebelum UTS. Alur utamanya: daftar tugas, form, simpan, detail.
Penyimpanan ke disk belum dibahas sampai pertemuan 12.

## Pilihan

| | Pilihan | Keuntungan | Kerugian |
|---|---|---|---|
| A | Daftar di field `State` (memori) | Sederhana, tanpa paket, cukup untuk alur MVP | Tugas hilang saat aplikasi dijalankan ulang |
| B | `shared_preferences` | Data bertahan | Perlu paket, pembacaan asinkron, dan penanganan data rusak sebelum materinya dibahas |

## Keputusan

Memakai **A**.

## Akibat

- Alur MVP selesai tepat waktu.
- Tugas baru hilang setelah aplikasi dijalankan ulang. Ini batas yang diketahui dan
  dicatat di README.
- Pilihan B ditolak untuk sekarang karena menambah risiko tanpa menambah alur baru.

## Bukti

`lib/modul_07/screens/daftar_tugas_layar.dart`: `final List<Tugas> _daftar = tugasAwal();`
