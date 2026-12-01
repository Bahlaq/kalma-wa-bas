import 'dart:convert';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/quiz_questions.dart';
import '../party/roster.dart';
import '../quiz/quiz_engine.dart';
import '../quiz/quiz_models.dart';

enum QuizView { setup, play }

class QuizController extends ChangeNotifier {
  QuizView view = QuizView.setup;
  final RosterDraft roster = RosterDraft();
  String scope = 'all';
  String difficulty = 'all';
  int target = 7;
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
    _recent = await _loadRecent(_recentKey);
  }

  void setTeams(bool value) {
    roster.teams = value;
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

  void setSideName(int side, String value) {
    if (side == 0) {
      roster.side0 = value;
    } else {
      roster.side1 = value;
    }
  }

  void setTeamName(int side, String value) {
    if (side == 0) {
      roster.team0 = value;
    } else {
      roster.team1 = value;
    }
  }

  void setMember(int side, int index, String value) {
    final members = roster.membersOf(side);
    if (index < 0 || index >= members.length) return;
    members[index] = value;
  }

  void addMember(int side) {
    roster.addMember(side);
    notifyListeners();
  }

  void removeMember(int side, int index) {
    roster.removeMember(side, index);
    notifyListeners();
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
    match = startQuiz(deck: deck, sides: roster.toSides(), target: target);
    _remember(_recentKey, match!.question.id);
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
      _remember(_recentKey, match!.question.id);
    }
    notifyListeners();
  }

  void playAgain() {
    view = QuizView.setup;
    match = null;
    notifyListeners();
  }

  Future<void> _remember(String key, String id) async {
    if (_recent.contains(id)) _recent.remove(id);
    _recent.add(id);
    if (_recent.length > 140) {
      _recent = _recent.sublist(_recent.length - 140);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(_recent));
  }
}

Future<List<String>> _loadRecent(String key) async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(key);
  if (raw == null) return [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) return decoded.map((e) => e.toString()).toList();
  } catch (_) {}
  return [];
}
