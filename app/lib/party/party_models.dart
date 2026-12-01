import '../quiz/quiz_models.dart';

enum PartyKind { tf, speed, link, career }

enum PartyPhase { buzz, question, reveal, finished }

class PartyCard {
  const PartyCard({
    required this.id,
    required this.prompt,
    required this.lines,
    required this.choices,
    required this.answer,
  });

  final String id;
  final String prompt;
  final List<String> lines;
  final List<String> choices;
  final int answer;
}

class PartyMatch {
  const PartyMatch({
    required this.kind,
    required this.deck,
    required this.cursor,
    required this.scores,
    required this.turn,
    required this.stealing,
    required this.phase,
    required this.target,
    required this.sides,
    this.picked,
    this.winner,
  });

  final PartyKind kind;
  final List<PartyCard> deck;
  final int cursor;
  final List<int> scores;
  final int turn;
  final bool stealing;
  final PartyPhase phase;
  final int target;
  final List<QuizSide> sides;
  final int? picked;
  final int? winner;

  PartyCard get card => deck[cursor];

  int get active => stealing ? 1 - turn : turn;

  bool get canSteal =>
      phase == PartyPhase.reveal &&
      picked != null &&
      picked != card.answer &&
      !stealing;

  bool get answeredRight => picked != null && picked == card.answer;

  PartyMatch copy({
    int? cursor,
    List<int>? scores,
    int? turn,
    bool? stealing,
    PartyPhase? phase,
    int? picked,
    int? winner,
    bool clearPicked = false,
    bool clearWinner = false,
  }) {
    return PartyMatch(
      kind: kind,
      deck: deck,
      cursor: cursor ?? this.cursor,
      scores: scores ?? this.scores,
      turn: turn ?? this.turn,
      stealing: stealing ?? this.stealing,
      phase: phase ?? this.phase,
      target: target,
      sides: sides,
      picked: clearPicked ? null : (picked ?? this.picked),
      winner: clearWinner ? null : (winner ?? this.winner),
    );
  }
}

String partyNameKey(PartyKind kind) => switch (kind) {
      PartyKind.tf => 'tfName',
      PartyKind.speed => 'speedName',
      PartyKind.link => 'linkName',
      PartyKind.career => 'careerName',
    };

List<String> partyRuleKeys(PartyKind kind) => switch (kind) {
      PartyKind.tf => const ['tfRule1', 'tfRule2', 'tfRule3', 'tfRule4'],
      PartyKind.speed => const ['speedRule1', 'speedRule2', 'speedRule3', 'speedRule4'],
      PartyKind.link => const ['linkRule1', 'linkRule2', 'linkRule3', 'linkRule4'],
      PartyKind.career => const ['careerRule1', 'careerRule2', 'careerRule3', 'careerRule4'],
    };
