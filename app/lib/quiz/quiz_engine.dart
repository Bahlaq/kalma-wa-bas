import 'dart:math';

import 'quiz_models.dart';

List<QuizQuestion> quizPool(
  List<QuizQuestion> all, {
  required String scope,
  required String difficulty,
}) {
  return all
      .where(
        (q) =>
            (scope == 'all' || q.tags.contains(scope)) &&
            (difficulty == 'all' || q.difficulty == difficulty) &&
            q.choices.length == 4 &&
            q.answer >= 0 &&
            q.answer < 4,
      )
      .toList();
}

List<QuizQuestion> quizDeck(
  List<QuizQuestion> pool, {
  Set<String> avoidIds = const {},
  Random? random,
}) {
  final rng = random ?? Random();
  final fresh = <QuizQuestion>[];
  final recent = <QuizQuestion>[];
  for (final q in pool) {
    if (avoidIds.contains(q.id)) {
      recent.add(q);
    } else {
      fresh.add(q);
    }
  }
  fresh.shuffle(rng);
  recent.shuffle(rng);
  return [...fresh, ...recent];
}

QuizMatch startQuiz({
  required List<QuizQuestion> deck,
  required List<QuizSide> sides,
  required int target,
}) {
  return QuizMatch(
    deck: deck,
    cursor: 0,
    scores: const [0, 0],
    turn: 0,
    stealing: false,
    phase: QuizPhase.question,
    target: target,
    sides: sides,
  );
}

QuizMatch answerQuiz(QuizMatch match, int choice) {
  if (match.phase != QuizPhase.question) return match;
  if (choice < 0 || choice > 3) return match;
  final right = choice == match.question.answer;
  if (right) {
    final scores = List<int>.from(match.scores);
    scores[match.active]++;
    return match.copy(
      scores: scores,
      phase: QuizPhase.reveal,
      picked: choice,
      clearWinner: true,
    );
  }
  return match.copy(
    phase: QuizPhase.reveal,
    picked: choice,
    clearWinner: true,
  );
}

QuizMatch giveSteal(QuizMatch match) {
  if (!match.canSteal) return match;
  return match.copy(
    stealing: true,
    phase: QuizPhase.question,
    clearPicked: true,
  );
}

QuizMatch nextQuestion(QuizMatch match) {
  if (match.phase == QuizPhase.finished) return match;
  if (match.scores[0] >= match.target || match.scores[1] >= match.target) {
    return _finishOnScores(match);
  }
  final next = match.cursor + 1;
  if (next >= match.deck.length) {
    return _finishOnScores(match);
  }
  return match.copy(
    cursor: next,
    turn: 1 - match.turn,
    stealing: false,
    phase: QuizPhase.question,
    clearPicked: true,
    clearWinner: true,
  );
}

QuizMatch _finishOnScores(QuizMatch match) {
  int? winner;
  if (match.scores[0] > match.scores[1]) winner = 0;
  if (match.scores[1] > match.scores[0]) winner = 1;
  return match.copy(
    phase: QuizPhase.finished,
    winner: winner,
    clearWinner: winner == null,
  );
}
