import '../../modul_06/models/tugas.dart';
import '../../modul_12/models/rekaman_tugas.dart';
import '../models/tugas_dto.dart';
import '../services/service_tugas_api.dart';

/// Kontrak data dari API, dibaca per halaman. Notifier hanya mengenal ini.
abstract interface class RepositoriDaftarApi {
  Future<HalamanDto> baca(int halaman, int batas);
  Future<void> tambah(Tugas tugas);
  Future<void> ubah(RekamanTugas rekaman);
  Future<void> hapus(int id);
}

class RepositoriApi implements RepositoriDaftarApi {
  final ServiceTugasApi _service;
  const RepositoriApi(this._service);

  @override
  Future<HalamanDto> baca(int halaman, int batas) =>
      _service.halaman(halaman, batas);

  @override
  Future<void> tambah(Tugas tugas) async {
    await _service.tambah(TugasDto.dariTugas(tugas));
  }

  @override
  Future<void> ubah(RekamanTugas rekaman) async {
    await _service.ubah(TugasDto.dariTugas(rekaman.tugas, id: rekaman.id));
  }

  @override
  Future<void> hapus(int id) => _service.hapus(id);
}
