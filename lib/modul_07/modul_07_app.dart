import 'package:flutter/material.dart';

import '../modul_06/models/hasil_pilih.dart';
import '../modul_06/services/perangkat_nyata.dart';
import 'screens/daftar_tugas_layar.dart';

/// Modul 07: integrasi MVP. Tidak ada fitur baru; yang disatukan adalah
/// model, form, lampiran perangkat, kisi responsif, dan detail tugas.
class Modul07App extends StatelessWidget {
  final PerangkatLampiran? perangkat;
  const Modul07App({super.key, this.perangkat});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Modul 07 - MVP',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0284C7)),
        useMaterial3: true,
      ),
      home: DaftarTugasLayar(perangkat: perangkat ?? PerangkatNyata()),
    );
  }
}
