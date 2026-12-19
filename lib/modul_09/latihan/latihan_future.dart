// ignore_for_file: avoid_print
// Jalankan: dart run lib/modul_09/latihan/latihan_future.dart [berhasil|kosong|gagal]
//
// Dua baris pertama sama untuk semua skenario. Baris ketiga bergantung pada
// hasil Future. Latihan: hapus `await` pada `final judul = await hasilNanti;`
// dan lihat keluhan analyzer pada `isEmpty` dan `join`.

Future<List<String>> ambilJudul(String skenario) async {
  await Future<void>.delayed(const Duration(milliseconds: 300));
  switch (skenario) {
    case 'kosong':
      return <String>[];
    case 'gagal':
      throw StateError('Sumber data gagal');
    default:
      return <String>['Baca materi Dart', 'Rancang layar daftar'];
  }
}

Future<void> main(List<String> args) async {
  final String skenario = args.isEmpty ? 'berhasil' : args.first;

  print('1. Mulai');
  final Future<List<String>> hasilNanti = ambilJudul(skenario);
  print('2. Menunggu data...');

  try {
    final List<String> judul = await hasilNanti;
    if (judul.isEmpty) {
      print('3. Daftar kosong');
    } else {
      print('3. ${judul.join(', ')}');
    }
  } on StateError catch (e) {
    print('3. Gagal: ${e.message}');
  }
}
