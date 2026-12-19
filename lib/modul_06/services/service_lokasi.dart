import 'package:geolocator/geolocator.dart';

enum IzinLokasi { diberikan, ditolak, ditolakPermanen }

class TitikLokasi {
  final double lintang;
  final double bujur;
  const TitikLokasi(this.lintang, this.bujur);
}

/// Pembungkus tipis atas plugin lokasi agar logika pemilihan bisa diuji
/// tanpa plugin sungguhan.
abstract interface class ServiceLokasi {
  Future<bool> layananAktif();
  Future<IzinLokasi> cekIzin();
  Future<IzinLokasi> mintaIzin();
  Future<TitikLokasi> posisiSekarang();
  Future<void> bukaPengaturan();
}

class ServiceLokasiGeolocator implements ServiceLokasi {
  const ServiceLokasiGeolocator();

  IzinLokasi _petakan(LocationPermission izin) {
    switch (izin) {
      case LocationPermission.always:
      case LocationPermission.whileInUse:
        return IzinLokasi.diberikan;
      case LocationPermission.deniedForever:
        return IzinLokasi.ditolakPermanen;
      case LocationPermission.denied:
      case LocationPermission.unableToDetermine:
        return IzinLokasi.ditolak;
    }
  }

  @override
  Future<bool> layananAktif() => Geolocator.isLocationServiceEnabled();

  @override
  Future<IzinLokasi> cekIzin() async =>
      _petakan(await Geolocator.checkPermission());

  @override
  Future<IzinLokasi> mintaIzin() async =>
      _petakan(await Geolocator.requestPermission());

  @override
  Future<TitikLokasi> posisiSekarang() async {
    final Position p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return TitikLokasi(p.latitude, p.longitude);
  }

  @override
  Future<void> bukaPengaturan() async {
    await Geolocator.openAppSettings();
  }
}
