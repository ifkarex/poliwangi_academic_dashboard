import 'package:flutter/material.dart';

import '../../modul_06/models/hasil_pilih.dart';
import '../../modul_06/models/tugas.dart';
import '../../modul_06/screens/detail_tugas_layar.dart';
import '../../modul_06/screens/form_tugas_layar.dart';
import '../services/simulasi_tugas.dart';
import '../widgets/isi_daftar_tugas.dart';
import '../widgets/progres_sinkron.dart';
import '../widgets/tampilan_tugas.dart';

class DaftarTugasLayar extends StatefulWidget {
  final PerangkatLampiran perangkat;
  const DaftarTugasLayar({super.key, required this.perangkat});

  @override
  State<DaftarTugasLayar> createState() => _DaftarTugasLayarState();
}

class _DaftarTugasLayarState extends State<DaftarTugasLayar> {
  Skenario _skenario = Skenario.berhasil;
  // Future dibuat sekali di initState / saat tombol ditekan, BUKAN di build().
  late Future<Object?> _hasil;
  List<Tugas> _dasar = <Tugas>[];
  final List<Tugas> _tambahan = <Tugas>[];
  bool _siap = false;

  @override
  void initState() {
    super.initState();
    _hasil = _mulaiMuat();
  }

  Future<Object?> _mulaiMuat() {
    _siap = false;
    return muatSimulasi(_skenario).then<Object?>((List<Tugas> data) {
      _dasar = data;
      if (mounted) setState(() => _siap = true);
      return data;
    });
  }

  void _pilihSkenario(Skenario s) {
    setState(() {
      _skenario = s;
      _hasil = _mulaiMuat();
    });
  }

  void _cobaLagi() => _pilihSkenario(Skenario.berhasil);

  List<Tugas> get _gabungan => <Tugas>[..._dasar, ..._tambahan];

  void _ubah(int i) {
    setState(() {
      if (i < _dasar.length) {
        _dasar = <Tugas>[
          for (int j = 0; j < _dasar.length; j++)
            j == i ? _dasar[j].ubahStatus() : _dasar[j],
        ];
      } else {
        final int k = i - _dasar.length;
        _tambahan[k] = _tambahan[k].ubahStatus();
      }
    });
  }

  Future<void> _tambah() async {
    final Tugas? hasil = await Navigator.of(context).push<Tugas>(
      MaterialPageRoute<Tugas>(
        builder: (_) => FormTugasLayar(perangkat: widget.perangkat),
      ),
    );
    if (hasil == null || !mounted) return;
    setState(() => _tambahan.add(hasil));
  }

  @override
  Widget build(BuildContext context) {
    final List<Tugas> daftar = _gabungan;
    return Scaffold(
      appBar: AppBar(title: const Text('Tugas Kuliah (Async)')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const ProgresSinkron(),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: <Widget>[
                    for (final Skenario s in Skenario.values)
                      ChoiceChip(
                        label: Text(s.name),
                        selected: _skenario == s,
                        onSelected: (_) => _pilihSkenario(s),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TampilanTugas(
              hasil: _hasil,
              kosong: daftar.isEmpty,
              onCobaLagi: _cobaLagi,
              isi: IsiDaftarTugas(
                daftar: daftar,
                onUbah: _ubah,
                onBuka: (int i) => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => DetailTugasLayar(tugas: daftar[i]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      // Aktif hanya saat daftar sudah dimuat dan tidak gagal.
      floatingActionButton: FloatingActionButton(
        onPressed: _siap ? _tambah : null,
        tooltip: 'Tambah tugas',
        child: const Icon(Icons.add),
      ),
    );
  }
}
