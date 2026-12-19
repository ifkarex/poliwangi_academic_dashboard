import 'package:flutter/material.dart';

import '../models/rekaman_tugas.dart';

class BarisTugas extends StatelessWidget {
  final RekamanTugas rekaman;
  final bool sibuk;
  final VoidCallback onUbah;
  final VoidCallback onHapus;
  final VoidCallback onBuka;

  const BarisTugas({
    super.key,
    required this.rekaman,
    required this.sibuk,
    required this.onUbah,
    required this.onHapus,
    required this.onBuka,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Checkbox(
        value: rekaman.tugas.selesai,
        onChanged: sibuk ? null : (_) => onUbah(),
      ),
      title: Text(rekaman.tugas.judul),
      subtitle: Text(
        rekaman.tugas.selesai ? 'Selesai' : 'Belum selesai',
      ),
      trailing: IconButton(
        tooltip: 'Hapus',
        icon: const Icon(Icons.delete_outline),
        onPressed: sibuk ? null : onHapus,
      ),
      onTap: onBuka,
    );
  }
}
