import 'package:flutter_test/flutter_test.dart';
import 'package:poliwangi_academic_dashboard/modul_06/models/tugas.dart';
import 'package:poliwangi_academic_dashboard/modul_12/models/rekaman_tugas.dart';
import 'package:poliwangi_academic_dashboard/modul_13/models/tugas_dto.dart';
import 'package:poliwangi_academic_dashboard/modul_13/repositories/repositori_api.dart';
import 'package:poliwangi_academic_dashboard/modul_13/repositories/repositori_cache.dart';
import 'package:poliwangi_academic_dashboard/modul_13/services/galat_http.dart';
import 'package:poliwangi_academic_dashboard/modul_13/services/server_latihan.dart';
import 'package:poliwangi_academic_dashboard/modul_13/services/service_tugas_api.dart';

import '../modul_12/palsu.dart';

void main() {
  group('ServiceTugasApi', () {
    test('halaman 1 dan 2: isi, total, dan adaLagi', () async {
      final ServiceTugasApi api = ServiceTugasApi(ServerLatihan().klien);

      final HalamanDto satu = await api.halaman(1, 5);
      expect(satu.isi.length, 5);
      expect(satu.total, 12);
      expect(satu.adaLagi, isTrue);

      final HalamanDto tiga = await api.halaman(3, 5);
      expect(tiga.isi.length, 2);
      expect(tiga.adaLagi, isFalse);
    });

    test('batas di luar 1-50 -> GalatHttp 400', () async {
      final ServiceTugasApi api = ServiceTugasApi(ServerLatihan().klien);
      await expectLater(
        api.halaman(1, 51),
        throwsA(isA<GalatHttp>().having((GalatHttp e) => e.status, 'status', 400)),
      );
    });

    test('CRUD: POST beri ID baru, PUT ubah, DELETE tanpa isi', () async {
      final ServerLatihan server = ServerLatihan(jumlah: 2);
      final ServiceTugasApi api = ServiceTugasApi(server.klien);

      final TugasDto baru =
          await api.tambah(const TugasDto(judul: 'Kerjakan laporan'));
      expect(baru.id, 3);

      final TugasDto diubah = await api.ubah(
        TugasDto(id: baru.id, judul: baru.judul, selesai: true),
      );
      expect(diubah.selesai, isTrue);

      await api.hapus(baru.id!);
      final List<TugasDto> sisa = await api.semua();
      expect(sisa.any((TugasDto t) => t.id == baru.id), isFalse);
      expect(sisa.length, 2);
    });

    test('gangguBerikut: 503 satu kali, permintaan berikutnya normal', () async {
      final ServerLatihan server = ServerLatihan();
      final ServiceTugasApi api = ServiceTugasApi(server.klien);
      server.gangguBerikut();

      await expectLater(
        api.halaman(1, 5),
        throwsA(isA<GalatHttp>().having((GalatHttp e) => e.status, 'status', 503)),
      );
      expect((await api.halaman(1, 5)).isi.length, 5);
    });

    test('hapus ID yang tidak ada -> GalatHttp 404', () async {
      final ServiceTugasApi api = ServiceTugasApi(ServerLatihan().klien);
      await expectLater(
        api.hapus(999),
        throwsA(isA<GalatHttp>().having((GalatHttp e) => e.status, 'status', 404)),
      );
    });
  });

  group('RepositoriApi', () {
    test('tambah dan ubah memakai DTO, baca mengembalikan halaman', () async {
      final ServerLatihan server = ServerLatihan(jumlah: 2);
      final RepositoriApi repo = RepositoriApi(ServiceTugasApi(server.klien));

      await repo.tambah(const Tugas('Kerjakan laporan'));
      await repo.ubah(const RekamanTugas(3, Tugas('Kerjakan laporan', selesai: true)));

      final HalamanDto h = await repo.baca(1, 10);
      expect(h.isi.last.judul, 'Kerjakan laporan');
      expect(h.isi.last.selesai, isTrue);
    });
  });

  group('RepositoriCache (pengayaan)', () {
    test('server 503: halaman 1 diambil dari cache dengan waktu simpan',
        () async {
      final ServerLatihan server = ServerLatihan();
      final ServiceLokalPalsu lokal = ServiceLokalPalsu();
      DateTime sekarang = DateTime(2026, 12, 19, 10);
      final RepositoriCache repo = RepositoriCache(
        RepositoriApi(ServiceTugasApi(server.klien)),
        lokal,
        sekarang: () => sekarang,
      );

      await repo.baca(1, 5); // mengisi cache
      sekarang = sekarang.add(const Duration(minutes: 5));
      server.gangguBerikut();

      final HalamanDto h = await repo.baca(1, 5);
      expect(h.isi.length, 5);
      expect(h.dariCache, DateTime(2026, 12, 19, 10));
    });

    test('cache berumur 11 menit ditolak -> galat 503 diteruskan', () async {
      final ServerLatihan server = ServerLatihan();
      DateTime sekarang = DateTime(2026, 12, 19, 10);
      final RepositoriCache repo = RepositoriCache(
        RepositoriApi(ServiceTugasApi(server.klien)),
        ServiceLokalPalsu(),
        sekarang: () => sekarang,
      );

      await repo.baca(1, 5);
      sekarang = sekarang.add(const Duration(minutes: 11));
      server.gangguBerikut();

      await expectLater(repo.baca(1, 5), throwsA(isA<GalatHttp>()));
    });

    test('halaman 2 tidak pernah dilayani dari cache', () async {
      final ServerLatihan server = ServerLatihan();
      final RepositoriCache repo = RepositoriCache(
        RepositoriApi(ServiceTugasApi(server.klien)),
        ServiceLokalPalsu(),
      );

      await repo.baca(1, 5);
      server.gangguBerikut();
      await expectLater(repo.baca(2, 5), throwsA(isA<GalatHttp>()));
    });
  });
}
