import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../party/party_models.dart';
import '../state/party_controller.dart';
import '../theme/usa94_theme.dart';

class PartyPlayScreen extends StatelessWidget {
  const PartyPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final party = context.watch<PartyController>();
    final match = party.match;
    final l10n = context.l10n;
    if (match == null) return const SizedBox.shrink();
    if (match.phase == PartyPhase.finished) return _Result(match: match, l10n: l10n);

    final card = match.card;
    final letters = ['أ', 'ب', 'ج', 'د'];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Row(
          children: [
            Expanded(child: _pill(match.sides[0].name, match.scores[0], match.phase != PartyPhase.buzz && match.active == 0)),
            const SizedBox(width: 10),
            Expanded(child: _pill(match.sides[1].name, match.scores[1], match.phase != PartyPhase.buzz && match.active == 1)),
          ],
        ),
        if (match.sides.any((side) => side.members.isNotEmpty)) ...[
          const SizedBox(height: 8),
          Text(
            '${match.sides[0].name}: ${match.sides[0].members.join(' · ')}\n${match.sides[1].name}: ${match.sides[1].members.join(' · ')}',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Usa94Colors.muted, height: 1.4),
          ),
        ],
        const SizedBox(height: 14),
        if (match.phase == PartyPhase.buzz)
          Text(l10n.t('speedBuzzHint'), style: const TextStyle(color: Usa94Colors.lime, fontWeight: FontWeight.w800))
        else
          Text(
            match.stealing
                ? l10n.t('quizStealTurn', {'name': match.sides[match.active].name})
                : l10n.t('quizTurn', {'name': match.sides[match.active].name}),
            style: const TextStyle(color: Usa94Colors.lime, fontWeight: FontWeight.w800),
          ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Usa94Colors.paper,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Usa94Colors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(card.prompt, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, height: 1.35)),
              if (card.lines.isNotEmpty) ...[
                const SizedBox(height: 12),
                for (final line in card.lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(line, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (match.phase == PartyPhase.buzz) ...[
          _buzzButton(context, 0, match.sides[0].name, Usa94Colors.royal),
          const SizedBox(height: 10),
          _buzzButton(context, 1, match.sides[1].name, Usa94Colors.red),
        ] else ...[
          for (var i = 0; i < card.choices.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _option(
              letter: i < letters.length ? letters[i] : '${i + 1}',
              text: card.choices[i],
              enabled: match.phase == PartyPhase.question,
              state: _state(match, i),
              onTap: () => context.read<PartyController>().pick(i),
            ),
          ],
          if (match.phase == PartyPhase.reveal) ...[
            const SizedBox(height: 14),
            Text(
              match.answeredRight ? l10n.t('quizCorrect') : l10n.t('quizWrong'),
              style: TextStyle(
                color: match.answeredRight ? Usa94Colors.lime : Usa94Colors.red,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 10),
            if (match.canSteal)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OutlinedButton(
                  onPressed: () => context.read<PartyController>().steal(),
                  child: Text(l10n.t('quizSteal')),
                ),
              ),
            ElevatedButton(
              onPressed: () => context.read<PartyController>().next(),
              child: Text(
                match.scores.any((score) => score >= match.target) ? l10n.t('quizSeeResult') : l10n.t('quizNext'),
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buzzButton(BuildContext context, int side, String name, Color color) {
    return SizedBox(
      width: double.infinity,
      height: 72,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Usa94Colors.ink),
        onPressed: () => context.read<PartyController>().buzz(side),
        child: Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      ),
    );
  }

  _Opt _state(PartyMatch match, int index) {
    if (match.phase != PartyPhase.reveal) return _Opt.idle;
    if (index == match.card.answer) return _Opt.right;
    if (index == match.picked) return _Opt.wrong;
    return _Opt.idle;
  }

  Widget _pill(String name, int score, bool active) {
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

  final PartyMatch match;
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
          onPressed: () => context.read<PartyController>().leave(),
          child: Text(l10n.t('quizPlayAgain')),
        ),
      ],
    );
  }
}
