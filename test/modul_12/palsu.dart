import 'package:poliwangi_academic_dashboard/modul_12/services/service_lokal.dart';

/// Penyimpanan teks di memori untuk uji. Menghitung jumlah tulis dan bisa
/// dipaksa gagal menulis.
class ServiceLokalPalsu implements ServiceLokal {
  final Map<String, String> isi;
  bool gagalTulis;
  int jumlahTulis = 0;

  ServiceLokalPalsu({Map<String, String>? isi, this.gagalTulis = false})
      : isi = isi ?? <String, String>{};

  @override
  Future<String?> baca(String kunci) async => isi[kunci];

  @override
  Future<void> tulis(String kunci, String nilai) async {
    if (gagalTulis) throw StateError('tulis gagal');
    jumlahTulis++;
    isi[kunci] = nilai;
  }

  @override
  Future<void> hapus(String kunci) async {
    isi.remove(kunci);
  }
}
