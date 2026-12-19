# Catatan uji UTS (modul 08)

Ditulis sebelum aplikasi dijalankan. Bagian **Aktual** dan **Putusan** diisi
sesudah skenario dijalankan. Bukti yang baik mencatat data awal, tindakan, hasil
yang tampil, dan putusan Lulus atau Gagal.

## S1 Ubah status
- **Kondisi awal:** dua tugas, keduanya Belum selesai.
- **Tindakan:** ketuk kotak centang tugas kedua dua kali.
- **Diharapkan:** ketukan pertama Selesai, ketukan kedua kembali Belum selesai. Tugas pertama tidak berubah.
- **Aktual:**
- **Putusan:** Lulus / Gagal

## S2 Validasi judul
- **Kondisi awal:** form tambah tugas terbuka.
- **Tindakan:** masukan kosong, hanya spasi, `abc`, lalu `abcd`. Ulangi untuk jalur Batal.
- **Diharapkan:** tiga masukan pertama menampilkan galat, `abcd` menutup form, Batal tidak menambah item.
- **Aktual:**
- **Putusan:** Lulus / Gagal

## S3 Simpan lalu detail
- **Kondisi awal:** form tambah tugas terbuka.
- **Tindakan:** isi judul dengan spasi di tepi, simpan, buka detailnya.
- **Diharapkan:** judul di daftar dan di detail tanpa spasi di tepi.
- **Aktual:**
- **Putusan:** Lulus / Gagal

## S4 Lebar layar
- **Kondisi awal:** `flutter run -d chrome`.
- **Tindakan:** atur lebar sekitar 632 dp.
- **Diharapkan:** satu kolom di bawah 600 dp lebar tersedia, dua kolom mulai 600 dp, tanpa peringatan overflow.
- **Aktual:**
- **Putusan:** Lulus / Gagal

## S5 Lampiran dipilih lalu dibatalkan
- **Kondisi awal:** form tambah tugas terbuka.
- **Tindakan:** pilih foto, lalu ulangi dan batalkan pemilihan.
- **Diharapkan:** pesan lampiran dan pesan pembatalan sesuai, form tetap dapat diisi.
- **Aktual:**
- **Putusan:** Lulus / Gagal

## Latihan menelusuri (kerusakan yang disengaja)

Telusuri dengan pertanyaan berurutan dari form hingga `setState`, tanpa mengubah
kode secara acak.

| Kerusakan | Gejala |
|---|---|
| Memindahkan `daftar` ke dalam `build()` | Centang kembali kosong setelah diketuk |
| Menghapus `setState` di sekitar `daftar.add(hasil)` | Form tertutup, daftar tetap |
| `Navigator.pop(context)` tanpa `Tugas(...)` | Form tertutup, daftar tetap |

## Git

- Tag `p07` pada commit MVP, tag `p08` pada commit catatan ini.
