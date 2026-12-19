import 'package:flutter/material.dart';

import '../../modul_06/models/hasil_pilih.dart';
import '../../modul_06/models/tugas.dart';
import '../../modul_06/screens/detail_tugas_layar.dart';
import '../../modul_06/screens/form_tugas_layar.dart';
import '../../modul_12/models/rekaman_tugas.dart';
import '../../modul_12/widgets/baris_tugas.dart';
import '../repositories/repositori_api.dart';
import '../state/daftar_tugas_notifier.dart';
import '../widgets/kaki_daftar.dart';

/// Daftar tugas dari API. Tombol di atas bersifat opsional: `simulasi503`
/// (modul 13), serta `akhiriSesi` dan `keluar` (modul 14).
class DaftarTugasLayar extends StatefulWidget {
  final PerangkatLampiran perangkat;
  final RepositoriDaftarApi repositori;
  final String keterangan;
  final VoidCallback? simulasi503;
  final VoidCallback? akhiriSesi;
  final VoidCallback? keluar;

  const DaftarTugasLayar({
    super.key,
    required this.perangkat,
    required this.repositori,
    this.keterangan = 'Sumber: server latihan',
    this.simulasi503,
    this.akhiriSesi,
    this.keluar,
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

  Widget _tombolAtas() {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: <Widget>[
        if (widget.simulasi503 != null)
          OutlinedButton(
            onPressed: widget.simulasi503,
            child: const Text('Simulasikan 503'),
          ),
        if (widget.akhiriSesi != null)
          OutlinedButton(
            onPressed: widget.akhiriSesi,
            child: const Text('Akhiri sesi server'),
          ),
        if (widget.keluar != null)
          OutlinedButton(
            onPressed: widget.keluar,
            child: const Text('Keluar'),
          ),
      ],
    );
  }

  Widget _badan() {
    final List<RekamanTugas> data = _state.isi;
    if (_state.memuat) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_state.gagalMuat && data.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Text('Data tidak dapat dimuat.'),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: _state.muat, child: const Text('Coba lagi')),
          ],
        ),
      );
    }
    if (data.isEmpty) {
      return const Center(child: Text('Belum ada tugas.'));
    }
    return ListView.builder(
      itemCount: data.length + 1,
      itemBuilder: (BuildContext context, int i) {
        if (i == data.length) {
          return KakiDaftar(
            adaLagi: _state.adaLagi,
            memuatLagi: _state.memuatLagi,
            pesanHalaman: _state.pesanHalaman,
            onMuatLagi: _state.muatLagi,
          );
        }
        final RekamanTugas r = data[i];
        return BarisTugas(
          rekaman: r,
          sibuk: _state.sibuk,
          onUbah: () => _state.ubahStatus(r.id),
          onHapus: () => _state.hapus(r.id),
          onBuka: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => DetailTugasLayar(tugas: r.tugas),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (BuildContext context, Widget? _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Tugas Kuliah (API)')),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(widget.keterangan),
                    if (_state.dariCache != null)
                      Text('Data lama dari cache, disimpan ${_state.dariCache}'),
                    const SizedBox(height: 4),
                    _tombolAtas(),
                    if (_state.pesan != null) Text(_state.pesan!),
                  ],
                ),
              ),
              Expanded(child: _badan()),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: (_state.sibuk || _state.memuat) ? null : _tambah,
            tooltip: 'Tambah tugas',
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
