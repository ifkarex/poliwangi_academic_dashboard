import 'package:flutter/material.dart';

/// Tiga keadaan non-daftar: memuat, gagal (dengan Coba lagi), dan kosong.
class StatusDaftar extends StatelessWidget {
  final bool memuat;
  final bool gagal;
  final VoidCallback onCobaLagi;

  const StatusDaftar({
    super.key,
    required this.memuat,
    required this.gagal,
    required this.onCobaLagi,
  });

  @override
  Widget build(BuildContext context) {
    if (memuat) return const Center(child: CircularProgressIndicator());
    if (gagal) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Text('Data tidak dapat dimuat.'),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: onCobaLagi, child: const Text('Coba lagi')),
          ],
        ),
      );
    }
    return const Center(child: Text('Belum ada tugas.'));
  }
}
