import 'package:flutter/foundation.dart';

import '../../modul_06/models/tugas.dart';
import '../models/rekaman_tugas.dart';
import '../repositories/repositori_tugas.dart';
import 'notifikasi_aman.dart';

class DaftarTugasNotifier extends ChangeNotifier with NotifikasiAman {
  final RepositoriTugas _repo;
  DaftarTugasNotifier(this._repo);

  List<RekamanTugas> _rekaman = <RekamanTugas>[];
  bool _memuat = false;
  bool _gagalMuat = false;
  bool _sibuk = false;
  String? _pesan;

  List<RekamanTugas> get rekaman => List<RekamanTugas>.unmodifiable(_rekaman);
  bool get memuat => _memuat;
  bool get gagalMuat => _gagalMuat;

  /// Operasi tulis sedang berjalan: tombol aksi dinonaktifkan.
  bool get sibuk => _sibuk;
  String? get pesan => _pesan;

  RekamanTugas? cari(int id) {
    for (final RekamanTugas r in _rekaman) {
      if (r.id == id) return r;
    }
    return null;
  }

  Future<void> muat() async {
    _memuat = true;
    _gagalMuat = false;
    _pesan = null;
    notifyListeners();
    try {
      _rekaman = await _repo.baca();
    } catch (_) {
      _gagalMuat = true;
    } finally {
      _memuat = false;
    }
    notifyListeners();
  }

  Future<void> tambah(Tugas tugas) => _jalankan(() => _repo.tambah(tugas));

  Future<void> ubahStatus(int id) {
    final RekamanTugas? r = cari(id);
    if (r == null) return Future<void>.value();
    return _jalankan(() => _repo.ubah(r.denganTugas(r.tugas.ubahStatus())));
  }

  Future<void> hapus(int id) => _jalankan(() => _repo.hapus(id));

  /// Tandai sibuk -> jalankan aksi -> baca ulang -> selesai.
  /// Dua operasi tidak boleh berjalan bersamaan.
  Future<void> _jalankan(Future<void> Function() aksi) async {
    if (_sibuk) return;
    _sibuk = true;
    _pesan = null;
    notifyListeners();
    try {
      await aksi();
      _rekaman = await _repo.baca();
    } catch (_) {
      _pesan = 'Perubahan tidak dapat disimpan.';
    } finally {
      _sibuk = false;
    }
    notifyListeners();
  }
}
