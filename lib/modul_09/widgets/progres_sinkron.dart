import 'package:flutter/material.dart';

import '../services/sinkron_simulasi.dart';

/// Tombol Sinkronkan + batang progres dari `Stream`.
/// Tombol nonaktif selama aliran berjalan; galat lama dibersihkan saat
/// aliran baru dimulai (aliran baru = snapshot baru).
class ProgresSinkron extends StatefulWidget {
  final bool gagal;
  final Duration jeda;

  const ProgresSinkron({
    super.key,
    this.gagal = false,
    this.jeda = const Duration(milliseconds: 400),
  });

  @override
  State<ProgresSinkron> createState() => _ProgresSinkronState();
}

class _ProgresSinkronState extends State<ProgresSinkron> {
  Stream<double>? _aliran;

  void _mulai() {
    setState(() {
      _aliran = sinkronSimulasi(gagal: widget.gagal, jeda: widget.jeda);
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<double>(
      stream: _aliran,
      builder: (BuildContext context, AsyncSnapshot<double> snap) {
        final bool mulai = _aliran != null;
        final bool selesaiAliran = snap.connectionState == ConnectionState.done;
        final bool berjalan = mulai && !selesaiAliran;
        // Snapshot lama (data/galat) terbawa ke aliran baru sampai nilai
        // pertama tiba, jadi pesan akhir hanya dibaca saat aliran sudah selesai.
        final bool terputus = selesaiAliran && snap.hasError;
        final bool berhasilSelesai =
            selesaiAliran && !snap.hasError && snap.hasData;
        final bool menunggu = snap.connectionState == ConnectionState.waiting;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            FilledButton.icon(
              onPressed: berjalan ? null : _mulai,
              icon: const Icon(Icons.sync),
              label: const Text('Sinkronkan'),
            ),
            if (mulai) ...<Widget>[
              const SizedBox(height: 8),
              LinearProgressIndicator(value: menunggu ? 0.0 : (snap.data ?? 0.0)),
            ],
            if (terputus) const Text('Sinkronisasi terputus.'),
            if (berhasilSelesai) const Text('Sinkronisasi selesai.'),
          ],
        );
      },
    );
  }
}
