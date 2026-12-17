import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:remindly_app/widgets/app_loading_indicator.dart';

void main() {
  testWidgets('warna ikut primary tema aplikasi', (tester) async {
    const warnaUtama = Color(0xFFFF9500);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          colorScheme: const ColorScheme.light(primary: warnaUtama),
        ),
        home: const Scaffold(body: Center(child: AppLoadingIndicator())),
      ),
    );
    final indikator = tester.widget<M3ELoadingIndicator>(
      find.byType(M3ELoadingIndicator),
    );
    expect(indikator.color, warnaUtama);
  });
}
