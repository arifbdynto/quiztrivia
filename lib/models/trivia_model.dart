import 'package:html_character_entities/html_character_entities.dart';

class TriviaModel {
  TriviaModel({required this.questions});

  final List<TriviaQuestion> questions;

  factory TriviaModel.fromJson(dynamic json) {
    final items = <dynamic>[];

    if (json is List) {
      items.addAll(json);
    } else if (json is Map) {
      final map = Map<String, dynamic>.from(json);
      final fromResults = map['results'];
      final fromQuestions = map['questions'];
      final fromData = map['data'];

      if (fromResults is List) {
        items.addAll(fromResults);
      } else if (fromQuestions is List) {
        items.addAll(fromQuestions);
      } else if (fromData is List) {
        items.addAll(fromData);
      }
    }

    final results = items
        .map((item) {
          if (item is Map) {
            return TriviaQuestion.fromJson(Map<String, dynamic>.from(item));
          }
          return TriviaQuestion.fromJson(const <String, dynamic>{});
        })
        .toList();

    return TriviaModel(questions: results);
  }
}

class TriviaQuestion {
  TriviaQuestion({
    required this.category,
    required this.type,
    required this.difficulty,
    required this.question,
    required this.correctAnswer,
    required this.incorrectAnswers,
    required this.options,
    this.id = '',
    this.explanation = '',
  });

  final String id;
  final String category;
  final String type;
  final String difficulty;
  final String question;
  final String correctAnswer;
  final List<String> incorrectAnswers;
  final List<String> options;
  final String explanation;

  factory TriviaQuestion.fromJson(Map<String, dynamic> json) {
    final question = _decodeText(_readString(json, ['question', 'pertanyaan']));
    final correctAnswer = _decodeText(_readString(json, ['correct_answer', 'jawaban_benar', 'correctAnswer', 'answer']));
    final difficulty = _decodeText(_readString(json, ['difficulty', 'kesulitan']));
    final category = _decodeText(_readString(json, ['category', 'kategori']));
    final type = _decodeText(_readString(json, ['type', 'tipe']));
    final explanation = _decodeText(_readString(json, ['explanation', 'penjelasan']));

    final customOptions = _readStringList(json, ['pilihan', 'options', 'choices']);
    if (customOptions.isNotEmpty) {
      final normalizedOptions = customOptions.map(_decodeText).toList();
      final options = <String>[...normalizedOptions]..shuffle();
      final incorrectAnswers = options.where((option) => option != correctAnswer).toList();

      return TriviaQuestion(
        id: _readString(json, ['id']),
        category: category.isNotEmpty ? category : 'Umum',
        type: type.isNotEmpty ? type : 'multiple',
        difficulty: difficulty.isNotEmpty ? difficulty : 'Mudah',
        question: question,
        correctAnswer: correctAnswer,
        incorrectAnswers: incorrectAnswers,
        options: options,
        explanation: explanation,
      );
    }

    final incorrectAnswers = _readStringList(json, ['incorrect_answers', 'incorrectAnswers'])
        .map(_decodeText)
        .toList();
    final options = <String>[correctAnswer, ...incorrectAnswers]..shuffle();

    return TriviaQuestion(
      id: _readString(json, ['id']),
      category: category.isNotEmpty ? category : 'Umum',
      type: type.isNotEmpty ? type : 'multiple',
      difficulty: difficulty.isNotEmpty ? difficulty : 'Mudah',
      question: question,
      correctAnswer: correctAnswer,
      incorrectAnswers: incorrectAnswers,
      options: options,
      explanation: explanation,
    );
  }

  static String _readString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value != null) {
        return value.toString();
      }
    }
    return '';
  }

  static List<String> _readStringList(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is List) {
        return value.map((entry) => entry.toString()).toList();
      }
    }
    return const <String>[];
  }

  static String _decodeText(String value) {
    return HtmlCharacterEntities.decode(value)
        .replaceAll('\n', ' ')
        .replaceAll('\r', ' ')
        .trim();
  }
}
