import 'package:flutter/material.dart';

import '../modul_06/models/hasil_pilih.dart';
import '../modul_06/services/perangkat_nyata.dart';
import '../modul_12/services/service_lokal.dart';
import 'repositories/repositori_api.dart';
import 'repositories/repositori_cache.dart';
import 'screens/daftar_tugas_layar.dart';
import 'services/server_latihan.dart';
import 'services/service_tugas_api.dart';

/// Modul 13: REST API (HTTP, JSON, CRUD, pagination).
///
/// Server di sini adalah `ServerLatihan` (MockClient di dalam aplikasi), jadi
/// tidak ada jaringan sungguhan. Pengayaan cache:
/// `flutter run --dart-define=LATIHAN_CACHE=true`.
class Modul13App extends StatefulWidget {
  final PerangkatLampiran? perangkat;
  final ServerLatihan? server;
  final ServiceLokal? lokal;

  const Modul13App({super.key, this.perangkat, this.server, this.lokal});

  @override
  State<Modul13App> createState() => _Modul13AppState();
}

class _Modul13AppState extends State<Modul13App> {
  late final ServerLatihan _server;
  late final RepositoriDaftarApi _repositori;

  @override
  void initState() {
    super.initState();
    _server = widget.server ?? ServerLatihan();
    final RepositoriDaftarApi api =
        RepositoriApi(ServiceTugasApi(_server.klien));
    const bool pakaiCache = bool.fromEnvironment('LATIHAN_CACHE');
    _repositori = pakaiCache
        ? RepositoriCache(api, widget.lokal ?? ServiceLokalPreferensi())
        : api;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Modul 13 - REST API',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0284C7)),
        useMaterial3: true,
      ),
      home: DaftarTugasLayar(
        perangkat: widget.perangkat ?? PerangkatNyata(),
        repositori: _repositori,
        simulasi503: _server.gangguBerikut,
      ),
    );
  }
}
