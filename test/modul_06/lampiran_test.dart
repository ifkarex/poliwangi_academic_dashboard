import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poliwangi_academic_dashboard/modul_06/models/hasil_pilih.dart';
import 'package:poliwangi_academic_dashboard/modul_06/screens/form_tugas_layar.dart';
import 'package:poliwangi_academic_dashboard/modul_06/services/pemilih_lokasi.dart';
import 'package:poliwangi_academic_dashboard/modul_06/services/perangkat_tiruan.dart';
import 'package:poliwangi_academic_dashboard/modul_06/services/service_lokasi.dart';

/// Service lokasi palsu: semua keadaan ditentukan dari konstruktor.
class _LokasiPalsu implements ServiceLokasi {
  final bool aktif;
  final IzinLokasi izinAwal;
  final IzinLokasi izinSetelahMinta;
  int jumlahMinta = 0;

  _LokasiPalsu({
    this.aktif = true,
    this.izinAwal = IzinLokasi.diberikan,
    this.izinSetelahMinta = IzinLokasi.diberikan,
  });

  @override
  Future<bool> layananAktif() async => aktif;

  @override
  Future<IzinLokasi> cekIzin() async => izinAwal;

  @override
  Future<IzinLokasi> mintaIzin() async {
    jumlahMinta++;
    return izinSetelahMinta;
  }

  @override
  Future<TitikLokasi> posisiSekarang() async =>
      const TitikLokasi(-8.29, 114.31);

  @override
  Future<void> bukaPengaturan() async {}
}

Widget _bungkus(PerangkatTiruan perangkat) =>
    MaterialApp(home: FormTugasLayar(perangkat: perangkat));

void main() {
  group('pilihLokasi', () {
    test('izin diberikan -> Berhasil berisi teks Lokasi', () async {
      final HasilPilih hasil = await pilihLokasi(_LokasiPalsu());
      expect(hasil, isA<Berhasil>());
      expect((hasil as Berhasil).lampiran, startsWith('Lokasi '));
    });

    test('ditolak lalu diizinkan saat diminta -> Berhasil', () async {
      final _LokasiPalsu service = _LokasiPalsu(izinAwal: IzinLokasi.ditolak);
      final HasilPilih hasil = await pilihLokasi(service);
      expect(hasil, isA<Berhasil>());
      expect(service.jumlahMinta, 1);
    });

    test('ditolak permanen -> DitolakPermanen tanpa meminta izin', () async {
      final _LokasiPalsu service =
          _LokasiPalsu(izinAwal: IzinLokasi.ditolakPermanen);
      final HasilPilih hasil = await pilihLokasi(service);
      expect(hasil, isA<DitolakPermanen>());
      expect(service.jumlahMinta, 0);
    });

    test('layanan lokasi mati -> LayananMati', () async {
      final HasilPilih hasil = await pilihLokasi(_LokasiPalsu(aktif: false));
      expect(hasil, isA<LayananMati>());
    });
  });

  group('FormTugasLayar', () {
    testWidgets('ditolak permanen: pesan, tombol pengaturan, judul tetap',
        (WidgetTester tester) async {
      final PerangkatTiruan perangkat =
          PerangkatTiruan(lokasi: const DitolakPermanen());
      await tester.pumpWidget(_bungkus(perangkat));

      await tester.enterText(find.byType(TextFormField), 'Kerjakan laporan');
      await tester.tap(find.text('Pilih lokasi'));
      await tester.pumpAndSettle();

      expect(find.textContaining('ditolak permanen'), findsOneWidget);
      expect(find.text('Buka pengaturan'), findsOneWidget);
      expect(find.text('Kerjakan laporan'), findsOneWidget);

      await tester.tap(find.text('Buka pengaturan'));
      expect(perangkat.jumlahBukaPengaturan, 1);
    });

    testWidgets('berhasil: lampiran lokasi tampil', (WidgetTester tester) async {
      await tester.pumpWidget(
        _bungkus(PerangkatTiruan(lokasi: const Berhasil('Lokasi -8.29, 114.31'))),
      );

      await tester.tap(find.text('Pilih lokasi'));
      await tester.pumpAndSettle();

      expect(find.text('Lampiran: Lokasi -8.29, 114.31'), findsOneWidget);
      expect(find.text('Buka pengaturan'), findsNothing);
    });

    testWidgets('dibatalkan: pesan pembatalan, lampiran tidak berubah',
        (WidgetTester tester) async {
      await tester.pumpWidget(_bungkus(PerangkatTiruan()));

      await tester.tap(find.text('Pilih berkas'));
      await tester.pumpAndSettle();

      expect(find.textContaining('dibatalkan'), findsOneWidget);
      expect(find.textContaining('Lampiran:'), findsNothing);
    });

    testWidgets('judul kosong: Simpan menampilkan galat validasi',
        (WidgetTester tester) async {
      await tester.pumpWidget(_bungkus(PerangkatTiruan()));

      await tester.ensureVisible(find.text('Simpan'));
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      expect(find.text('Judul minimal 4 karakter.'), findsOneWidget);
    });
  });
}
