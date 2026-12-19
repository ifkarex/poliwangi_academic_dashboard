import '../../modul_06/models/tugas.dart';
import '../models/rekaman_tugas.dart';

/// Kontrak CRUD. Notifier hanya mengenal antarmuka ini.
abstract interface class RepositoriTugas {
  Future<List<RekamanTugas>> baca();
  Future<void> tambah(Tugas tugas);
  Future<void> ubah(RekamanTugas rekaman);
  Future<void> hapus(int id);
}
