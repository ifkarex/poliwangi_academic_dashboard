import 'package:flutter/material.dart';

import '../../modul_06/models/tugas.dart';

class KartuTugas extends StatelessWidget {
  final Tugas tugas;
  final ValueChanged<bool?> onUbah;
  final VoidCallback onBuka;

  const KartuTugas({
    super.key,
    required this.tugas,
    required this.onUbah,
    required this.onBuka,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onBuka,
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: <Widget>[
            Checkbox(value: tugas.selesai, onChanged: onUbah),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    tugas.judul,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(tugas.selesai ? 'Selesai' : 'Belum selesai'),
                  if (tugas.lampiran != null)
                    Text(
                      tugas.lampiran!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
