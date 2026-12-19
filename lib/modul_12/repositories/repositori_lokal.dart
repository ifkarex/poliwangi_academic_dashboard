import 'dart:convert';

import '../../modul_06/models/tugas.dart';
import '../models/rekaman_tugas.dart';
import '../services/service_lokal.dart';
import 'repositori_memori.dart';
import 'repositori_tugas.dart';

/// Menyimpan seluruh daftar sebagai satu teks JSON pada satu kunci.
///
/// Tiga keadaan baca yang dibedakan:
/// - kunci belum ada     -> instalasi bersih, kembalikan data awal
/// - `[]`                -> daftar kosong yang sah (BUKAN data awal)
/// - teks bukan JSON sah -> data rusak, lempar `FormatException`
class RepositoriLokal implements RepositoriTugas {
  static const String kunci = 'tugas_kuliah_v1';

  final ServiceLokal _service;
  RepositoriLokal(this._service);

  @override
  Future<List<RekamanTugas>> baca() async {
    final String? mentah = await _service.baca(kunci);
    if (mentah == null) return dataAwalRekaman();
    return _urai(mentah);
  }

  List<RekamanTugas> _urai(String mentah) {
    try {
      final Object? isi = jsonDecode(mentah);
      if (isi is! List<Object?>) {
        throw const FormatException('Bukan daftar.');
      }
      return <RekamanTugas>[
        for (final Object? e in isi)
          RekamanTugas.dariJson(e as Map<String, Object?>),
      ];
    } on FormatException {
      throw const FormatException('Data tugas tersimpan rusak.');
    } on TypeError {
      throw const FormatException('Data tugas tersimpan rusak.');
    }
  }

  Future<void> _simpan(List<RekamanTugas> data) {
    final String teks = jsonEncode(
      <Map<String, Object?>>[for (final RekamanTugas r in data) r.keJson()],
    );
    return _service.tulis(kunci, teks);
  }

  @override
  Future<void> tambah(Tugas tugas) async {
    final List<RekamanTugas> data = await baca();
    data.add(RekamanTugas(idBerikutnya(data), tugas));
    await _simpan(data);
  }

  @override
  Future<void> ubah(RekamanTugas rekaman) async {
    final List<RekamanTugas> data = await baca();
    final int i = data.indexWhere((RekamanTugas r) => r.id == rekaman.id);
    if (i < 0) return;
    data[i] = rekaman;
    await _simpan(data);
  }

  @override
  Future<void> hapus(int id) async {
    final List<RekamanTugas> data = await baca();
    data.removeWhere((RekamanTugas r) => r.id == id);
    await _simpan(data);
  }
}
