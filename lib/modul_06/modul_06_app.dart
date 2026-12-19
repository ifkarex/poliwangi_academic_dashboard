import 'package:flutter/material.dart';

import 'models/hasil_pilih.dart';
import 'screens/daftar_tugas_layar.dart';
import 'services/perangkat_nyata.dart';

/// Modul 06: plugin perangkat, izin, dan privasi.
/// Untuk menguji keadaan izin tanpa perangkat, berikan `PerangkatTiruan`.
class Modul06App extends StatelessWidget {
  final PerangkatLampiran? perangkat;
  const Modul06App({super.key, this.perangkat});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Modul 06 - Plugin Perangkat',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0284C7)),
        useMaterial3: true,
      ),
      home: DaftarTugasLayar(perangkat: perangkat ?? PerangkatNyata()),
    );
  }
}
