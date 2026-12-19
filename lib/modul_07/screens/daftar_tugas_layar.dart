import 'package:flutter/material.dart';

import '../../modul_06/models/hasil_pilih.dart';
import '../../modul_06/models/tugas.dart';
import '../../modul_06/screens/detail_tugas_layar.dart';
import '../../modul_06/screens/form_tugas_layar.dart';
import '../widgets/kartu_tugas.dart';
import '../widgets/kisi_kartu.dart';

/// Layar MVP: daftar -> form -> simpan -> detail.
/// Data hanya ada di memori (lihat docs/adr/0001-simpan-tugas-di-memori.md).
class DaftarTugasLayar extends StatefulWidget {
  final PerangkatLampiran perangkat;
  const DaftarTugasLayar({super.key, required this.perangkat});

  @override
  State<DaftarTugasLayar> createState() => _DaftarTugasLayarState();
}

class _DaftarTugasLayarState extends State<DaftarTugasLayar> {
  final List<Tugas> _daftar = tugasAwal();

  Future<void> _tambah() async {
    final Tugas? hasil = await Navigator.of(context).push<Tugas>(
      MaterialPageRoute<Tugas>(
        builder: (_) => FormTugasLayar(perangkat: widget.perangkat),
      ),
    );
    // null = Batal. `mounted` = layar masih aktif.
    if (hasil == null || !mounted) return;
    setState(() => _daftar.add(hasil));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tugas Kuliah (MVP)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: KisiKartu(
          children: <Widget>[
            for (int i = 0; i < _daftar.length; i++)
              KartuTugas(
                tugas: _daftar[i],
                onUbah: (_) =>
                    setState(() => _daftar[i] = _daftar[i].ubahStatus()),
                onBuka: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => DetailTugasLayar(tugas: _daftar[i]),
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _tambah,
        tooltip: 'Tambah tugas',
        child: const Icon(Icons.add),
      ),
    );
  }
}
