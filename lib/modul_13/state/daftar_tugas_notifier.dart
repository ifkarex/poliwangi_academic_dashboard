import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../modul_06/models/tugas.dart';
import '../../modul_12/models/rekaman_tugas.dart';
import '../../modul_12/state/notifikasi_aman.dart';
import '../models/tugas_dto.dart';
import '../repositories/repositori_api.dart';
import '../services/galat_http.dart';

class DaftarTugasNotifier extends ChangeNotifier with NotifikasiAman {
  final RepositoriDaftarApi _repo;
  final int batas;

  DaftarTugasNotifier(this._repo, {this.batas = 5});

  List<RekamanTugas> _isi = <RekamanTugas>[];
  int _halamanTerbuka = 0;
  bool _adaLagi = false;
  bool _memuat = false;
  bool _gagalMuat = false;
  bool _memuatLagi = false;
  bool _sibuk = false;
  String? _pesan;
  String? _pesanHalaman;
  DateTime? _dariCache;

  List<RekamanTugas> get isi => List<RekamanTugas>.unmodifiable(_isi);
  bool get adaLagi => _adaLagi;
  bool get memuat => _memuat;
  bool get gagalMuat => _gagalMuat;
  bool get memuatLagi => _memuatLagi;
  bool get sibuk => _sibuk;
  String? get pesan => _pesan;

  /// Pesan galat saat memuat halaman berikutnya. Item lama tetap tampil.
  String? get pesanHalaman => _pesanHalaman;

  /// Waktu simpan bila daftar yang tampil adalah salinan cache.
  DateTime? get dariCache => _dariCache;

  String _teksGalat(Object e, {required String untuk}) {
    if (e is GalatHttp) {
      if (e.status == 503) return '$untuk: server sedang tidak tersedia (503).';
      if (e.status == 400) return '$untuk: permintaan ditolak server (400).';
      return '$untuk: server menjawab ${e.status}.';
    }
    return '$untuk: tidak dapat terhubung ke server.';
  }

  /// Memuat halaman 1 dari awal.
  Future<void> muat() async {
    _memuat = true;
    _gagalMuat = false;
    _pesan = null;
    _pesanHalaman = null;
    notifyListeners();
    try {
      final HalamanDto h = await _repo.baca(1, batas);
      _isi = <RekamanTugas>[for (final TugasDto t in h.isi) t.keRekaman()];
      _halamanTerbuka = 1;
      _adaLagi = h.adaLagi;
      _dariCache = h.dariCache;
    } catch (e) {
      _gagalMuat = true;
      _pesan = _teksGalat(e, untuk: 'Data tidak dapat dimuat');
    } finally {
      _memuat = false;
    }
    notifyListeners();
  }

  /// Menambahkan halaman berikutnya ke daftar yang sudah ada.
  Future<void> muatLagi() async {
    if (!_adaLagi || _memuatLagi || _memuat) return;
    _memuatLagi = true;
    _pesanHalaman = null;
    notifyListeners();
    try {
      final HalamanDto h = await _repo.baca(_halamanTerbuka + 1, batas);
      _isi = <RekamanTugas>[
        ..._isi,
        for (final TugasDto t in h.isi) t.keRekaman(),
      ];
      _halamanTerbuka++;
      _adaLagi = h.adaLagi;
    } catch (e) {
      _pesanHalaman = _teksGalat(e, untuk: 'Halaman berikutnya gagal dimuat');
    } finally {
      _memuatLagi = false;
    }
    notifyListeners();
  }

  Future<void> tambah(Tugas tugas) => _jalankan(() => _repo.tambah(tugas));

  Future<void> ubahStatus(int id) {
    RekamanTugas? r;
    for (final RekamanTugas x in _isi) {
      if (x.id == id) r = x;
    }
    if (r == null) return Future<void>.value();
    final RekamanTugas ada = r;
    return _jalankan(
      () => _repo.ubah(ada.denganTugas(ada.tugas.ubahStatus())),
    );
  }

  Future<void> hapus(int id) => _jalankan(() => _repo.hapus(id));

  /// Setelah tambah/ubah/hapus: baca ulang halaman 1 sebanyak jumlah halaman
  /// terbuka x batas, dengan SATU permintaan.
  Future<void> _jalankan(Future<void> Function() aksi) async {
    if (_sibuk) return;
    _sibuk = true;
    _pesan = null;
    notifyListeners();
    try {
      await aksi();
      final int ukuran = math.min(math.max(_halamanTerbuka, 1) * batas, 50);
      final HalamanDto h = await _repo.baca(1, ukuran);
      _isi = <RekamanTugas>[for (final TugasDto t in h.isi) t.keRekaman()];
      _adaLagi = h.adaLagi;
      _dariCache = h.dariCache;
    } catch (e) {
      // Daftar yang sudah tampil tidak dikosongkan.
      _pesan = _teksGalat(e, untuk: 'Perubahan gagal');
    } finally {
      _sibuk = false;
    }
    notifyListeners();
  }
}
