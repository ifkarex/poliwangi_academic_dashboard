import 'package:flutter/material.dart';

import '../modul_06/models/hasil_pilih.dart';
import '../modul_06/services/perangkat_nyata.dart';
import '../modul_10/screens/daftar_tugas_layar.dart';
import 'repositories/repositori_memori.dart';
import 'repositories/repositori_tugas.dart';
import 'services/service_tugas.dart';

/// Modul 11: arsitektur MVVM. Layar dan ViewModel (modul 10) tidak diubah;
/// yang baru hanyalah Service dan Repository serta perakitan di sini.
///
/// Jalankan dengan data tetap: `flutter run --dart-define=FIXTURE=true`
/// (bendera tidak berlaku lewat hot reload; hentikan aplikasi dulu).
class Modul11App extends StatelessWidget {
  final PerangkatLampiran? perangkat;
  final RepositoriTugas? repositori;

  const Modul11App({super.key, this.perangkat, this.repositori});

  static RepositoriTugas _rakit() {
    const bool fixture = bool.fromEnvironment('FIXTURE');
    final ServiceTugas service =
        fixture ? const ServiceFixture() : const ServiceSimulasi();
    return RepositoriMemori(service);
  }

  @override
  Widget build(BuildContext context) {
    final RepositoriTugas repo = repositori ?? _rakit();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Modul 11 - MVVM',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0284C7)),
        useMaterial3: true,
      ),
      home: DaftarTugasLayar(
        perangkat: perangkat ?? PerangkatNyata(),
        pemuat: repo.ambil,
      ),
    );
  }
}
