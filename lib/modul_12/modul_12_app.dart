import 'package:flutter/material.dart';

import '../modul_06/models/hasil_pilih.dart';
import '../modul_06/services/perangkat_nyata.dart';
import 'repositories/repositori_lokal.dart';
import 'repositories/repositori_tugas.dart';
import 'screens/daftar_tugas_layar.dart';
import 'services/service_lokal.dart';

/// Modul 12: penyimpanan lokal. Tugas tetap ada setelah aplikasi dijalankan
/// ulang.
///
/// Klasifikasi data:
/// - daftar tugas            -> data biasa  -> preferensi lewat `ServiceLokal`
/// - salinan respons (m. 13) -> cache       -> preferensi lewat `ServiceLokal`
/// - token sesi (m. 14)      -> rahasia     -> secure storage, BUKAN preferensi
/// - sandi                   -> tidak disimpan sama sekali
class Modul12App extends StatelessWidget {
  final PerangkatLampiran? perangkat;
  final RepositoriTugas? repositori;

  const Modul12App({super.key, this.perangkat, this.repositori});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Modul 12 - Penyimpanan Lokal',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0284C7)),
        useMaterial3: true,
      ),
      home: DaftarTugasLayar(
        perangkat: perangkat ?? PerangkatNyata(),
        repositori: repositori ?? RepositoriLokal(ServiceLokalPreferensi()),
      ),
    );
  }
}
