import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kalma_wa_bas/data/quiz_questions.dart';
import 'package:kalma_wa_bas/party/party_decks.dart';
import 'package:kalma_wa_bas/party/party_engine.dart';
import 'package:kalma_wa_bas/party/party_models.dart';
import 'package:kalma_wa_bas/party/roster.dart';
import 'package:kalma_wa_bas/quiz/quiz_engine.dart';
import 'package:kalma_wa_bas/quiz/quiz_models.dart';
import 'package:kalma_wa_bas/whoami/whoami_engine.dart';
import 'package:kalma_wa_bas/whoami/whoami_models.dart';

void main() {
  test('roster holds up to ten named players', () {
    final roster = RosterDraft()..teams = true;
    for (var i = 0; i < 12; i++) {
      roster.addMember(0);
    }
    expect(roster.members0.length, RosterDraft.maxMembers);
    roster.removeMember(0, 0);
    expect(roster.members0.length, RosterDraft.maxMembers - 1);
    final sides = roster.toSides();
    expect(sides[0].members.length, greaterThan(1));
  });

  test('true or false claims match the quiz bank', () {
    final cards = trueFalseCards('all', 'easy', Random(3));
    expect(cards.length, greaterThanOrEqualTo(4));
    final questions = {
      for (final question in quizPool(builtinQuizQuestions, scope: 'all', difficulty: 'easy'))
        question.id: question,
    };
    for (final card in cards) {
      final parts = card.id.split('-');
      final question = questions[parts[1]]!;
      final proposed = parts.sublist(2).join('-');
      expect(card.lines.single, proposed);
      if (card.answer == 0) {
        expect(proposed, question.choices[question.answer]);
      } else {
        expect(proposed, isNot(question.choices[question.answer]));
        expect(question.choices, contains(proposed));
      }
    }
  });

  test('every new game has a playable pool', () {
    for (final scope in ['all', 'arab', 'europe', 'world']) {
      for (final level in ['all', 'easy', 'medium', 'hard']) {
        expect(trueFalseCards(scope, level, Random(1)).length, greaterThanOrEqualTo(4), reason: 'tf $scope/$level');
        expect(speedCards(scope, level).length, greaterThanOrEqualTo(4), reason: 'speed $scope/$level');
        expect(linkCards(scope, level, Random(1)).length, greaterThanOrEqualTo(4), reason: 'link $scope/$level');
        expect(careerCards(scope, level, Random(1)).length, greaterThanOrEqualTo(4), reason: 'career $scope/$level');
        expect(whoamiCards(scope, level).length, greaterThanOrEqualTo(4), reason: 'who $scope/$level');
      }
    }
  });

  test('link and career answers sit inside four choices', () {
    for (final card in [
      ...linkCards('arab', 'easy', Random(2)),
      ...careerCards('europe', 'hard', Random(2)),
    ]) {
      expect(card.choices.length, 4);
      expect(card.answer, inInclusiveRange(0, 3));
      expect(card.lines, isNotEmpty);
      expect(card.choices.toSet().length, 4);
    }
  });

  test('the faster side can miss and the other side can steal', () {
    final deck = [
      const PartyCard(id: 's1', prompt: 'سؤال', lines: [], choices: ['أ', 'ب', 'ج', 'د'], answer: 2),
      const PartyCard(id: 's2', prompt: 'سؤال ٢', lines: [], choices: ['أ', 'ب', 'ج', 'د'], answer: 0),
    ];
    var match = startParty(
      kind: PartyKind.speed,
      deck: deck,
      sides: const [QuizSide(name: 'أ'), QuizSide(name: 'ب')],
      target: 5,
    );
    expect(match.phase, PartyPhase.buzz);
    match = buzzParty(match, 1);
    match = answerParty(match, 0);
    expect(match.canSteal, isTrue);
    match = givePartySteal(match);
    match = answerParty(match, 2);
    expect(match.scores[0], 1);
    expect(match.answeredRight, isTrue);
  });

  test('who am i spends questions then scores a correct guess', () {
    final deck = [
      const WhoamiCard(id: 'w1', name: 'ميسي', country: 'الأرجنتين', clubs: ['برشلونة']),
      const WhoamiCard(id: 'w2', name: 'رونالدو', country: 'البرتغال', clubs: ['ريال مدريد']),
    ];
    var match = startWhoami(
      deck: deck,
      sides: const [QuizSide(name: 'أحمد'), QuizSide(name: 'محمد')],
      target: 1,
      askLimit: 2,
    );
    match = whoamiYesNo(match, yes: true);
    expect(match.asksLeft, 1);
    expect(match.answerLog, [true]);
    match = whoamiYesNo(match, yes: false);
    expect(match.phase, WhoamiPhase.judge);
    match = whoamiJudge(match, true);
    expect(match.scores[0], 1);
    match = nextWhoami(match);
    expect(match.phase, WhoamiPhase.finished);
    expect(match.winner, 0);
  });
}
