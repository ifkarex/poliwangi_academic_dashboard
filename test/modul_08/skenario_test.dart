import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poliwangi_academic_dashboard/modul_06/models/tugas.dart';
import 'package:poliwangi_academic_dashboard/modul_07/widgets/kisi_kartu.dart';
import 'package:poliwangi_academic_dashboard/modul_08/modul_08_app.dart';

int _kolom(WidgetTester tester) {
  final GridView grid = tester.widget<GridView>(find.byType(GridView));
  final SliverGridDelegateWithFixedCrossAxisCount delegate =
      grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
  return delegate.crossAxisCount;
}

Future<void> _pasangKisi(WidgetTester tester, double lebar) {
  return tester.pumpWidget(
    MaterialApp(
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: lebar,
          height: 600,
          child: const KisiKartu(
            children: <Widget>[Card(), Card(), Card()],
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('S2 validasi judul (tabel batas)', () {
    test('kosong, spasi saja, tiga karakter -> galat', () {
      expect(galatJudul(''), 'Judul minimal 4 karakter.');
      expect(galatJudul('    '), 'Judul minimal 4 karakter.');
      expect(galatJudul('abc'), 'Judul minimal 4 karakter.');
    });

    test('empat karakter -> sah', () {
      expect(galatJudul('abcd'), isNull);
    });

    test('spasi di tepi dibuang sebelum dihitung', () {
      expect(galatJudul('  abc  '), isNotNull);
      expect(galatJudul('  abcd  '), isNull);
    });
  });

  group('S4 lebar layar', () {
    testWidgets('599 dp -> satu kolom', (WidgetTester tester) async {
      await _pasangKisi(tester, 599);
      expect(_kolom(tester), 1);
    });

    testWidgets('600 dp -> dua kolom', (WidgetTester tester) async {
      await _pasangKisi(tester, 600);
      expect(_kolom(tester), 2);
    });
  });

  testWidgets('panduan UTS memuat lima skenario S1 sampai S5',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const Modul08App());
    for (final String kode in <String>['S1', 'S2', 'S3', 'S4', 'S5']) {
      expect(find.textContaining('$kode ·'), findsOneWidget);
    }
  });
}
