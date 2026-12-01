import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../quiz/quiz_models.dart';
import '../state/quiz_controller.dart';
import '../theme/usa94_theme.dart';

class QuizPlayScreen extends StatelessWidget {
  const QuizPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizController>();
    final match = quiz.match;
    final l10n = context.l10n;
    if (match == null) return const SizedBox.shrink();
    if (match.phase == QuizPhase.finished) {
      return _Result(match: match, l10n: l10n);
    }
    final q = match.question;
    final letters = ['أ', 'ب', 'ج', 'د'];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Row(
          children: [
            Expanded(child: _scorePill(match.sides[0].name, match.scores[0], match.active == 0 && match.phase == QuizPhase.question)),
            const SizedBox(width: 10),
            Expanded(child: _scorePill(match.sides[1].name, match.scores[1], match.active == 1 && match.phase == QuizPhase.question)),
          ],
        ),
        if (match.sides.any((side) => side.members.isNotEmpty)) ...[
          const SizedBox(height: 8),
          Text(
            '${match.sides[0].name}: ${match.sides[0].members.join(' · ')}\n${match.sides[1].name}: ${match.sides[1].members.join(' · ')}',
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Usa94Colors.muted, height: 1.4),
          ),
        ],
        const SizedBox(height: 14),
        Text(
          match.stealing ? l10n.t('quizStealTurn', {'name': match.sides[match.active].name}) : l10n.t('quizTurn', {'name': match.sides[match.active].name}),
          style: const TextStyle(color: Usa94Colors.lime, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Usa94Colors.paper,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Usa94Colors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.t(_kindKey(q.kind)),
                style: const TextStyle(color: Usa94Colors.muted, fontWeight: FontWeight.w800, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Text(
                q.prompt,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, height: 1.35),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < 4; i++) ...[
          _option(
            letter: letters[i],
            text: q.choices[i],
            enabled: match.phase == QuizPhase.question,
            state: _optState(match, i),
            onTap: () => context.read<QuizController>().pick(i),
          ),
          const SizedBox(height: 8),
        ],
        if (match.phase == QuizPhase.reveal) ...[
          const SizedBox(height: 8),
          Text(
            match.answeredRight ? l10n.t('quizCorrect') : l10n.t('quizWrong'),
            style: TextStyle(
              color: match.answeredRight ? Usa94Colors.lime : Usa94Colors.red,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 12),
          if (match.canSteal)
            OutlinedButton(
              onPressed: () => context.read<QuizController>().steal(),
              child: Text(l10n.t('quizSteal')),
            ),
          if (match.canSteal) const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => context.read<QuizController>().next(),
            child: Text(
              match.scores.any((s) => s >= match.target)
                  ? l10n.t('quizSeeResult')
                  : l10n.t('quizNext'),
            ),
          ),
        ],
      ],
    );
  }

  String _kindKey(String kind) => switch (kind) {
        'final' => 'quizKindFinal',
        'scorer' => 'quizKindScorer',
        'assist' => 'quizKindAssist',
        'card' => 'quizKindCard',
        'sub' => 'quizKindSub',
        'lineup' => 'quizKindLineup',
        'award' => 'quizKindAward',
        'record' => 'quizKindRecord',
        _ => 'quizKindMoment',
      };

  _Opt _optState(QuizMatch match, int index) {
    if (match.phase == QuizPhase.question) return _Opt.idle;
    if (index == match.question.answer) return _Opt.right;
    if (index == match.picked) return _Opt.wrong;
    return _Opt.idle;
  }

  Widget _scorePill(String name, int score, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: active ? Usa94Colors.royal.withValues(alpha: 0.35) : Usa94Colors.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: active ? Usa94Colors.lime : Usa94Colors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
          Text('$score', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: Usa94Colors.lime)),
        ],
      ),
    );
  }

  Widget _option({
    required String letter,
    required String text,
    required bool enabled,
    required _Opt state,
    required VoidCallback onTap,
  }) {
    final border = switch (state) {
      _Opt.right => Usa94Colors.lime,
      _Opt.wrong => Usa94Colors.red,
      _Opt.idle => Usa94Colors.line,
    };
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: Usa94Colors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border, width: state == _Opt.idle ? 1 : 2),
          ),
          child: Row(
            children: [
              Text(letter, style: const TextStyle(color: Usa94Colors.lime, fontWeight: FontWeight.w900)),
              const SizedBox(width: 10),
              Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700))),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Opt { idle, right, wrong }

class _Result extends StatelessWidget {
  const _Result({required this.match, required this.l10n});

  final QuizMatch match;
  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    final title = match.winner == null
        ? l10n.t('quizTie')
        : l10n.t('quizWinner', {'name': match.sides[match.winner!].name});
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
      children: [
        Text(title, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(
          '${match.sides[0].name} ${match.scores[0]}  ·  ${match.sides[1].name} ${match.scores[1]}',
          style: const TextStyle(color: Usa94Colors.muted, fontSize: 18),
        ),
        const SizedBox(height: 22),
        ElevatedButton(
          onPressed: () => context.read<QuizController>().playAgain(),
          child: Text(l10n.t('quizPlayAgain')),
        ),
      ],
    );
  }
}
