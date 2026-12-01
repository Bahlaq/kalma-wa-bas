import 'dart:convert';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/leagues.dart';
import '../party/party_decks.dart';
import '../party/roster.dart';
import '../whoami/whoami_engine.dart';
import '../whoami/whoami_models.dart';

enum WhoamiView { setup, play }

class WhoamiController extends ChangeNotifier {
  WhoamiView view = WhoamiView.setup;
  final RosterDraft roster = RosterDraft();
  String scope = 'all';
  String difficulty = 'all';
  String league = 'all';
  int target = 5;
  int askLimit = 7;
  String? errorMessage;
  WhoamiMatch? match;
  List<String> _recent = [];

  static const _recentKey = 'kalma-whoami-recent-v1';

  int get poolCount =>
      whoamiCards(scope, difficulty, league: league).length;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_recentKey);
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) _recent = decoded.map((e) => e.toString()).toList();
    } catch (_) {}
  }

  void enter() {
    view = WhoamiView.setup;
    match = null;
    errorMessage = null;
    notifyListeners();
  }

  void setTeams(bool value) {
    roster.teams = value;
    notifyListeners();
  }

  void setScope(String value) {
    scope = value;
    if (!leagueFitsPack(league, scope)) league = 'all';
    errorMessage = null;
    notifyListeners();
  }

  void setDifficulty(String value) {
    difficulty = value;
    errorMessage = null;
    notifyListeners();
  }

  void setLeague(String value) {
    league = leagueFitsPack(value, scope) ? value : 'all';
    errorMessage = null;
    notifyListeners();
  }

  void setTarget(int value) {
    target = value;
    notifyListeners();
  }

  void setAskLimit(int value) {
    askLimit = value;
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
    final built = whoamiCards(scope, difficulty, league: league);
    if (built.length < 4) {
      errorMessage = 'quizEmpty';
      notifyListeners();
      return;
    }
    final deck = orderWhoami(built, avoidIds: _recent.toSet(), random: Random());
    match = startWhoami(
      deck: deck,
      sides: roster.toSides(),
      target: target,
      askLimit: askLimit,
    );
    _remember(match!.card.id);
    errorMessage = null;
    view = WhoamiView.play;
    notifyListeners();
  }

  void answerYes() {
    if (match == null) return;
    match = whoamiYesNo(match!, yes: true);
    notifyListeners();
  }

  void answerNo() {
    if (match == null) return;
    match = whoamiYesNo(match!, yes: false);
    notifyListeners();
  }

  void guess() {
    if (match == null) return;
    match = whoamiGuess(match!);
    notifyListeners();
  }

  void judge(bool correct) {
    if (match == null) return;
    match = whoamiJudge(match!, correct);
    notifyListeners();
  }

  void next() {
    if (match == null) return;
    final before = match!.cursor;
    match = nextWhoami(match!);
    if (match!.phase == WhoamiPhase.ask && match!.cursor != before) {
      _remember(match!.card.id);
    }
    notifyListeners();
  }

  void leave() {
    view = WhoamiView.setup;
    match = null;
    notifyListeners();
  }

  Future<void> _remember(String id) async {
    if (_recent.contains(id)) _recent.remove(id);
    _recent.add(id);
    if (_recent.length > 220) _recent = _recent.sublist(_recent.length - 220);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_recentKey, jsonEncode(_recent));
  }
}
