class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.choices,
    required this.answer,
    required this.difficulty,
    required this.tags,
    required this.kind,
  });

  final String id;
  final String prompt;
  final List<String> choices;
  final int answer;
  final String difficulty;
  final List<String> tags;
  final String kind;
}

class QuizSide {
  const QuizSide({required this.name, this.members = const []});

  final String name;
  final List<String> members;

  String get label {
    if (members.isEmpty) return name;
    return '$name · ${members.join(' / ')}';
  }
}

enum QuizPhase { question, reveal, finished }

class QuizMatch {
  const QuizMatch({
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

  final List<QuizQuestion> deck;
  final int cursor;
  final List<int> scores;
  final int turn;
  final bool stealing;
  final QuizPhase phase;
  final int target;
  final List<QuizSide> sides;
  final int? picked;
  final int? winner;

  QuizQuestion get question => deck[cursor];

  int get active => stealing ? 1 - turn : turn;

  bool get canSteal => phase == QuizPhase.reveal && picked != null && picked != question.answer && !stealing;

  bool get answeredRight => picked != null && picked == question.answer;

  QuizMatch copy({
    int? cursor,
    List<int>? scores,
    int? turn,
    bool? stealing,
    QuizPhase? phase,
    int? picked,
    int? winner,
    bool clearPicked = false,
    bool clearWinner = false,
  }) {
    return QuizMatch(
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
