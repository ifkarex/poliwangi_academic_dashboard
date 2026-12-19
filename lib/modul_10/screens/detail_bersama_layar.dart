import 'package:flutter/material.dart';

import '../../modul_06/models/tugas.dart';
import '../state/daftar_tugas_notifier.dart';

/// Detail membaca notifier yang sama dengan daftar. Mengubah status di sini
/// langsung terlihat di daftar tanpa memuat ulang.
class DetailBersamaLayar extends StatelessWidget {
  final DaftarTugasNotifier state;
  final int index;

  const DetailBersamaLayar({super.key, required this.state, required this.index});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, Widget? _) {
        if (index >= state.daftar.length) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail tugas')),
            body: const Center(child: Text('Tugas sudah tidak ada.')),
          );
        }
        final Tugas tugas = state.daftar[index];
        return Scaffold(
          appBar: AppBar(title: const Text('Detail tugas')),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(tugas.judul,
                    style: Theme.of(context).textTheme.headlineSmall),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Selesai'),
                  value: tugas.selesai,
                  onChanged: (_) => state.ubah(index),
                ),
                if (tugas.lampiran != null) Text('Lampiran: ${tugas.lampiran}'),
              ],
            ),
          ),
        );
      },
    );
  }
}
