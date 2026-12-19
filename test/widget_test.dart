import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poliwangi_academic_dashboard/main.dart';

void main() {
  testWidgets('menu utama menampilkan modul pertama', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: PoliwangiProfileApp()));

    expect(find.text('Dashboard Akademik'), findsOneWidget);
    expect(find.byType(Card), findsWidgets);
  });
}
