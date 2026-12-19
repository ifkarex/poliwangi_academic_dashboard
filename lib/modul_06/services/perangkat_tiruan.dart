import '../models/hasil_pilih.dart';

/// Perangkat palsu: mengembalikan hasil yang ditentukan. Dipakai untuk
/// menguji keadaan izin tanpa menyentuh plugin.
class PerangkatTiruan implements PerangkatLampiran {
  final HasilPilih foto;
  final HasilPilih berkas;
  final HasilPilih lokasi;
  int jumlahBukaPengaturan = 0;

  PerangkatTiruan({
    this.foto = const Dibatalkan(),
    this.berkas = const Dibatalkan(),
    this.lokasi = const Dibatalkan(),
  });

  @override
  Future<HasilPilih> pilihFoto() async => foto;

  @override
  Future<HasilPilih> pilihBerkas() async => berkas;

  @override
  Future<HasilPilih> pilihLokasi() async => lokasi;

  @override
  Future<void> bukaPengaturan() async {
    jumlahBukaPengaturan++;
  }
}
