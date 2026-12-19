import 'package:flutter/material.dart';

/// Empat keadaan `FutureBuilder`: memuat, gagal, kosong, dan berisi.
class TampilanTugas extends StatelessWidget {
  final Future<Object?> hasil;
  final bool kosong;
  final VoidCallback onCobaLagi;
  final Widget isi;

  const TampilanTugas({
    super.key,
    required this.hasil,
    required this.kosong,
    required this.onCobaLagi,
    required this.isi,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Object?>(
      future: hasil,
      builder: (BuildContext context, AsyncSnapshot<Object?> snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text('Data tidak dapat dimuat.'),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: onCobaLagi,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          );
        }
        if (kosong) {
          return const Center(child: Text('Belum ada tugas.'));
        }
        return isi;
      },
    );
  }
}
