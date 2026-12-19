import '../models/hasil_pilih.dart';
import 'service_lokasi.dart';

/// Urutan: layanan lokasi aktif? -> izin? -> ambil posisi.
/// Setiap keadaan gagal menjadi satu `HasilPilih`, tidak ada yang dilempar.
Future<HasilPilih> pilihLokasi(ServiceLokasi service) async {
  try {
    if (!await service.layananAktif()) return const LayananMati();

    IzinLokasi izin = await service.cekIzin();
    if (izin == IzinLokasi.ditolak) {
      izin = await service.mintaIzin();
    }

    switch (izin) {
      case IzinLokasi.diberikan:
        break;
      case IzinLokasi.ditolak:
        return const DitolakSementara();
      case IzinLokasi.ditolakPermanen:
        return const DitolakPermanen();
    }

    final TitikLokasi titik = await service.posisiSekarang();
    return Berhasil(
      'Lokasi ${titik.lintang.toStringAsFixed(5)}, '
      '${titik.bujur.toStringAsFixed(5)}',
    );
  } catch (e) {
    return Gagal('$e');
  }
}
