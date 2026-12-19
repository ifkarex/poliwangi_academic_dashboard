import 'package:flutter/material.dart';

import '../modul_06/models/hasil_pilih.dart';
import '../modul_06/services/perangkat_nyata.dart';
import 'screens/daftar_tugas_layar.dart';

/// Modul 10: state bersama dengan `ChangeNotifier`.
class Modul10App extends StatelessWidget {
  final PerangkatLampiran? perangkat;
  const Modul10App({super.key, this.perangkat});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Modul 10 - State Bersama',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0284C7)),
        useMaterial3: true,
      ),
      home: DaftarTugasLayar(perangkat: perangkat ?? PerangkatNyata()),
    );
  }
}
