import 'package:flutter/material.dart';

/// Kaki daftar: tombol Muat lagi dan pesan galat halaman berikutnya.
class KakiDaftar extends StatelessWidget {
  final bool adaLagi;
  final bool memuatLagi;
  final String? pesanHalaman;
  final VoidCallback onMuatLagi;

  const KakiDaftar({
    super.key,
    required this.adaLagi,
    required this.memuatLagi,
    required this.pesanHalaman,
    required this.onMuatLagi,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: <Widget>[
          if (pesanHalaman != null) Text(pesanHalaman!),
          if (adaLagi)
            OutlinedButton(
              onPressed: memuatLagi ? null : onMuatLagi,
              child: Text(memuatLagi ? 'Memuat...' : 'Muat lagi'),
            ),
        ],
      ),
    );
  }
}
