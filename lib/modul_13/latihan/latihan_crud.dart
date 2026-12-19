// ignore_for_file: avoid_print
// Jalankan: dart run lib/modul_13/latihan/latihan_crud.dart
//
// Tahap B (CRUD): GET awal memuat dua tugas, POST memberi ID baru, PUT
// mengubah status ID itu, dan GET setelah DELETE tidak lagi memuat ID tersebut.
// Server-nya `ServerLatihan` (MockClient), jadi tidak butuh jaringan.

import '../models/tugas_dto.dart';
import '../services/server_latihan.dart';
import '../services/service_tugas_api.dart';

Future<void> main() async {
  final ServerLatihan server = ServerLatihan(jumlah: 2);
  final ServiceTugasApi api = ServiceTugasApi(server.klien);

  final List<TugasDto> awal = await api.semua();
  print('1. GET awal: ${awal.length} tugas');

  final TugasDto baru = await api.tambah(const TugasDto(judul: 'Kerjakan laporan'));
  print('2. POST: ID baru = ${baru.id}, selesai = ${baru.selesai}');

  final TugasDto diubah = await api.ubah(
    TugasDto(id: baru.id, judul: baru.judul, selesai: true),
  );
  print('3. PUT: ID ${diubah.id} selesai = ${diubah.selesai}');

  await api.hapus(baru.id!);
  final List<TugasDto> akhir = await api.semua();
  final bool masihAda = akhir.any((TugasDto t) => t.id == baru.id);
  print('4. DELETE lalu GET: ${akhir.length} tugas, ID ${baru.id} masih ada = $masihAda');
}
