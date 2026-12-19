import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan teks berkunci. Hanya untuk data biasa dan cache;
/// rahasia (token) TIDAK boleh lewat sini (lihat modul 14: `ServiceAman`).
abstract interface class ServiceLokal {
  /// `null` berarti kunci belum pernah ditulis.
  Future<String?> baca(String kunci);
  Future<void> tulis(String kunci, String nilai);
  Future<void> hapus(String kunci);
}

class ServiceLokalPreferensi implements ServiceLokal {
  final SharedPreferencesAsync _prefs;
  ServiceLokalPreferensi([SharedPreferencesAsync? prefs])
      : _prefs = prefs ?? SharedPreferencesAsync();

  @override
  Future<String?> baca(String kunci) => _prefs.getString(kunci);

  @override
  Future<void> tulis(String kunci, String nilai) =>
      _prefs.setString(kunci, nilai);

  @override
  Future<void> hapus(String kunci) => _prefs.remove(kunci);
}
