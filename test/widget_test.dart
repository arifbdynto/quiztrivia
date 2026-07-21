import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aplikasi_kuis/main.dart';

void main() {
  testWidgets('app shows quiz title and start button', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Trivia Quiz'), findsOneWidget);
    expect(find.text('Mulai Kuis'), findsOneWidget);
  });

  testWidgets('home screen uses responsive layout builder', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(LayoutBuilder), findsWidgets);
  });

  testWidgets('home screen shows category options', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Sains'), findsOneWidget);
    expect(find.text('Sejarah Indonesia'), findsOneWidget);
  });
}
