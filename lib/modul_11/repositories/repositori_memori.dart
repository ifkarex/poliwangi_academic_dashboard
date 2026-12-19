import '../../modul_06/models/tugas.dart';
import '../../modul_09/services/simulasi_tugas.dart';
import '../services/service_tugas.dart';
import 'repositori_tugas.dart';

/// Memetakan baris mentah dari Service menjadi `Tugas`.
class RepositoriMemori implements RepositoriTugas {
  final ServiceTugas _service;
  const RepositoriMemori(this._service);

  @override
  Future<List<Tugas>> ambil(Skenario skenario) async {
    final List<BarisMentah> baris = await _service.ambilMentah(skenario);
    return <Tugas>[
      for (final BarisMentah b in baris)
        Tugas(
          b['judul'] as String? ?? 'Tanpa judul',
          selesai: b['selesai'] as bool? ?? false,
        ),
    ];
  }
}
