import 'package:flutter/material.dart';

import '../../modul_06/models/hasil_pilih.dart';
import '../../modul_06/models/tugas.dart';
import '../../modul_06/screens/form_tugas_layar.dart';
import '../../modul_09/services/simulasi_tugas.dart';
import '../../modul_09/widgets/isi_daftar_tugas.dart';
import '../../modul_09/widgets/progres_sinkron.dart';
import '../state/daftar_tugas_notifier.dart';
import 'detail_bersama_layar.dart';

class DaftarTugasLayar extends StatefulWidget {
  final PerangkatLampiran perangkat;

  /// Sumber data. Diisi `repositori.ambil` pada modul 11; bawaannya simulasi.
  final PemuatTugas? pemuat;

  const DaftarTugasLayar({super.key, required this.perangkat, this.pemuat});

  @override
  State<DaftarTugasLayar> createState() => _DaftarTugasLayarState();
}

class _DaftarTugasLayarState extends State<DaftarTugasLayar> {
  late final DaftarTugasNotifier _state;
  Skenario _skenario = Skenario.berhasil;

  @override
  void initState() {
    super.initState();
    _state = DaftarTugasNotifier(pemuat: widget.pemuat);
    _state.muat(_skenario);
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  void _pilihSkenario(Skenario s) {
    _skenario = s;
    _state.muat(s);
  }

  Future<void> _tambah() async {
    final Tugas? hasil = await Navigator.of(context).push<Tugas>(
      MaterialPageRoute<Tugas>(
        builder: (_) => FormTugasLayar(perangkat: widget.perangkat),
      ),
    );
    if (hasil == null || !mounted) return;
    _state.tambah(hasil);
  }

  Widget _badan() {
    if (_state.memuat) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_state.gagal) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Text('Data tidak dapat dimuat.'),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => _pilihSkenario(Skenario.berhasil),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }
    final List<Tugas> daftar = _state.daftar;
    if (daftar.isEmpty) {
      return const Center(child: Text('Belum ada tugas.'));
    }
    return IsiDaftarTugas(
      daftar: daftar,
      onUbah: _state.ubah,
      onBuka: (int i) => Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => DetailBersamaLayar(state: _state, index: i),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (BuildContext context, Widget? _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Tugas Kuliah (State)')),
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
                            onSelected: (_) => setState(() => _pilihSkenario(s)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(child: _badan()),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: (_state.memuat || _state.gagal) ? null : _tambah,
            tooltip: 'Tambah tugas',
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
