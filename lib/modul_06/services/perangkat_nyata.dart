import '../models/hasil_pilih.dart';
import 'pemilih_berkas.dart';
import 'pemilih_foto.dart';
import 'pemilih_lokasi.dart';
import 'service_lokasi.dart';

/// Implementasi nyata `PerangkatLampiran` yang memakai plugin.
class PerangkatNyata implements PerangkatLampiran {
  final ServiceLokasi lokasi;
  final PemilihFoto foto;
  final PemilihBerkas berkas;

  PerangkatNyata({
    this.lokasi = const ServiceLokasiGeolocator(),
    PemilihFoto? foto,
    this.berkas = const PemilihBerkas(),
  }) : foto = foto ?? PemilihFoto();

  @override
  Future<HasilPilih> pilihFoto() => foto.pilih();

  @override
  Future<HasilPilih> pilihBerkas() => berkas.pilih();

  @override
  Future<HasilPilih> pilihLokasi() => pilihLokasiDari(lokasi);

  @override
  Future<void> bukaPengaturan() => lokasi.bukaPengaturan();
}

/// Alias agar nama fungsi di berkas ini tidak bentrok dengan metode kelas.
Future<HasilPilih> pilihLokasiDari(ServiceLokasi service) =>
    pilihLokasi(service);