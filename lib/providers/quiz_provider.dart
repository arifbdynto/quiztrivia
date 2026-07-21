import 'dart:async';

import 'package:flutter/material.dart';

import '../models/trivia_model.dart';
import '../services/quiz_database_service.dart';

class QuizProvider extends ChangeNotifier {
  QuizProvider({QuizDatabaseService? service}) : _service = service ?? QuizDatabaseService();

  final QuizDatabaseService _service;
  TriviaModel? _trivia;
  bool _isLoading = false;
  String? _error;
  String _selectedCategory = 'Sains';
  int _currentQuestionIndex = 0;
  int _score = 0;
  int _timeRemaining = 15;
  bool _quizFinished = false;
  bool _isAnswerLocked = false;
  bool _disposed = false;
  Timer? _timer;
  AnimationController? _animationController;

  TriviaModel? get trivia => _trivia;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;
  int get currentQuestionIndex => _currentQuestionIndex;
  int get score => _score;
  int get timeRemaining => _timeRemaining;
  bool get quizFinished => _quizFinished;
  bool get isAnswerLocked => _isAnswerLocked;
  TriviaQuestion? get currentQuestion =>
      (_trivia == null || _currentQuestionIndex >= _trivia!.questions.length)
          ? null
          : _trivia!.questions[_currentQuestionIndex];
  bool get hasQuestions => (_trivia?.questions.length ?? 0) > 0;

  void setCategory(String category) {
    if (_selectedCategory == category) {
      return;
    }
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> startQuiz({String? category}) async {
    if (_isLoading) {
      return;
    }

    if (category != null) {
      _selectedCategory = category;
    }

    _isLoading = true;
    _error = null;
    _quizFinished = false;
    _isAnswerLocked = false;
    _currentQuestionIndex = 0;
    _score = 0;
    _timeRemaining = 15;
    notifyListeners();

    try {
      final resolvedCategory = category ?? _selectedCategory;
      _selectedCategory = resolvedCategory;
      _trivia = await _service.fetchQuestions(category: resolvedCategory);
      if (_trivia == null || _trivia!.questions.isEmpty) {
        throw Exception('Belum ada soal untuk kategori ini');
      }
      _startTimer();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void attachAnimation(AnimationController controller) {
    if (_animationController == controller) {
      return;
    }

    _animationController?.removeListener(_handleAnimationTick);
    _animationController = controller;
    controller.addListener(_handleAnimationTick);
  }

  void detachAnimation() {
    if (_animationController != null) {
      _animationController!.removeListener(_handleAnimationTick);
      _animationController = null;
    }
  }

  void _handleAnimationTick() {
    if (_disposed) {
      return;
    }
    notifyListeners();
  }

  void resetQuiz() {
    _timer?.cancel();
    _timer = null;
    _animationController?.stop();
    _animationController?.reset();
    _trivia = null;
    _error = null;
    _isLoading = false;
    _currentQuestionIndex = 0;
    _score = 0;
    _timeRemaining = 15;
    _quizFinished = false;
    _isAnswerLocked = false;
    notifyListeners();
  }

  void answerQuestion(String selectedAnswer) {
    if (_isAnswerLocked || currentQuestion == null || _disposed) {
      return;
    }

    _isAnswerLocked = true;
    _timer?.cancel();
    _animationController?.stop();

    if (selectedAnswer == currentQuestion!.correctAnswer) {
      _score++;
    }

    notifyListeners();
    Future.delayed(const Duration(milliseconds: 700), () {
      if (_disposed) {
        return;
      }
      _goToNextQuestion();
    });
  }

  void _goToNextQuestion() {
    if (_disposed) {
      return;
    }

    if (_currentQuestionIndex >= (_trivia?.questions.length ?? 0) - 1) {
      _quizFinished = true;
      _isAnswerLocked = false;
      _timer?.cancel();
      _animationController?.stop();
      notifyListeners();
      return;
    }

    _currentQuestionIndex++;
    _timeRemaining = 15;
    _isAnswerLocked = false;
    _startTimer();
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timeRemaining = 15;
    if (_animationController != null) {
      _animationController!.reset();
      _animationController!.duration = const Duration(seconds: 15);
      _animationController!.forward(from: 0.0);
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_disposed || _quizFinished || _isAnswerLocked) {
        return;
      }
      _timeRemaining--;
      if (_timeRemaining <= 0) {
        _timer?.cancel();
        _timer = null;
        _animationController?.stop();
        _isAnswerLocked = true;
        notifyListeners();
        Future.delayed(const Duration(milliseconds: 700), () {
          if (_disposed) {
            return;
          }
          _goToNextQuestion();
        });
        return;
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    _animationController?.removeListener(_handleAnimationTick);
    _animationController?.stop();
    _animationController = null;
    super.dispose();
  }
}
