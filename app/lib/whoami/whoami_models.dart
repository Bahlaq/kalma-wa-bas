import '../quiz/quiz_models.dart';

enum WhoamiPhase { ask, judge, reveal, finished }

class WhoamiCard {
  const WhoamiCard({
    required this.id,
    required this.name,
    required this.country,
    required this.clubs,
  });

  final String id;
  final String name;
  final String country;
  final List<String> clubs;
}

class WhoamiMatch {
  const WhoamiMatch({
    required this.deck,
    required this.cursor,
    required this.scores,
    required this.turn,
    required this.asksLeft,
    required this.askLimit,
    required this.phase,
    required this.target,
    required this.sides,
    this.guessedRight = false,
    this.winner,
  });

  final List<WhoamiCard> deck;
  final int cursor;
  final List<int> scores;
  final int turn;
  final int asksLeft;
  final int askLimit;
  final WhoamiPhase phase;
  final int target;
  final List<QuizSide> sides;
  final bool guessedRight;
  final int? winner;

  WhoamiCard get card => deck[cursor];

  int get answerer => 1 - turn;

  WhoamiMatch copy({
    int? cursor,
    List<int>? scores,
    int? turn,
    int? asksLeft,
    WhoamiPhase? phase,
    bool? guessedRight,
    int? winner,
    bool clearWinner = false,
  }) {
    return WhoamiMatch(
      deck: deck,
      cursor: cursor ?? this.cursor,
      scores: scores ?? this.scores,
      turn: turn ?? this.turn,
      asksLeft: asksLeft ?? this.asksLeft,
      askLimit: askLimit,
      phase: phase ?? this.phase,
      target: target,
      sides: sides,
      guessedRight: guessedRight ?? this.guessedRight,
      winner: clearWinner ? null : (winner ?? this.winner),
    );
  }
}
