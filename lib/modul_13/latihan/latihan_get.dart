// Jalankan: flutter run -t lib/modul_13/latihan/latihan_get.dart
//
// Tahap A (GET): indikator saat memuat; 200 dengan data menampilkan judul;
// 200 dengan [] menampilkan daftar kosong; 503 menampilkan pesan galat.

import 'package:flutter/material.dart';

import '../models/tugas_dto.dart';
import '../services/galat_http.dart';
import '../services/server_latihan.dart';
import '../services/service_tugas_api.dart';

void main() => runApp(const MaterialApp(home: LatihanGet()));

class LatihanGet extends StatefulWidget {
  const LatihanGet({super.key});

  @override
  State<LatihanGet> createState() => _LatihanGetState();
}

class _LatihanGetState extends State<LatihanGet> {
  late Future<List<TugasDto>> _hasil;

  @override
  void initState() {
    super.initState();
    _hasil = _ambil(jumlah: 2);
  }

  Future<List<TugasDto>> _ambil({required int jumlah, bool gangguan = false}) {
    // Server dibuat baru tiap skenario agar keadaannya bersih.
    final ServerLatihan server = ServerLatihan(jumlah: jumlah);
    if (gangguan) server.gangguBerikut();
    return ServiceTugasApi(server.klien).semua();
  }

  void _skenario(int jumlah, {bool gangguan = false}) {
    setState(() => _hasil = _ambil(jumlah: jumlah, gangguan: gangguan));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Latihan GET')),
      body: Column(
        children: <Widget>[
          Wrap(
            spacing: 8,
            children: <Widget>[
              OutlinedButton(onPressed: () => _skenario(2), child: const Text('200 berisi')),
              OutlinedButton(onPressed: () => _skenario(0), child: const Text('200 kosong')),
              OutlinedButton(
                onPressed: () => _skenario(2, gangguan: true),
                child: const Text('503'),
              ),
            ],
          ),
          Expanded(
            child: FutureBuilder<List<TugasDto>>(
              future: _hasil,
              builder: (BuildContext context, AsyncSnapshot<List<TugasDto>> snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  final Object? e = snap.error;
                  return Center(
                    child: Text(
                      e is GalatHttp
                          ? 'Server menjawab ${e.status}: ${e.pesan}'
                          : 'Tidak dapat terhubung.',
                    ),
                  );
                }
                final List<TugasDto> data = snap.data ?? <TugasDto>[];
                if (data.isEmpty) {
                  return const Center(child: Text('Belum ada tugas.'));
                }
                return ListView(
                  children: <Widget>[
                    for (final TugasDto t in data) ListTile(title: Text(t.judul)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
