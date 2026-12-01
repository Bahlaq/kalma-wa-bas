import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../platform/screen_secure.dart';
import '../state/whoami_controller.dart';
import '../theme/usa94_theme.dart';
import '../whoami/whoami_models.dart';

class WhoamiPlayScreen extends StatefulWidget {
  const WhoamiPlayScreen({super.key});

  @override
  State<WhoamiPlayScreen> createState() => _WhoamiPlayScreenState();
}

class _WhoamiPlayScreenState extends State<WhoamiPlayScreen> {
  bool _held = false;
  String? _cardId;

  @override
  void initState() {
    super.initState();
    ScreenSecure.setEnabled(true);
  }

  @override
  void dispose() {
    ScreenSecure.setEnabled(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<WhoamiController>();
    final match = game.match;
    final l10n = context.l10n;
    if (match == null) return const SizedBox.shrink();
    if (match.phase == WhoamiPhase.finished) {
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
          ElevatedButton(onPressed: game.leave, child: Text(l10n.t('quizPlayAgain'))),
        ],
      );
    }

    final card = match.card;
    if (_cardId != card.id) {
      _cardId = card.id;
      _held = false;
    }
    final showSecret = _held || match.phase == WhoamiPhase.judge || match.phase == WhoamiPhase.reveal;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Row(
          children: [
            Expanded(child: _pill(match.sides[0].name, match.scores[0], match.turn == 0)),
            const SizedBox(width: 10),
            Expanded(child: _pill(match.sides[1].name, match.scores[1], match.turn == 1)),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          l10n.t('whoTurn', {'ask': match.sides[match.turn].name, 'answer': match.sides[match.answerer].name}),
          style: const TextStyle(color: Usa94Colors.lime, fontWeight: FontWeight.w800, height: 1.4),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.t('whoAsksLeft', {'n': '${match.asksLeft}'}),
          style: const TextStyle(color: Usa94Colors.muted, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Listener(
          onPointerDown: (_) => setState(() => _held = true),
          onPointerUp: (_) => setState(() => _held = false),
          onPointerCancel: (_) => setState(() => _held = false),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Usa94Colors.paper,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Usa94Colors.lime.withValues(alpha: 0.4)),
            ),
            child: showSecret
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(card.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 8),
                      Text(card.country, style: const TextStyle(color: Usa94Colors.lime, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Text(card.clubs.join(' · '), style: const TextStyle(height: 1.4)),
                    ],
                  )
                : Text(l10n.t('whoHold'), style: const TextStyle(fontWeight: FontWeight.w800, height: 1.4)),
          ),
        ),
        const SizedBox(height: 16),
        if (match.phase == WhoamiPhase.ask) ...[
          Row(
            children: [
              Expanded(child: ElevatedButton(onPressed: game.yesNo, child: Text(l10n.t('whoYes')))),
              const SizedBox(width: 10),
              Expanded(child: ElevatedButton(onPressed: game.yesNo, child: Text(l10n.t('whoNo')))),
            ],
          ),
          const SizedBox(height: 10),
          OutlinedButton(onPressed: game.guess, child: Text(l10n.t('whoGuessNow'))),
        ],
        if (match.phase == WhoamiPhase.judge) ...[
          Text(l10n.t('whoJudge'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 10),
          ElevatedButton(onPressed: () => game.judge(true), child: Text(l10n.t('whoGotIt'))),
          const SizedBox(height: 10),
          OutlinedButton(onPressed: () => game.judge(false), child: Text(l10n.t('whoMissed'))),
        ],
        if (match.phase == WhoamiPhase.reveal) ...[
          Text(
            match.guessedRight ? l10n.t('quizCorrect') : l10n.t('quizWrong'),
            style: TextStyle(
              color: match.guessedRight ? Usa94Colors.lime : Usa94Colors.red,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: game.next,
            child: Text(match.scores.any((score) => score >= match.target) ? l10n.t('quizSeeResult') : l10n.t('quizNext')),
          ),
        ],
      ],
    );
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
          Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800))),
          Text('$score', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: Usa94Colors.lime)),
        ],
      ),
    );
  }
}
