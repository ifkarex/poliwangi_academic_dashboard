import '../models/hasil_pilih.dart';

/// Sumber nama berkas. Implementasi nyata (paket `file_picker`) termasuk
/// pengayaan pertemuan 06 dan belum dipasang di proyek ini.
abstract interface class SumberBerkas {
  /// Mengembalikan nama berkas, atau `null` jika pemilih ditutup.
  Future<String?> pilihNama();
}

class PemilihBerkas {
  final SumberBerkas? _sumber;
  const PemilihBerkas([this._sumber]);

  Future<HasilPilih> pilih() async {
    final SumberBerkas? sumber = _sumber;
    if (sumber == null) {
      return const Gagal(
        'Pemilih berkas belum dipasang (pengayaan: paket file_picker).',
      );
    }
    try {
      final String? nama = await sumber.pilihNama();
      if (nama == null) return const Dibatalkan();
      return Berhasil('Berkas $nama');
    } catch (e) {
      return Gagal('$e');
    }
  }
}
