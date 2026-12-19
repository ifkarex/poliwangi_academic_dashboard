import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:poliwangi_academic_dashboard/modul_06/models/tugas.dart';
import 'package:poliwangi_academic_dashboard/modul_12/models/rekaman_tugas.dart';
import 'package:poliwangi_academic_dashboard/modul_12/repositories/repositori_lokal.dart';
import 'package:poliwangi_academic_dashboard/modul_12/repositories/repositori_memori.dart';
import 'package:poliwangi_academic_dashboard/modul_12/state/daftar_tugas_notifier.dart';

import 'palsu.dart';

/// Repositori yang menahan `tambah` sampai `lepas()` dipanggil.
class _RepositoriLambat extends RepositoriMemori {
  final Completer<void> _gerbang = Completer<void>();
  int jumlahTambah = 0;

  void lepas() => _gerbang.complete();

  @override
  Future<void> tambah(Tugas tugas) async {
    jumlahTambah++;
    await _gerbang.future;
    await super.tambah(tugas);
  }
}

void main() {
  test('muat: daftar terisi dan tidak sibuk', () async {
    final DaftarTugasNotifier state = DaftarTugasNotifier(RepositoriMemori());
    await state.muat();

    expect(state.rekaman.length, 2);
    expect(state.memuat, isFalse);
    expect(state.gagalMuat, isFalse);
  });

  test('muat data rusak: gagalMuat true', () async {
    final ServiceLokalPalsu service = ServiceLokalPalsu(
      isi: <String, String>{RepositoriLokal.kunci: 'rusak'},
    );
    final DaftarTugasNotifier state =
        DaftarTugasNotifier(RepositoriLokal(service));
    await state.muat();

    expect(state.gagalMuat, isTrue);
  });

  test('ubahStatus dan hapus lewat ID', () async {
    final DaftarTugasNotifier state = DaftarTugasNotifier(RepositoriMemori());
    await state.muat();

    await state.ubahStatus(1);
    expect(state.cari(1)!.tugas.selesai, isTrue);

    await state.hapus(1);
    expect(state.cari(1), isNull);
    expect(state.rekaman.map((RekamanTugas r) => r.id), <int>[2]);
  });

  test('penulisan gagal: pesan tampil dan sibuk kembali false', () async {
    final ServiceLokalPalsu service = ServiceLokalPalsu(gagalTulis: true);
    final DaftarTugasNotifier state =
        DaftarTugasNotifier(RepositoriLokal(service));
    await state.muat();

    await state.tambah(const Tugas('Kerjakan laporan'));

    expect(state.pesan, isNotNull);
    expect(state.sibuk, isFalse);
    expect(state.rekaman.length, 2);
  });

  test('operasi kedua diabaikan saat operasi pertama masih berjalan',
      () async {
    final _RepositoriLambat repo = _RepositoriLambat();
    final DaftarTugasNotifier state = DaftarTugasNotifier(repo);
    await state.muat();

    final Future<void> pertama = state.tambah(const Tugas('Pertama'));
    expect(state.sibuk, isTrue);
    final Future<void> kedua = state.tambah(const Tugas('Kedua'));

    repo.lepas();
    await Future.wait<void>(<Future<void>>[pertama, kedua]);

    expect(repo.jumlahTambah, 1);
    expect(state.rekaman.length, 3);
  });
}
