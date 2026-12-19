import 'package:flutter/material.dart';

import '../../modul_06/models/hasil_pilih.dart';
import '../../modul_06/models/tugas.dart';
import '../../modul_06/screens/form_tugas_layar.dart';
import '../models/rekaman_tugas.dart';
import '../repositories/repositori_tugas.dart';
import '../state/daftar_tugas_notifier.dart';
import '../widgets/baris_tugas.dart';
import '../widgets/status_daftar.dart';
import 'detail_tugas_layar.dart';

class DaftarTugasLayar extends StatefulWidget {
  final PerangkatLampiran perangkat;
  final RepositoriTugas repositori;
  final String sumber;

  const DaftarTugasLayar({
    super.key,
    required this.perangkat,
    required this.repositori,
    this.sumber = 'penyimpanan lokal',
  });

  @override
  State<DaftarTugasLayar> createState() => _DaftarTugasLayarState();
}

class _DaftarTugasLayarState extends State<DaftarTugasLayar> {
  late final DaftarTugasNotifier _state;

  @override
  void initState() {
    super.initState();
    _state = DaftarTugasNotifier(widget.repositori);
    _state.muat();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  Future<void> _tambah() async {
    final Tugas? hasil = await Navigator.of(context).push<Tugas>(
      MaterialPageRoute<Tugas>(
        builder: (_) => FormTugasLayar(perangkat: widget.perangkat),
      ),
    );
    if (hasil == null || !mounted) return;
    await _state.tambah(hasil);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (BuildContext context, Widget? _) {
        final List<RekamanTugas> data = _state.rekaman;
        final bool tampilDaftar =
            !_state.memuat && !_state.gagalMuat && data.isNotEmpty;

        return Scaffold(
          appBar: AppBar(title: const Text('Tugas Kuliah (Lokal)')),
          body: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Sumber: ${widget.sumber}'),
                ),
              ),
              if (_state.pesan != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(_state.pesan!),
                ),
              Expanded(
                child: tampilDaftar
                    ? ListView.builder(
                        itemCount: data.length,
                        itemBuilder: (BuildContext context, int i) {
                          final RekamanTugas r = data[i];
                          return BarisTugas(
                            rekaman: r,
                            sibuk: _state.sibuk,
                            onUbah: () => _state.ubahStatus(r.id),
                            onHapus: () => _state.hapus(r.id),
                            onBuka: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    DetailTugasLayar(state: _state, id: r.id),
                              ),
                            ),
                          );
                        },
                      )
                    : StatusDaftar(
                        memuat: _state.memuat,
                        gagal: _state.gagalMuat,
                        onCobaLagi: _state.muat,
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: (_state.sibuk || _state.memuat || _state.gagalMuat)
                ? null
                : _tambah,
            tooltip: 'Tambah tugas',
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
