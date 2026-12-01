import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/players.dart';
import '../engine/engine.dart' as E;
import '../engine/models.dart';

enum AppView { home, setup, match }

class MatchController extends ChangeNotifier with WidgetsBindingObserver {
  MatchController();

  static const _saveKey = 'kalma-match-v1';
  static const _soundKey = 'kalma-sound';
  static const _recentKey = 'kalma-recent-players-v1';
  static const _recentCap = 180;
  static const _recentFrontWindow = 64;

  AppView view = AppView.home;
  MatchConfig setupConfig = MatchConfig.defaults();
  MatchState? match;
  bool soundOn = true;
  String? errorMessage;
  Timer? _ticker;
  Map<String, List<String>> _recentByBucket = {};

  Future<void> init() async {
    WidgetsBinding.instance.addObserver(this);
    final prefs = await SharedPreferences.getInstance();
    soundOn = prefs.getString(_soundKey) != 'off';
    _loadRecent(prefs);
    final raw = prefs.getString(_saveKey);
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw);
        if (E.validSavedState(decoded)) {
          match = MatchState.fromJson(Map<String, dynamic>.from(decoded as Map));
          if (match!.phase == 'playing') {
            match = E.pause(match!);
          }
        }
      } catch (_) {}
    }
    notifyListeners();
  }

  String _bucketFor(MatchConfig config) =>
      '${config.category}|${config.difficulty}|${config.league}';

  void _loadRecent(SharedPreferences prefs) {
    final raw = prefs.getString(_recentKey);
    if (raw == null || raw.isEmpty) {
      _recentByBucket = {};
      return;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        _recentByBucket = {};
        return;
      }
      _recentByBucket = {
        for (final e in decoded.entries)
          e.key.toString(): (e.value as List).map((v) => v.toString()).toList(),
      };
    } catch (_) {
      _recentByBucket = {};
    }
  }

  Future<void> _persistRecent() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_recentKey, jsonEncode(_recentByBucket));
  }

  /// Remember names that already showed up so the next match prefers others.
  void _rememberRecentFromMatch(MatchState state) {
    final bucket = _bucketFor(state.config);
    final next = List<String>.from(_recentByBucket[bucket] ?? const []);
    final seen = next.toSet();
    void push(String id) {
      if (id.isEmpty || seen.contains(id)) return;
      seen.add(id);
      next.add(id);
    }

    for (final entry in state.history) {
      push(entry.player.id);
    }
    if (state.current != null) {
      push(state.current!.player.id);
    }
    final front = state.deck.take(_recentFrontWindow);
    for (final p in front) {
      push(p.id);
    }
    if (next.length > _recentCap) {
      _recentByBucket[bucket] = next.sublist(next.length - _recentCap);
    } else {
      _recentByBucket[bucket] = next;
    }
    _persistRecent();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (match?.phase == 'playing' && match?.current?.paused == false) {
        match = E.pause(match!);
        _persist();
        notifyListeners();
      }
    }
  }

  bool get hasActiveMatch => match != null && match!.phase != 'finished';

  bool get hasLastFinishedMatch =>
      match != null && match!.phase == 'finished';

  bool get hasAnySavedMatch => match != null;

  String? _poolCacheKey;
  int? _poolCacheCount;

  int get poolPreviewCount {
    final key =
        '${setupConfig.category}|${setupConfig.difficulty}|${setupConfig.league}|${setupConfig.customNames}';
    if (_poolCacheKey == key && _poolCacheCount != null) {
      return _poolCacheCount!;
    }
    final count = E.makePool(builtinPlayers, setupConfig).length;
    _poolCacheKey = key;
    _poolCacheCount = count;
    return count;
  }

  void goHome() {
    if (match?.phase == 'playing') {
      match = E.pause(match!);
      _persist();
    }
    view = AppView.home;
    notifyListeners();
  }

  void goSetup({bool fromExisting = false}) {
    if (match?.phase == 'playing') {
      match = E.pause(match!);
      _persist();
    }
    if (fromExisting && match != null) {
      setupConfig = match!.config.copy();
    }
    view = AppView.setup;
    notifyListeners();
  }

  void resumeMatch() {
    if (match == null) return;
    view = AppView.match;
    _ensureTicker();
    notifyListeners();
  }

  void updateSetup(MatchConfig config, {bool notify = true}) {
    setupConfig = config;
    _poolCacheKey = null;
    _poolCacheCount = null;
    if (notify) notifyListeners();
  }

  void startNewMatch() {
    errorMessage = null;
    try {
      if (match != null) {
        _rememberRecentFromMatch(match!);
      }
      final avoid = Set<String>.from(
        _recentByBucket[_bucketFor(setupConfig)] ?? const [],
      );
      // Fresh RNG each match so deck order does not repeat across sessions.
      final seed = DateTime.now().microsecondsSinceEpoch;
      final rng = Random(seed);
      match = E.createMatch(
        setupConfig,
        builtinPlayers,
        rng.nextDouble,
        avoid,
      );
      _rememberRecentFromMatch(match!);
      view = AppView.match;
      _persist();
      _ensureTicker();
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Bad state: ', '');
      notifyListeners();
    }
  }

  void clearFinishedAndHome() {
    // Keep finished match saved so home can show last result / winner.
    view = AppView.home;
    _persist();
    notifyListeners();
  }

  void discardSavedMatch() {
    match = null;
    _clearSave();
    view = AppView.home;
    notifyListeners();
  }

  void viewLastResult() {
    if (match == null || match!.phase != 'finished') return;
    view = AppView.match;
    notifyListeners();
  }

  void toggleSound() {
    soundOn = !soundOn;
    SharedPreferences.getInstance().then((prefs) {
      prefs.setString(_soundKey, soundOn ? 'on' : 'off');
    });
    notifyListeners();
  }

  void markSeen() => _apply(E.markSeen);
  void acknowledge() => _apply(E.acknowledge);
  void startRound() => _apply((s) => E.startRound(s));

  void togglePause() {
    if (match?.phase != 'playing') return;
    final paused = match!.current!.paused;
    _apply(paused ? E.resume : E.pause);
  }

  String? addHint(String word) {
    if (match == null) return null;
    try {
      match = E.addHint(match!, word);
      _persist();
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Bad state: ', '');
    }
  }

  void award(int team) {
    if (match?.phase != 'playing' || match?.current?.paused == true) return;
    _apply((s) => E.resolveRound(s, team, 'correct'));
  }

  void forbiddenWord() {
    if (match?.phase != 'playing' || match?.current?.paused == true) return;
    final other = 1 - match!.current!.turn;
    _apply((s) => E.resolveRound(s, other, 'forbidden'));
  }

  void skipRound() {
    if (match?.phase != 'playing') return;
    if (match!.current?.paused == false) {
      match = E.pause(match!);
    }
    _apply((s) => E.resolveRound(s, null, 'skip'));
  }

  /// Swap footballer during reveal/ready (before points).
  String? rerollPlayer() {
    if (match == null) return null;
    if (match!.phase != 'reveal' && match!.phase != 'ready') return null;
    try {
      match = E.rerollPlayer(match!);
      _persist();
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Bad state: ', '');
    }
  }

  void timeoutRound() {
    if (match?.phase != 'playing') return;
    _apply((s) => E.resolveRound(s, null, 'timeout'));
  }

  void undoResult() => _apply(E.undoResult);

  void continueMatch() {
    _apply(E.continueMatch);
  }

  void endMatch() {
    if (match?.phase == 'playing') {
      match = E.pause(match!);
    }
    _apply(E.finishMatch);
  }

  void _apply(MatchState Function(MatchState) fn) {
    if (match == null) return;
    final beforeHistory = match!.history.length;
    match = fn(match!);
    if (match!.phase == 'playing' &&
        match!.config.seconds > 0 &&
        E.remaining(match!) == 0) {
      match = E.resolveRound(match!, null, 'timeout');
    }
    // Track each revealed/scored player so the next rounds/matches stay fresh.
    if (match!.history.length > beforeHistory || match!.phase == 'finished') {
      _rememberRecentFromMatch(match!);
    }
    _persist();
    _ensureTicker();
    notifyListeners();
  }

  void _ensureTicker() {
    _ticker?.cancel();
    if (match?.phase == 'playing' &&
        match?.current?.paused == false &&
        match?.config.seconds != 0) {
      _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
        if (match?.phase != 'playing') {
          _ticker?.cancel();
          return;
        }
        final left = E.remaining(match!);
        if (left == 0) {
          match = E.resolveRound(match!, null, 'timeout');
          _persist();
          _ticker?.cancel();
        }
        notifyListeners();
      });
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    if (match == null) {
      await prefs.remove(_saveKey);
      return;
    }
    // Keep in-progress AND finished matches so last game / winner survive.
    await prefs.setString(_saveKey, jsonEncode(match!.toJson()));
  }

  Future<void> _clearSave() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_saveKey);
  }
}
