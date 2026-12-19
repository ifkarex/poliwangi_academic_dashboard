import '../../modul_09/services/simulasi_tugas.dart';

/// Baris data mentah, seperti yang datang dari sumber luar.
typedef BarisMentah = Map<String, Object?>;

/// Service: hanya tahu cara mengambil data mentah. Tidak tahu model `Tugas`.
abstract interface class ServiceTugas {
  Future<List<BarisMentah>> ambilMentah(Skenario skenario);
}

/// Meniru server: jeda 600 ms, skenario gagal melempar `StateError`.
class ServiceSimulasi implements ServiceTugas {
  const ServiceSimulasi();

  @override
  Future<List<BarisMentah>> ambilMentah(Skenario skenario) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    switch (skenario) {
      case Skenario.berhasil:
        return <BarisMentah>[
          <String, Object?>{'judul': 'Baca materi Dart', 'selesai': false},
          <String, Object?>{'judul': 'Rancang layar daftar', 'selesai': false},
        ];
      case Skenario.kosong:
        return <BarisMentah>[];
      case Skenario.gagal:
        throw StateError('Sumber data gagal');
    }
  }
}

/// Data tetap tanpa jeda, untuk menjalankan aplikasi dan uji secara stabil.
class ServiceFixture implements ServiceTugas {
  const ServiceFixture();

  @override
  Future<List<BarisMentah>> ambilMentah(Skenario skenario) async {
    switch (skenario) {
      case Skenario.berhasil:
        return <BarisMentah>[
          <String, Object?>{'judul': 'Tugas dari fixture', 'selesai': false},
        ];
      case Skenario.kosong:
        return <BarisMentah>[];
      case Skenario.gagal:
        throw StateError('Sumber data gagal');
    }
  }
}
