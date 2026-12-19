import '../models/hasil_pilih.dart';
import 'pemilih_berkas.dart';
import 'pemilih_foto.dart';
import 'pemilih_lokasi.dart';
import 'service_lokasi.dart';

/// Implementasi nyata `PerangkatLampiran` yang memakai plugin.
class PerangkatNyata implements PerangkatLampiran {
  final ServiceLokasi _lokasi;
  final PemilihFoto _foto;
  final PemilihBerkas _berkas;

  PerangkatNyata({
    ServiceLokasi lokasi = const ServiceLokasiGeolocator(),
    PemilihFoto? foto,
    PemilihBerkas berkas = const PemilihBerkas(),
  })  : _lokasi = lokasi,
        _foto = foto ?? PemilihFoto(),
        _berkas = berkas;

  @override
  Future<HasilPilih> pilihFoto() => _foto.pilih();

  @override
  Future<HasilPilih> pilihBerkas() => _berkas.pilih();

  @override
  Future<HasilPilih> pilihLokasi() => pilihLokasiDari(_lokasi);

  @override
  Future<void> bukaPengaturan() => _lokasi.bukaPengaturan();
}

/// Alias agar nama fungsi di berkas ini tidak bentrok dengan metode kelas.
Future<HasilPilih> pilihLokasiDari(ServiceLokasi service) =>
    pilihLokasi(service);
