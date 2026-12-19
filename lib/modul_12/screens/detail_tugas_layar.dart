import 'package:flutter/material.dart';

import '../models/rekaman_tugas.dart';
import '../state/daftar_tugas_notifier.dart';

/// Detail dicari berdasarkan ID. Jika tugas sudah dihapus, layar menampilkan
/// "Tugas sudah tidak ada." (bukan galat indeks).
class DetailTugasLayar extends StatelessWidget {
  final DaftarTugasNotifier state;
  final int id;
  const DetailTugasLayar({super.key, required this.state, required this.id});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, Widget? _) {
        final RekamanTugas? r = state.cari(id);
        return Scaffold(
          appBar: AppBar(title: const Text('Detail tugas')),
          body: r == null
              ? const Center(child: Text('Tugas sudah tidak ada.'))
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(r.tugas.judul,
                          style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 8),
                      Text(r.tugas.selesai
                          ? 'Status: Selesai'
                          : 'Status: Belum selesai'),
                      if (r.tugas.lampiran != null)
                        Text('Lampiran: ${r.tugas.lampiran}'),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
