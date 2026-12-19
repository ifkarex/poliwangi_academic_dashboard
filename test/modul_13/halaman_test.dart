import 'package:flutter_test/flutter_test.dart';
import 'package:poliwangi_academic_dashboard/modul_06/models/tugas.dart';
import 'package:poliwangi_academic_dashboard/modul_13/repositories/repositori_api.dart';
import 'package:poliwangi_academic_dashboard/modul_13/services/server_latihan.dart';
import 'package:poliwangi_academic_dashboard/modul_13/services/service_tugas_api.dart';
import 'package:poliwangi_academic_dashboard/modul_13/state/daftar_tugas_notifier.dart';

DaftarTugasNotifier _buat(ServerLatihan server) => DaftarTugasNotifier(
      RepositoriApi(ServiceTugasApi(server.klien)),
    );

void main() {
  test('muat lalu muatLagi: 5 -> 10 -> 12, lalu tidak ada lagi', () async {
    final DaftarTugasNotifier state = _buat(ServerLatihan());

    await state.muat();
    expect(state.isi.length, 5);
    expect(state.adaLagi, isTrue);

    await state.muatLagi();
    expect(state.isi.length, 10);
    expect(state.adaLagi, isTrue);

    await state.muatLagi();
    expect(state.isi.length, 12);
    expect(state.adaLagi, isFalse);
  });

  test('muatLagi gagal 503: daftar lama tetap, pesan halaman muncul',
      () async {
    final ServerLatihan server = ServerLatihan();
    final DaftarTugasNotifier state = _buat(server);
    await state.muat();

    server.gangguBerikut();
    await state.muatLagi();

    expect(state.isi.length, 5);
    expect(state.pesanHalaman, contains('503'));
    expect(state.memuatLagi, isFalse);

    // Coba lagi berhasil dan pesan hilang.
    await state.muatLagi();
    expect(state.isi.length, 10);
    expect(state.pesanHalaman, isNull);
  });

  test('muat awal gagal 503: gagalMuat true dan pesan galat', () async {
    final ServerLatihan server = ServerLatihan();
    final DaftarTugasNotifier state = _buat(server);

    server.gangguBerikut();
    await state.muat();

    expect(state.gagalMuat, isTrue);
    expect(state.pesan, contains('503'));
    expect(state.isi, isEmpty);
  });

  test('hapus dengan dua halaman terbuka: baca ulang satu permintaan',
      () async {
    final ServerLatihan server = ServerLatihan();
    final DaftarTugasNotifier state = _buat(server);
    await state.muat();
    await state.muatLagi();

    final int sebelum = server.jumlahPermintaan;
    await state.hapus(1);

    // 1 permintaan DELETE + 1 permintaan GET ulang (bukan 2 GET per halaman).
    expect(server.jumlahPermintaan - sebelum, 2);
    expect(state.isi.length, 10);
    expect(state.isi.any((r) => r.id == 1), isFalse);
  });

  test('ubahStatus: status berganti setelah baca ulang', () async {
    final DaftarTugasNotifier state = _buat(ServerLatihan());
    await state.muat();

    await state.ubahStatus(2);

    expect(state.isi.firstWhere((r) => r.id == 2).tugas.selesai, isTrue);
    expect(state.isi.firstWhere((r) => r.id == 1).tugas.selesai, isFalse);
  });

  test('tambah gagal 503: daftar tidak dikosongkan, sibuk kembali false',
      () async {
    final ServerLatihan server = ServerLatihan();
    final DaftarTugasNotifier state = _buat(server);
    await state.muat();

    server.gangguBerikut();
    await state.tambah(const Tugas('Kerjakan laporan'));

    expect(state.isi.length, 5);
    expect(state.pesan, contains('503'));
    expect(state.sibuk, isFalse);
  });
}
