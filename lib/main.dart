import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'modul_02/academic_dashboard_screen.dart';
import 'modul_03/modul_03_app.dart';
import 'modul_04/screens/announcement_list_screen.dart';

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

// Menu utama: pintu masuk ke semua modul praktikum (02, 03, 04)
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
        ],
      ),
    );
  }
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
