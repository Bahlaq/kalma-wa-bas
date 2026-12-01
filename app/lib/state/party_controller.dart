import 'dart:convert';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/leagues.dart';
import '../party/party_decks.dart';
import '../party/party_engine.dart';
import '../party/party_models.dart';
import '../party/roster.dart';

enum PartyView { setup, play }

class PartyController extends ChangeNotifier {
  PartyKind kind = PartyKind.tf;
  PartyView view = PartyView.setup;
  final RosterDraft roster = RosterDraft();
  String scope = 'all';
  String difficulty = 'all';
  String league = 'all';
  int target = 7;
  String? errorMessage;
  PartyMatch? match;
  final Map<String, List<String>> _recentByKind = {};

  String get _recentKey => 'kalma-party-${kind.name}-v1';
  List<String> get _recent => _recentByKind.putIfAbsent(kind.name, () => []);

  int get poolCount => _build(Random(1)).length;

  Future<void> init() async {
    for (final value in PartyKind.values) {
      _recentByKind[value.name] = await _load('kalma-party-${value.name}-v1');
    }
  }

  void enter(PartyKind next) {
    kind = next;
    view = PartyView.setup;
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
    final random = Random();
    final built = _build(random);
    if (built.length < 4) {
      errorMessage = 'quizEmpty';
      notifyListeners();
      return;
    }
    final deck = orderDeck(built, avoidIds: _recent.toSet(), random: random);
    match = startParty(kind: kind, deck: deck, sides: roster.toSides(), target: target);
    _remember(match!.card.id);
    errorMessage = null;
    view = PartyView.play;
    notifyListeners();
  }

  void buzz(int side) {
    if (match == null) return;
    match = buzzParty(match!, side);
    notifyListeners();
  }

  void pick(int choice) {
    if (match == null) return;
    match = answerParty(match!, choice);
    notifyListeners();
  }

  void steal() {
    if (match == null) return;
    match = givePartySteal(match!);
    notifyListeners();
  }

  void next() {
    if (match == null) return;
    final before = match!.cursor;
    match = nextParty(match!);
    if (match!.phase != PartyPhase.finished && match!.phase != PartyPhase.reveal && match!.cursor != before) {
      _remember(match!.card.id);
    }
    notifyListeners();
  }

  void leave() {
    view = PartyView.setup;
    match = null;
    notifyListeners();
  }

  List<PartyCard> _build(Random random) {
    return switch (kind) {
      PartyKind.tf => trueFalseCards(scope, difficulty, random),
      PartyKind.speed => speedCards(scope, difficulty),
      PartyKind.link => linkCards(scope, difficulty, random, league: league),
      PartyKind.career =>
        careerCards(scope, difficulty, random, league: league),
    };
  }

  Future<void> _remember(String id) async {
    final recent = _recent;
    if (recent.contains(id)) recent.remove(id);
    recent.add(id);
    if (recent.length > 140) {
      _recentByKind[kind.name] = recent.sublist(recent.length - 140);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_recentKey, jsonEncode(_recent));
  }
}

Future<List<String>> _load(String key) async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(key);
  if (raw == null) return [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) return decoded.map((e) => e.toString()).toList();
  } catch (_) {}
  return [];
}
