import 'package:flutter/material.dart';

import '../models/tugas.dart';

class DetailTugasLayar extends StatelessWidget {
  final Tugas tugas;
  const DetailTugasLayar({super.key, required this.tugas});

  @override
  Widget build(BuildContext context) {
    final String? lampiran = tugas.lampiran;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail tugas')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(tugas.judul, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(tugas.selesai ? 'Status: Selesai' : 'Status: Belum selesai'),
            if (lampiran != null) ...<Widget>[
              const SizedBox(height: 8),
              Text('Lampiran: $lampiran'),
            ],
          ],
        ),
      ),
    );
  }
}
