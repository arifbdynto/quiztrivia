import 'package:aplikasi_kuis/models/trivia_model.dart';
import 'package:aplikasi_kuis/services/quiz_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses AI-generated trivia payload with custom keys', () {
    final payload = [
      {
        'id': 'q1',
        'kategori': 'Sains',
        'pertanyaan': 'Planet mana yang disebut Bintang Pagi?',
        'pilihan': ['Venus', 'Mars', 'Jupiter', 'Saturnus'],
        'jawaban_benar': 'Venus',
        'penjelasan': 'Venus terlihat paling terang sebelum matahari terbit.',
        'kesulitan': 'Mudah',
      },
    ];

    final model = TriviaModel.fromJson(payload);

    expect(model.questions, hasLength(1));
    final question = model.questions.single;
    expect(question.category, 'Sains');
    expect(question.question, 'Planet mana yang disebut Bintang Pagi?');
    expect(question.correctAnswer, 'Venus');
    expect(question.options, contains('Venus'));
    expect(question.difficulty, 'Mudah');
    expect(question.incorrectAnswers, isNotEmpty);
  });

  test('fetchQuestions returns questions for the selected category', () async {
    final service = QuizService();
    final model = await service.fetchQuestions(category: 'Sejarah Indonesia');

    expect(model.questions, isNotEmpty);
    expect(model.questions.first.category, 'Sejarah Indonesia');
  });
}
