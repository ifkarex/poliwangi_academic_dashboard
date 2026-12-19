import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'modul_02/academic_dashboard_screen.dart';
import 'modul_03/modul_03_app.dart';
import 'modul_04/screens/announcement_list_screen.dart';
import 'modul_06/modul_06_app.dart';
import 'modul_07/modul_07_app.dart';
import 'modul_08/modul_08_app.dart';
import 'modul_09/modul_09_app.dart';
import 'modul_10/modul_10_app.dart';
import 'modul_11/modul_11_app.dart';
import 'modul_12/modul_12_app.dart';
import 'modul_13/modul_13_app.dart';

void main() {
  runApp(
    // ProviderScope dipasang sekali di root agar seluruh provider Riverpod
    // (dipakai oleh modul_04, dan modul_03 lewat scope-nya sendiri) berjalan.
    const ProviderScope(
      child: PoliwangiProfileApp(),
    ),
  );
}

class PoliwangiProfileApp extends StatelessWidget {
  const PoliwangiProfileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Profil Mahasiswa TRPL',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0284C7)), // Biru Poliwangi
        useMaterial3: true,
      ),
      home: const HomeMenuScreen(),
    );
  }
}

// Menu utama: pintu masuk ke semua modul praktikum (02 sampai 13)
class HomeMenuScreen extends StatelessWidget {
  const HomeMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Profil Mahasiswa TRPL', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0284C7),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _MenuCard(
            icon: Icons.dashboard_customize_outlined,
            title: 'Dashboard Akademik',
            subtitle: 'Modul 02 — Ringkasan mata kuliah semester ini',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AcademicDashboardScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _MenuCard(
            icon: Icons.fact_check_outlined,
            title: 'Rencana Studi (KRS)',
            subtitle: 'Modul 03 — Kelola KRS dengan Riverpod & GoRouter',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const Modul03App()),
            ),
          ),
          const SizedBox(height: 12),
          _MenuCard(
            icon: Icons.campaign_outlined,
            title: 'Portal Pengumuman',
            subtitle: 'Modul 04 — Pengumuman akademik dari server',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AnnouncementListScreen()),
            ),
          ),
          _menuModul(context, Icons.devices_other_outlined, 'Plugin Perangkat',
              'Modul 06 — Foto, berkas, lokasi, dan izin', const Modul06App()),
          _menuModul(context, Icons.merge_type, 'Integrasi MVP',
              'Modul 07 — Daftar, form, simpan, detail', const Modul07App()),
          _menuModul(context, Icons.rule_folder_outlined, 'UTS',
              'Modul 08 — Lima skenario uji MVP', const Modul08App()),
          _menuModul(context, Icons.sync, 'Pemrograman Asinkron',
              'Modul 09 — Future, Stream, dan penanganan galat', const Modul09App()),
          _menuModul(context, Icons.hub_outlined, 'State Bersama',
              'Modul 10 — ChangeNotifier untuk daftar dan detail', const Modul10App()),
          _menuModul(context, Icons.layers_outlined, 'Arsitektur MVVM',
              'Modul 11 — Service, Repository, ViewModel', const Modul11App()),
          _menuModul(context, Icons.save_outlined, 'Penyimpanan Lokal',
              'Modul 12 — Tugas bertahan setelah aplikasi ditutup', const Modul12App()),
          _menuModul(context, Icons.cloud_outlined, 'REST API',
              'Modul 13 — HTTP, JSON, CRUD, dan pagination', const Modul13App()),
        ],
      ),
    );
  }
}

// Kartu menu untuk modul yang membuka aplikasinya sendiri (MaterialApp sendiri).
Widget _menuModul(BuildContext context, IconData icon, String title,
    String subtitle, Widget tujuan) {
  return Padding(
    padding: const EdgeInsets.only(top: 12),
    child: _MenuCard(
      icon: icon,
      title: title,
      subtitle: subtitle,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => tujuan),
      ),
    ),
  );
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: const Color(0xFFE0F2FE),
          child: Icon(icon, color: const Color(0xFF0284C7)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
