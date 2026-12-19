import 'package:flutter_test/flutter_test.dart';
import 'package:poliwangi_academic_dashboard/modul_06/models/tugas.dart';
import 'package:poliwangi_academic_dashboard/modul_09/services/simulasi_tugas.dart';
import 'package:poliwangi_academic_dashboard/modul_10/state/daftar_tugas_notifier.dart';

/// Pemuat palsu tanpa jeda: tidak menunggu 600 ms seperti simulasi.
Future<List<Tugas>> _pemuatPalsu(Skenario s) async {
  switch (s) {
    case Skenario.berhasil:
      return <Tugas>[const Tugas('Baca materi Dart'), const Tugas('Rancang layar')];
    case Skenario.kosong:
      return <Tugas>[];
    case Skenario.gagal:
      throw StateError('gagal');
  }
}

DaftarTugasNotifier _buat() => DaftarTugasNotifier(pemuat: _pemuatPalsu);

void main() {
  test('muat: notifikasi saat mulai dan saat selesai', () async {
    final DaftarTugasNotifier state = _buat();
    int panggilan = 0;
    state.addListener(() => panggilan++);

    await state.muat(Skenario.berhasil);

    expect(panggilan, 2);
    expect(state.memuat, isFalse);
    expect(state.daftar.length, 2);
  });

  test('muat gagal: gagal true dan daftar lama tetap ada', () async {
    final DaftarTugasNotifier state = _buat();
    await state.muat(Skenario.berhasil);

    await state.muat(Skenario.gagal);

    expect(state.gagal, isTrue);
    expect(state.daftar.length, 2);
  });

  test('ubah: satu notifikasi, hanya item itu yang berganti', () async {
    final DaftarTugasNotifier state = _buat();
    await state.muat(Skenario.berhasil);
    final List<Tugas> awal = state.daftar;
    int panggilan = 0;
    state.addListener(() => panggilan++);

    state.ubah(0);

    expect(panggilan, 1);
    expect(state.daftar[0].selesai, isTrue);
    expect(state.daftar[1], same(awal[1]));
  });

  test('tambah: satu notifikasi, item baru di akhir', () async {
    final DaftarTugasNotifier state = _buat();
    await state.muat(Skenario.berhasil);
    int panggilan = 0;
    state.addListener(() => panggilan++);

    state.tambah(const Tugas('Kerjakan laporan'));

    expect(panggilan, 1);
    expect(state.daftar.length, 3);
    expect(state.daftar.last.judul, 'Kerjakan laporan');
  });
}
