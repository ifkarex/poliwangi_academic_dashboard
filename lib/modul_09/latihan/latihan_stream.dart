// ignore_for_file: avoid_print
// Jalankan: dart run lib/modul_09/latihan/latihan_stream.dart [gagal]
//
// Tanpa argumen : nilai 3, 2, 1, 0 lalu "3. Aliran selesai".
// Dengan gagal  : nilai 3 dan 2, lalu "3. Gagal: Aliran terputus".

Stream<int> hitungMundur({required bool gagal}) async* {
  for (int i = 3; i >= 0; i--) {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (gagal && i == 1) throw StateError('Aliran terputus');
    yield i;
  }
}

Future<void> main(List<String> args) async {
  final bool gagal = args.isNotEmpty && args.first == 'gagal';

  print('1. Mulai');
  print('2. Mendengarkan aliran...');
  try {
    await for (final int nilai in hitungMundur(gagal: gagal)) {
      print('   nilai $nilai');
    }
    print('3. Aliran selesai');
  } on StateError catch (e) {
    print('3. Gagal: ${e.message}');
  }
}
