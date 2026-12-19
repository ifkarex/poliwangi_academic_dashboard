import 'package:flutter/foundation.dart';

import '../../modul_06/models/tugas.dart';
import '../../modul_09/services/simulasi_tugas.dart';

typedef PemuatTugas = Future<List<Tugas>> Function(Skenario skenario);

/// Satu sumber kebenaran untuk daftar dan detail. Setiap perubahan memanggil
/// `notifyListeners()` sehingga semua layar yang mendengarkan ikut diperbarui.
class DaftarTugasNotifier extends ChangeNotifier {
  final PemuatTugas _pemuat;

  DaftarTugasNotifier({PemuatTugas? pemuat}) : _pemuat = pemuat ?? muatSimulasi;

  bool _memuat = false;
  bool _gagal = false;
  List<Tugas> _daftar = <Tugas>[];
  // Judul tugas yang ditambah pengguna: bertahan walau server memuat ulang.
  final Set<String> _judulLokal = <String>{};

  bool get memuat => _memuat;
  bool get gagal => _gagal;
  List<Tugas> get daftar => List<Tugas>.unmodifiable(_daftar);

  Future<void> muat(Skenario skenario) async {
    _memuat = true;
    _gagal = false;
    notifyListeners();
    try {
      final List<Tugas> hasil = await _pemuat(skenario);
      final Map<String, Tugas> lama = <String, Tugas>{
        for (final Tugas t in _daftar) t.judul: t,
      };
      final Set<String> judulHasil = <String>{for (final Tugas t in hasil) t.judul};
      _daftar = <Tugas>[
        // Status yang sudah diubah pengguna dipertahankan.
        for (final Tugas t in hasil) lama[t.judul] ?? t,
        for (final Tugas t in _daftar)
          if (_judulLokal.contains(t.judul) && !judulHasil.contains(t.judul)) t,
      ];
    } catch (_) {
      _gagal = true;
    } finally {
      _memuat = false;
    }
    notifyListeners();
  }

  void tambah(Tugas tugas) {
    _judulLokal.add(tugas.judul);
    _daftar = <Tugas>[..._daftar, tugas];
    _perbaruiDaftar();
  }

  void ubah(int index) {
    _daftar = List<Tugas>.generate(
      _daftar.length,
      (int i) => i == index ? _daftar[i].ubahStatus() : _daftar[i],
    );
    _perbaruiDaftar();
  }

  void _perbaruiDaftar() {
    notifyListeners();
  }

  // Pemuatan yang selesai setelah layar ditutup tidak boleh memberi
  // notifikasi ke notifier yang sudah di-dispose.
  bool _dibuang = false;

  @override
  void notifyListeners() {
    if (_dibuang) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _dibuang = true;
    super.dispose();
  }
}
