import 'dart:convert';

import '../../modul_06/models/tugas.dart';
import '../../modul_12/models/rekaman_tugas.dart';
import '../../modul_12/services/service_lokal.dart';
import '../models/tugas_dto.dart';
import '../services/galat_http.dart';
import 'repositori_api.dart';

/// Pengayaan: menyimpan salinan halaman 1. Saat server menjawab 503, salinan
/// itu ditampilkan (dengan waktu simpan) asalkan umurnya tidak melewati batas.
/// Cache adalah data biasa, jadi lewat `ServiceLokal`, bukan secure storage.
class RepositoriCache implements RepositoriDaftarApi {
  static const String kunci = 'cache_tugas_halaman1';

  final RepositoriDaftarApi _dalam;
  final ServiceLokal _lokal;
  final DateTime Function() _sekarang;
  final Duration umurMaks;

  RepositoriCache(
    this._dalam,
    this._lokal, {
    DateTime Function()? sekarang,
    this.umurMaks = const Duration(minutes: 10),
  }) : _sekarang = sekarang ?? DateTime.now;

  @override
  Future<HalamanDto> baca(int halaman, int batas) async {
    try {
      final HalamanDto hasil = await _dalam.baca(halaman, batas);
      if (halaman == 1) await _simpan(hasil);
      return hasil;
    } on GalatHttp catch (e) {
      if (e.status == 503 && halaman == 1) {
        final HalamanDto? lama = await _bacaCache();
        if (lama != null) return lama;
      }
      rethrow;
    }
  }

  Future<void> _simpan(HalamanDto halaman) {
    final String teks = jsonEncode(<String, Object?>{
      'disimpan': _sekarang().toIso8601String(),
      'halaman': halaman.keJson(),
    });
    return _lokal.tulis(kunci, teks);
  }

  Future<HalamanDto?> _bacaCache() async {
    final String? mentah = await _lokal.baca(kunci);
    if (mentah == null) return null;
    try {
      final Map<String, Object?> isi = jsonDecode(mentah) as Map<String, Object?>;
      final DateTime disimpan = DateTime.parse(isi['disimpan'] as String);
      // Salinan yang terlalu tua ditolak: lebih baik galat jujur daripada
      // data basi yang tampak segar.
      if (_sekarang().difference(disimpan) > umurMaks) return null;
      return HalamanDto.dariJson(
        isi['halaman'] as Map<String, Object?>,
        dariCache: disimpan,
      );
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  @override
  Future<void> tambah(Tugas tugas) => _dalam.tambah(tugas);

  @override
  Future<void> ubah(RekamanTugas rekaman) => _dalam.ubah(rekaman);

  @override
  Future<void> hapus(int id) => _dalam.hapus(id);
}
