import 'package:flutter_test/flutter_test.dart';
import 'package:kalma_wa_bas/data/quiz_questions.dart';
import 'package:kalma_wa_bas/quiz/quiz_engine.dart';
import 'package:kalma_wa_bas/quiz/quiz_models.dart';

void main() {
  test('every scope and level has a playable quiz pool', () {
    for (final scope in ['all', 'arab', 'europe', 'world']) {
      for (final level in ['all', 'easy', 'medium', 'hard']) {
        final pool = quizPool(builtinQuizQuestions, scope: scope, difficulty: level);
        expect(pool.length, greaterThanOrEqualTo(4), reason: '$scope/$level');
      }
    }
  });

  test('wrong answer offers a steal and a correct steal scores', () {
    final deck = quizPool(builtinQuizQuestions, scope: 'all', difficulty: 'easy').take(3).toList();
    var match = startQuiz(
      deck: deck,
      sides: const [QuizSide(name: 'أ'), QuizSide(name: 'ب')],
      target: 2,
    );
    final wrong = [0, 1, 2, 3].firstWhere((i) => i != match.question.answer);
    match = answerQuiz(match, wrong);
    expect(match.canSteal, isTrue);
    expect(match.scores, [0, 0]);
    match = giveSteal(match);
    expect(match.phase, QuizPhase.question);
    expect(match.active, 1);
    match = answerQuiz(match, match.question.answer);
    expect(match.scores, [0, 1]);
    expect(match.answeredRight, isTrue);
  });

  test('reaching the target finishes the match', () {
    final deck = quizPool(builtinQuizQuestions, scope: 'world', difficulty: 'easy').take(4).toList();
    var match = startQuiz(
      deck: deck,
      sides: const [QuizSide(name: 'أ'), QuizSide(name: 'ب')],
      target: 1,
    );
    match = answerQuiz(match, match.question.answer);
    expect(match.phase, QuizPhase.reveal);
    expect(match.scores[0], 1);
    match = nextQuestion(match);
    expect(match.phase, QuizPhase.finished);
    expect(match.winner, 0);
  });
}