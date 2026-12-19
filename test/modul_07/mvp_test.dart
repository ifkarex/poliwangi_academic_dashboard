import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poliwangi_academic_dashboard/modul_06/models/hasil_pilih.dart';
import 'package:poliwangi_academic_dashboard/modul_06/services/perangkat_tiruan.dart';
import 'package:poliwangi_academic_dashboard/modul_07/modul_07_app.dart';

Future<void> _bukaForm(WidgetTester tester) async {
  await tester.tap(find.byType(FloatingActionButton));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('kasus 1: tambah tugas -> tiga kartu, judul tanpa spasi tepi',
      (WidgetTester tester) async {
    await tester.pumpWidget(Modul07App(perangkat: PerangkatTiruan()));
    expect(find.byType(Card), findsNWidgets(2));

    await _bukaForm(tester);
    await tester.enterText(find.byType(TextFormField), '  Kerjakan laporan  ');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.byType(Card), findsNWidgets(3));
    expect(find.text('Kerjakan laporan'), findsOneWidget);
  });

  testWidgets('kasus 2: judul kosong lalu Batal -> daftar tetap dua',
      (WidgetTester tester) async {
    await tester.pumpWidget(Modul07App(perangkat: PerangkatTiruan()));

    await _bukaForm(tester);
    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Judul minimal 4 karakter.'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsNWidgets(2));
  });

  testWidgets('kasus 5: lampiran lokasi tampil di detail',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      Modul07App(
        perangkat: PerangkatTiruan(lokasi: const Berhasil('Lokasi -8.29, 114.31')),
      ),
    );

    await _bukaForm(tester);
    await tester.enterText(find.byType(TextFormField), 'Kerjakan laporan');
    await tester.tap(find.text('Pilih lokasi'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kerjakan laporan'));
    await tester.pumpAndSettle();
    expect(find.text('Lampiran: Lokasi -8.29, 114.31'), findsOneWidget);
  });
}
