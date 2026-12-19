import 'package:flutter/material.dart';

import '../../modul_06/models/tugas.dart';

/// Isi daftar saat data tersedia.
class IsiDaftarTugas extends StatelessWidget {
  final List<Tugas> daftar;
  final ValueChanged<int> onUbah;
  final ValueChanged<int>? onBuka;

  const IsiDaftarTugas({
    super.key,
    required this.daftar,
    required this.onUbah,
    this.onBuka,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: daftar.length,
      itemBuilder: (BuildContext context, int i) {
        final Tugas t = daftar[i];
        return ListTile(
          leading: Checkbox(value: t.selesai, onChanged: (_) => onUbah(i)),
          title: Text(t.judul),
          subtitle: Text(
            t.lampiran == null
                ? (t.selesai ? 'Selesai' : 'Belum selesai')
                : '${t.selesai ? 'Selesai' : 'Belum selesai'} · ${t.lampiran}',
          ),
          onTap: onBuka == null ? null : () => onBuka!(i),
        );
      },
    );
  }
}
