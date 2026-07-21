import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aplikasi_kuis/services/quiz_database_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('getQuestionsByCategory returns only questions for the selected category', () async {
    final service = QuizDatabaseService(databaseName: 'quiz_test.db');
    await service.initialize();

    final questions = await service.getQuestionsByCategory('Sains');

    expect(questions, isNotEmpty);
    expect(questions.every((question) => question.category == 'Sains'), isTrue);
  });
}
