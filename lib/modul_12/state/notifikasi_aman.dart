import 'package:flutter/foundation.dart';

/// Operasi asinkron bisa selesai setelah layar ditutup. Mixin ini mencegah
/// `notifyListeners()` dipanggil pada notifier yang sudah di-dispose.
mixin NotifikasiAman on ChangeNotifier {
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
