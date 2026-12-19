import '../../modul_06/models/tugas.dart';

enum Skenario { berhasil, kosong, gagal }

/// Memuat daftar tugas palsu dengan jeda 600 ms, seolah dari server.
/// `gagal` melempar `StateError` agar layar bisa menampilkan keadaan galat.
Future<List<Tugas>> muatSimulasi(Skenario skenario) async {
  await Future<void>.delayed(const Duration(milliseconds: 600));
  switch (skenario) {
    case Skenario.berhasil:
      return tugasAwal();
    case Skenario.kosong:
      return <Tugas>[];
    case Skenario.gagal:
      throw StateError('Sumber data gagal');
  }
}
