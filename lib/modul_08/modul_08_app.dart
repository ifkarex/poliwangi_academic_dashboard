import 'package:flutter/material.dart';

import '../modul_07/modul_07_app.dart';

/// Satu skenario uji: kondisi awal, tindakan, dan hasil yang diharapkan.
/// Skenario ditulis SEBELUM aplikasi dijalankan.
class SkenarioUji {
  final String kode;
  final String nama;
  final String kondisiAwal;
  final String tindakan;
  final String diharapkan;

  const SkenarioUji(
    this.kode,
    this.nama,
    this.kondisiAwal,
    this.tindakan,
    this.diharapkan,
  );
}

const List<SkenarioUji> daftarSkenarioUts = <SkenarioUji>[
  SkenarioUji(
    'S1',
    'Ubah status',
    'Daftar berisi dua tugas, keduanya Belum selesai.',
    'Ketuk kotak centang tugas kedua dua kali.',
    'Ketukan pertama: Selesai. Ketukan kedua: kembali Belum selesai. '
        'Tugas pertama tidak berubah.',
  ),
  SkenarioUji(
    'S2',
    'Validasi judul',
    'Form tambah tugas terbuka.',
    'Masukkan: kosong, hanya spasi, "abc", lalu "abcd". Ulangi untuk Batal.',
    'Tiga masukan pertama menampilkan galat. "abcd" menutup form. '
        'Batal tidak menambah item.',
  ),
  SkenarioUji(
    'S3',
    'Simpan lalu detail',
    'Form tambah tugas terbuka.',
    'Isi judul dengan spasi di tepi, simpan, lalu buka detailnya.',
    'Judul di daftar dan di detail sudah tanpa spasi di tepi.',
  ),
  SkenarioUji(
    'S4',
    'Lebar layar',
    'Aplikasi dijalankan di Chrome.',
    'Ubah lebar jendela sekitar 632 dp.',
    'Satu kolom di bawah 600 dp lebar tersedia, dua kolom mulai 600 dp, '
        'tanpa peringatan overflow.',
  ),
  SkenarioUji(
    'S5',
    'Lampiran dipilih lalu dibatalkan',
    'Form tambah tugas terbuka.',
    'Pilih foto, lalu ulangi dan batalkan pemilihan.',
    'Pesan lampiran dan pesan pembatalan sesuai, form tetap dapat diisi.',
  ),
];

/// Modul 08: UTS. Tidak ada fitur baru; layar ini hanya memuat lima skenario
/// dan jalan masuk ke aplikasi MVP (modul 07) yang akan diuji.
class Modul08App extends StatelessWidget {
  const Modul08App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Modul 08 - UTS',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0284C7)),
        useMaterial3: true,
      ),
      home: const _PanduanUtsLayar(),
    );
  }
}

class _PanduanUtsLayar extends StatelessWidget {
  const _PanduanUtsLayar();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('UTS: Skenario Uji')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const Text(
            'Jalankan tiap skenario pada aplikasi MVP, catat hasil aktual di '
            'docs/catatan-uji-uts.md, lalu putuskan Lulus atau Gagal.',
          ),
          const SizedBox(height: 12),
          for (final SkenarioUji s in daftarSkenarioUts)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${s.kode} · ${s.nama}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text('Kondisi awal: ${s.kondisiAwal}'),
                    Text('Tindakan: ${s.tindakan}'),
                    Text('Diharapkan: ${s.diharapkan}'),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(builder: (_) => const Modul07App()),
            ),
            child: const Text('Buka aplikasi MVP'),
          ),
        ],
      ),
    );
  }
}
