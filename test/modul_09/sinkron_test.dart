import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poliwangi_academic_dashboard/modul_09/services/sinkron_simulasi.dart';
import 'package:poliwangi_academic_dashboard/modul_09/widgets/progres_sinkron.dart';

// FilledButton.icon membuat subclass privat, jadi find.byType tidak cocok.
final Finder _tombol = find.byWidgetPredicate((Widget w) => w is FilledButton);

Widget _bungkus({bool gagal = false}) => MaterialApp(
      home: Scaffold(
        body: ProgresSinkron(
          gagal: gagal,
          jeda: const Duration(milliseconds: 10),
        ),
      ),
    );

void main() {
  group('sinkronSimulasi', () {
    test('mengeluarkan enam nilai 0.0 sampai 1.0 lalu selesai', () async {
      final List<double> nilai =
          await sinkronSimulasi(jeda: Duration.zero).toList();
      expect(nilai, <double>[for (int i = 0; i <= 5; i++) i / 5]);
      expect(nilai.first, 0.0);
      expect(nilai.last, 1.0);
    });

    test('gagal: tiga nilai lalu galat', () async {
      await expectLater(
        sinkronSimulasi(gagal: true, jeda: Duration.zero),
        emitsInOrder(<Object>[
          0.0,
          0.2,
          0.4,
          emitsError(isA<StateError>()),
          emitsDone,
        ]),
      );
    });
  });

  group('ProgresSinkron', () {
    testWidgets('tombol nonaktif selama berjalan', (WidgetTester tester) async {
      await tester.pumpWidget(_bungkus());
      await tester.tap(find.text('Sinkronkan'));
      await tester.pump();

      final FilledButton tombol = tester.widget<FilledButton>(_tombol);
      expect(tombol.onPressed, isNull);

      // Habiskan sisa aliran agar tidak ada timer yang menggantung.
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('selesai: pesan selesai, tombol aktif lagi',
        (WidgetTester tester) async {
      await tester.pumpWidget(_bungkus());
      await tester.tap(find.text('Sinkronkan'));
      await tester.pump(); // frame ini yang mulai mendengarkan aliran
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Sinkronisasi selesai.'), findsOneWidget);
      final FilledButton tombol = tester.widget<FilledButton>(_tombol);
      expect(tombol.onPressed, isNotNull);
    });

    testWidgets('terputus: pesan galat hilang saat dijalankan lagi',
        (WidgetTester tester) async {
      await tester.pumpWidget(_bungkus(gagal: true));
      await tester.tap(find.text('Sinkronkan'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Sinkronisasi terputus.'), findsOneWidget);

      await tester.tap(find.text('Sinkronkan'));
      await tester.pump();
      expect(find.text('Sinkronisasi terputus.'), findsNothing);
      expect(tester.widget<FilledButton>(_tombol).onPressed, isNull);

      await tester.pump(const Duration(seconds: 1));
    });
  });
}