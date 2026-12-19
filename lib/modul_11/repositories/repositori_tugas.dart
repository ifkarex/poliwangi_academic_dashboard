import '../../modul_06/models/tugas.dart';
import '../../modul_09/services/simulasi_tugas.dart';

/// Kontrak yang dilihat ViewModel. Dari mana datanya, ViewModel tidak peduli.
abstract interface class RepositoriTugas {
  Future<List<Tugas>> ambil(Skenario skenario);
}
