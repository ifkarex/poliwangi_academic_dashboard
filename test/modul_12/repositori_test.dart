import 'package:flutter_test/flutter_test.dart';
import 'package:poliwangi_academic_dashboard/modul_06/models/tugas.dart';
import 'package:poliwangi_academic_dashboard/modul_12/models/rekaman_tugas.dart';
import 'package:poliwangi_academic_dashboard/modul_12/repositories/repositori_lokal.dart';
import 'package:poliwangi_academic_dashboard/modul_12/repositories/repositori_memori.dart';
import 'package:poliwangi_academic_dashboard/modul_12/repositories/repositori_tugas.dart';

import 'palsu.dart';

void main() {
  // Uji kontrak: kedua repositori harus berperilaku sama untuk CRUD.
  final Map<String, RepositoriTugas Function()> pabrik =
      <String, RepositoriTugas Function()>{
    'RepositoriMemori': () => RepositoriMemori(),
    'RepositoriLokal': () => RepositoriLokal(ServiceLokalPalsu()),
  };

  pabrik.forEach((String nama, RepositoriTugas Function() buat) {
    group('kontrak $nama', () {
      test('baca pertama: dua tugas awal', () async {
        expect((await buat().baca()).length, 2);
      });

      test('tambah: ID terbesar + 1 dan item masuk di akhir', () async {
        final RepositoriTugas repo = buat();
        await repo.tambah(const Tugas('Kerjakan laporan'));

        final List<RekamanTugas> data = await repo.baca();
        expect(data.length, 3);
        expect(data.last.id, 3);
        expect(data.last.tugas.judul, 'Kerjakan laporan');
      });

      test('ubah: hanya rekaman ber-ID itu yang berganti', () async {
        final RepositoriTugas repo = buat();
        final RekamanTugas pertama = (await repo.baca()).first;

        await repo.ubah(pertama.denganTugas(pertama.tugas.ubahStatus()));

        final List<RekamanTugas> data = await repo.baca();
        expect(data.first.tugas.selesai, isTrue);
        expect(data[1].tugas.selesai, isFalse);
      });

      test('hapus: rekaman hilang, ID baru tidak memakai ulang ID lama',
          () async {
        final RepositoriTugas repo = buat();
        await repo.hapus(1);

        final List<RekamanTugas> data = await repo.baca();
        expect(data.map((RekamanTugas r) => r.id), <int>[2]);

        await repo.tambah(const Tugas('Tugas baru'));
        expect((await repo.baca()).last.id, 3);
      });
    });
  });

  group('RepositoriLokal: tiga keadaan baca', () {
    test('kunci belum ada -> data awal, tanpa menulis', () async {
      final ServiceLokalPalsu service = ServiceLokalPalsu();
      final List<RekamanTugas> data = await RepositoriLokal(service).baca();

      expect(data.length, 2);
      expect(service.jumlahTulis, 0);
    });

    test('daftar kosong tersimpan -> kosong, bukan data awal', () async {
      final ServiceLokalPalsu service = ServiceLokalPalsu(
        isi: <String, String>{RepositoriLokal.kunci: '[]'},
      );
      expect(await RepositoriLokal(service).baca(), isEmpty);
    });

    test('data rusak -> FormatException', () async {
      final ServiceLokalPalsu service = ServiceLokalPalsu(
        isi: <String, String>{RepositoriLokal.kunci: '{bukan json'},
      );
      await expectLater(
        RepositoriLokal(service).baca(),
        throwsFormatException,
      );
    });

    test('data tersimpan bertahan di instance repositori baru', () async {
      final ServiceLokalPalsu service = ServiceLokalPalsu();
      await RepositoriLokal(service).tambah(const Tugas('Kerjakan laporan'));

      final List<RekamanTugas> data = await RepositoriLokal(service).baca();
      expect(data.length, 3);
      expect(data.last.tugas.judul, 'Kerjakan laporan');
    });
  });
}
