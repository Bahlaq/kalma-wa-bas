import 'dart:math';

import '../quiz/quiz_models.dart';
import 'party_models.dart';

List<PartyCard> orderDeck(
  List<PartyCard> pool, {
  Set<String> avoidIds = const {},
  Random? random,
}) {
  final rng = random ?? Random();
  final fresh = <PartyCard>[];
  final recent = <PartyCard>[];
  for (final card in pool) {
    if (avoidIds.contains(card.id)) {
      recent.add(card);
    } else {
      fresh.add(card);
    }
  }
  fresh.shuffle(rng);
  recent.shuffle(rng);
  return [...fresh, ...recent];
}

PartyMatch startParty({
  required PartyKind kind,
  required List<PartyCard> deck,
  required List<QuizSide> sides,
  required int target,
}) {
  return PartyMatch(
    kind: kind,
    deck: deck,
    cursor: 0,
    scores: const [0, 0],
    turn: 0,
    stealing: false,
    phase: kind == PartyKind.speed ? PartyPhase.buzz : PartyPhase.question,
    target: target,
    sides: sides,
  );
}

PartyMatch buzzParty(PartyMatch match, int side) {
  if (match.phase != PartyPhase.buzz) return match;
  if (side != 0 && side != 1) return match;
  return match.copy(turn: side, stealing: false, phase: PartyPhase.question, clearPicked: true);
}

PartyMatch answerParty(PartyMatch match, int choice) {
  if (match.phase != PartyPhase.question) return match;
  if (choice < 0 || choice >= match.card.choices.length) return match;
  if (choice == match.card.answer) {
    final scores = List<int>.from(match.scores);
    scores[match.active]++;
    return match.copy(
      scores: scores,
      phase: PartyPhase.reveal,
      picked: choice,
      clearWinner: true,
    );
  }
  return match.copy(phase: PartyPhase.reveal, picked: choice, clearWinner: true);
}

PartyMatch givePartySteal(PartyMatch match) {
  if (!match.canSteal) return match;
  return match.copy(stealing: true, phase: PartyPhase.question, clearPicked: true);
}

PartyMatch nextParty(PartyMatch match) {
  if (match.phase == PartyPhase.finished) return match;
  if (match.scores[0] >= match.target || match.scores[1] >= match.target) {
    return _finish(match);
  }
  final next = match.cursor + 1;
  if (next >= match.deck.length) return _finish(match);
  return match.copy(
    cursor: next,
    turn: 1 - match.turn,
    stealing: false,
    phase: match.kind == PartyKind.speed ? PartyPhase.buzz : PartyPhase.question,
    clearPicked: true,
    clearWinner: true,
  );
}

PartyMatch _finish(PartyMatch match) {
  int? winner;
  if (match.scores[0] > match.scores[1]) winner = 0;
  if (match.scores[1] > match.scores[0]) winner = 1;
  return match.copy(
    phase: PartyPhase.finished,
    winner: winner,
    clearWinner: winner == null,
  );
}
