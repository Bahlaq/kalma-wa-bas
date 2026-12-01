import 'dart:math';

import '../quiz/quiz_models.dart';
import 'whoami_models.dart';

List<WhoamiCard> orderWhoami(
  List<WhoamiCard> pool, {
  Set<String> avoidIds = const {},
  Random? random,
}) {
  final rng = random ?? Random();
  final fresh = <WhoamiCard>[];
  final recent = <WhoamiCard>[];
  for (final card in pool) {
    if (avoidIds.contains(card.id)) {
      recent.add(card);
    } else {
      fresh.add(card);
    }
  }
  fresh.shuffle(rng);
  recent.shuffle(rng);
  if (fresh.length >= 3) {
    final cut = rng.nextInt(fresh.length);
    final rotated = [...fresh.skip(cut), ...fresh.take(cut)];
    return [...rotated, ...recent];
  }
  return [...fresh, ...recent];
}

WhoamiMatch startWhoami({
  required List<WhoamiCard> deck,
  required List<QuizSide> sides,
  required int target,
  required int askLimit,
}) {
  return WhoamiMatch(
    deck: deck,
    cursor: 0,
    scores: const [0, 0],
    turn: 0,
    asksLeft: askLimit,
    askLimit: askLimit,
    phase: WhoamiPhase.ask,
    target: target,
    sides: sides,
  );
}

WhoamiMatch whoamiYesNo(WhoamiMatch match, {required bool yes}) {
  if (match.phase != WhoamiPhase.ask || match.asksLeft <= 0) return match;
  final left = match.asksLeft - 1;
  return match.copy(
    asksLeft: left,
    answerLog: [...match.answerLog, yes],
    phase: left == 0 ? WhoamiPhase.judge : WhoamiPhase.ask,
  );
}

WhoamiMatch whoamiGuess(WhoamiMatch match) {
  if (match.phase != WhoamiPhase.ask) return match;
  return match.copy(phase: WhoamiPhase.judge);
}

WhoamiMatch whoamiJudge(WhoamiMatch match, bool correct) {
  if (match.phase != WhoamiPhase.judge) return match;
  if (!correct) {
    return match.copy(phase: WhoamiPhase.reveal, guessedRight: false, clearWinner: true);
  }
  final scores = List<int>.from(match.scores);
  scores[match.turn]++;
  return match.copy(
    scores: scores,
    phase: WhoamiPhase.reveal,
    guessedRight: true,
    clearWinner: true,
  );
}

WhoamiMatch nextWhoami(WhoamiMatch match) {
  if (match.phase == WhoamiPhase.finished) return match;
  if (match.scores[0] >= match.target || match.scores[1] >= match.target) {
    return _finish(match);
  }
  final next = match.cursor + 1;
  if (next >= match.deck.length) return _finish(match);
  return match.copy(
    cursor: next,
    turn: 1 - match.turn,
    asksLeft: match.askLimit,
    phase: WhoamiPhase.ask,
    guessedRight: false,
    clearWinner: true,
    clearLog: true,
  );
}

WhoamiMatch _finish(WhoamiMatch match) {
  int? winner;
  if (match.scores[0] > match.scores[1]) winner = 0;
  if (match.scores[1] > match.scores[0]) winner = 1;
  return match.copy(phase: WhoamiPhase.finished, winner: winner, clearWinner: winner == null);
}
