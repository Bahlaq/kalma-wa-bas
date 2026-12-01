import 'dart:convert';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/quiz_questions.dart';
import '../quiz/quiz_engine.dart';
import '../quiz/quiz_models.dart';

enum QuizView { setup, play }

class QuizController extends ChangeNotifier {
  QuizView view = QuizView.setup;
  bool teams = false;
  String scope = 'all';
  String difficulty = 'all';
  int target = 7;
  String sideName0 = 'أحمد';
  String sideName1 = 'محمد';
  String team0 = 'الصقور';
  String team1 = 'النمور';
  String m00 = 'عمر';
  String m01 = 'ليث';
  String m10 = 'محمد';
  String m11 = 'خالد';
  String? errorMessage;
  QuizMatch? match;

  static const _recentKey = 'kalma-quiz-recent-v1';
  List<String> _recent = [];

  int get poolCount => quizPool(
        builtinQuizQuestions,
        scope: scope,
        difficulty: difficulty,
      ).length;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_recentKey);
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _recent = decoded.map((e) => e.toString()).toList();
      }
    } catch (_) {}
  }

  void setTeams(bool value) {
    teams = value;
    notifyListeners();
  }

  void setScope(String value) {
    scope = value;
    errorMessage = null;
    notifyListeners();
  }

  void setDifficulty(String value) {
    difficulty = value;
    errorMessage = null;
    notifyListeners();
  }

  void setTarget(int value) {
    target = value;
    notifyListeners();
  }

  void updateNames({
    String? sideName0,
    String? sideName1,
    String? team0,
    String? team1,
    String? m00,
    String? m01,
    String? m10,
    String? m11,
  }) {
    if (sideName0 != null) this.sideName0 = sideName0;
    if (sideName1 != null) this.sideName1 = sideName1;
    if (team0 != null) this.team0 = team0;
    if (team1 != null) this.team1 = team1;
    if (m00 != null) this.m00 = m00;
    if (m01 != null) this.m01 = m01;
    if (m10 != null) this.m10 = m10;
    if (m11 != null) this.m11 = m11;
  }

  void start() {
    final pool = quizPool(
      builtinQuizQuestions,
      scope: scope,
      difficulty: difficulty,
    );
    if (pool.length < 4) {
      errorMessage = 'quizEmpty';
      notifyListeners();
      return;
    }
    final deck = quizDeck(pool, avoidIds: _recent.toSet(), random: Random());
    final sides = teams
        ? [
            QuizSide(name: _clean(team0, 'الصقور'), members: [_clean(m00, 'عمر'), _clean(m01, 'ليث')]),
            QuizSide(name: _clean(team1, 'النمور'), members: [_clean(m10, 'محمد'), _clean(m11, 'خالد')]),
          ]
        : [
            QuizSide(name: _clean(sideName0, 'أحمد')),
            QuizSide(name: _clean(sideName1, 'محمد')),
          ];
    match = startQuiz(deck: deck, sides: sides, target: target);
    _remember(match!.question.id);
    errorMessage = null;
    view = QuizView.play;
    notifyListeners();
  }

  void pick(int choice) {
    if (match == null) return;
    match = answerQuiz(match!, choice);
    notifyListeners();
  }

  void steal() {
    if (match == null) return;
    match = giveSteal(match!);
    notifyListeners();
  }

  void next() {
    if (match == null) return;
    final before = match!.cursor;
    match = nextQuestion(match!);
    if (match!.phase == QuizPhase.question && match!.cursor != before) {
      _remember(match!.question.id);
    }
    notifyListeners();
  }

  void playAgain() {
    view = QuizView.setup;
    match = null;
    notifyListeners();
  }

  String _clean(String value, String fallback) {
    final t = value.trim();
    return t.isEmpty ? fallback : t;
  }

  Future<void> _remember(String id) async {
    if (_recent.contains(id)) {
      _recent.remove(id);
    }
    _recent.add(id);
    if (_recent.length > 140) {
      _recent = _recent.sublist(_recent.length - 140);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_recentKey, jsonEncode(_recent));
  }
}
