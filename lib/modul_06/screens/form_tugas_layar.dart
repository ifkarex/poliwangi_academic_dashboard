import 'package:flutter/material.dart';

import '../models/hasil_pilih.dart';
import '../models/tugas.dart';

/// Form tambah tugas dengan lampiran foto, berkas, atau lokasi.
/// Judul yang sudah diisi tidak pernah hilang, apa pun hasil pemilihan.
class FormTugasLayar extends StatefulWidget {
  final PerangkatLampiran perangkat;
  const FormTugasLayar({super.key, required this.perangkat});

  @override
  State<FormTugasLayar> createState() => _FormTugasLayarState();
}

class _FormTugasLayarState extends State<FormTugasLayar> {
  final GlobalKey<FormState> _kunciForm = GlobalKey<FormState>();
  final TextEditingController _judul = TextEditingController();
  String? _lampiran;
  HasilPilih? _hasil;
  bool _sibuk = false;

  @override
  void dispose() {
    _judul.dispose();
    super.dispose();
  }

  Future<void> _pilih(Future<HasilPilih> Function() aksi) async {
    setState(() => _sibuk = true);
    final HasilPilih hasil = await aksi();
    if (!mounted) return;
    setState(() {
      _sibuk = false;
      _hasil = hasil;
      // Hanya `Berhasil` yang mengubah lampiran.
      if (hasil is Berhasil) _lampiran = hasil.lampiran;
    });
  }

  // `switch` tanpa `default`: keadaan baru yang terlewat jadi galat kompilasi.
  String _pesanUntuk(HasilPilih hasil) {
    return switch (hasil) {
      Berhasil(:final lampiran) => 'Lampiran dipilih: $lampiran',
      Dibatalkan() => 'Pemilihan dibatalkan. Anda dapat mencoba lagi.',
      DitolakSementara() => 'Izin ditolak. Ketuk lagi untuk mencoba kembali.',
      DitolakPermanen() =>
        'Izin ditolak permanen. Buka pengaturan untuk mengizinkan.',
      LayananMati() => 'Layanan lokasi mati. Nyalakan layanan lokasi.',
      Gagal(:final pesan) => 'Gagal memilih: $pesan',
    };
  }

  void _simpan() {
    if (!(_kunciForm.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(Tugas(_judul.text.trim(), lampiran: _lampiran));
  }

  @override
  Widget build(BuildContext context) {
    final HasilPilih? hasil = _hasil;
    final bool perluPengaturan =
        hasil is DitolakPermanen || hasil is LayananMati;

    return Scaffold(
      appBar: AppBar(title: const Text('Tambah tugas')),
      body: Form(
        key: _kunciForm,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            TextFormField(
              controller: _judul,
              decoration: const InputDecoration(
                labelText: 'Judul tugas',
                border: OutlineInputBorder(),
              ),
              validator: galatJudul,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: _sibuk ? null : () => _pilih(widget.perangkat.pilihFoto),
                  icon: const Icon(Icons.photo_outlined),
                  label: const Text('Pilih foto'),
                ),
                OutlinedButton.icon(
                  onPressed:
                      _sibuk ? null : () => _pilih(widget.perangkat.pilihBerkas),
                  icon: const Icon(Icons.attach_file),
                  label: const Text('Pilih berkas'),
                ),
                OutlinedButton.icon(
                  onPressed:
                      _sibuk ? null : () => _pilih(widget.perangkat.pilihLokasi),
                  icon: const Icon(Icons.place_outlined),
                  label: const Text('Pilih lokasi'),
                ),
              ],
            ),
            if (_lampiran != null) ...<Widget>[
              const SizedBox(height: 12),
              Text('Lampiran: $_lampiran'),
            ],
            if (hasil != null) ...<Widget>[
              const SizedBox(height: 12),
              Text(_pesanUntuk(hasil)),
            ],
            if (perluPengaturan) ...<Widget>[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: widget.perangkat.bukaPengaturan,
                  child: const Text('Buka pengaturan'),
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(onPressed: _simpan, child: const Text('Simpan')),
          ],
        ),
      ),
    );
  }
}
