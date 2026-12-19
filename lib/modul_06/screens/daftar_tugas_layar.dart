import 'package:flutter/material.dart';

import '../models/hasil_pilih.dart';
import '../models/tugas.dart';
import 'detail_tugas_layar.dart';
import 'form_tugas_layar.dart';

class DaftarTugasLayar extends StatefulWidget {
  final PerangkatLampiran perangkat;
  const DaftarTugasLayar({super.key, required this.perangkat});

  @override
  State<DaftarTugasLayar> createState() => _DaftarTugasLayarState();
}

class _DaftarTugasLayarState extends State<DaftarTugasLayar> {
  // State di dalam State (bukan di build) agar tidak ter-reset saat rebuild.
  final List<Tugas> _daftar = tugasAwal();

  Future<void> _tambah() async {
    final Tugas? hasil = await Navigator.of(context).push<Tugas>(
      MaterialPageRoute<Tugas>(
        builder: (_) => FormTugasLayar(perangkat: widget.perangkat),
      ),
    );
    if (hasil == null || !mounted) return;
    setState(() => _daftar.add(hasil));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tugas Kuliah')),
      body: ListView.builder(
        itemCount: _daftar.length,
        itemBuilder: (BuildContext context, int i) {
          final Tugas t = _daftar[i];
          return ListTile(
            leading: Checkbox(
              value: t.selesai,
              onChanged: (_) => setState(() => _daftar[i] = t.ubahStatus()),
            ),
            title: Text(t.judul),
            subtitle: t.lampiran == null ? null : Text(t.lampiran!),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => DetailTugasLayar(tugas: t),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _tambah,
        tooltip: 'Tambah tugas',
        child: const Icon(Icons.add),
      ),
    );
  }
}
