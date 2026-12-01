import 'package:flutter/material.dart';

import '../data/players.dart';
import '../engine/engine.dart' as E;
import '../engine/models.dart';
import '../l10n/l10n.dart';
import '../theme/usa94_theme.dart';

class SavedMatchCard extends StatelessWidget {
  const SavedMatchCard({
    super.key,
    required this.match,
    this.onContinue,
    this.onViewResult,
    this.onNewMatch,
  });

  final MatchState match;
  final VoidCallback? onContinue;
  final VoidCallback? onViewResult;
  final VoidCallback? onNewMatch;

  bool get _finished => match.phase == 'finished';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t0 = match.config.teams[0];
    final t1 = match.config.teams[1];
    final s0 = match.scores[0];
    final s1 = match.scores[1];
    final pool = E.makePool(builtinPlayers, match.config).length;
    final seconds = match.config.seconds;

    String winnerLine() {
      if (!_finished) {
        return l10n.t('savedInProgress', {
          'phase': _phaseLabel(l10n),
        });
      }
      if (s0 == s1) return l10n.t('tieRematch');
      final w = s0 > s1 ? t0.name : t1.name;
      return l10n.t('lastWinner', {'name': w});
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Usa94Colors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Usa94Colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: _finished ? Usa94Colors.muted : Usa94Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _finished
                      ? l10n.t('lastMatchTitle')
                      : l10n.t('savedMatchTitle'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
              ),
              Text(
                '$s0 — $s1',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Usa94Colors.lime,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${t0.name}  $s0  —  $s1  ${t1.name}',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(
            winnerLine(),
            style: TextStyle(
              color: _finished ? Usa94Colors.lime : Usa94Colors.muted,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: Usa94Colors.line),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _meta(Icons.groups, l10n.t('metaPlayersRef')),
              _meta(
                Icons.timer_outlined,
                seconds == 0
                    ? l10n.t('noTimer')
                    : l10n.t('metaQuickRounds', {'n': '$seconds'}),
              ),
              _meta(Icons.sports_soccer, l10n.t('metaPool', {'n': '$pool'})),
              if (match.history.isNotEmpty)
                _meta(
                  Icons.menu_book,
                  l10n.t('roundsCount', {'n': '${match.history.length}'}),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (!_finished && onContinue != null)
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: onContinue,
                child: Text(l10n.t('resumeMatch')),
              ),
            )
          else if (_finished) ...[
            if (onViewResult != null)
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: onViewResult,
                  child: Text(l10n.t('viewLastResult')),
                ),
              ),
            if (onNewMatch != null) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: onNewMatch,
                child: Text(l10n.t('newMatch')),
              ),
            ],
          ],
        ],
      ),
    );
  }

  String _phaseLabel(L10n l10n) {
    return switch (match.phase) {
      'reveal' => l10n.t('phaseReveal'),
      'ready' => l10n.t('phaseReady'),
      'playing' => l10n.t('phasePlaying'),
      'result' => l10n.t('phaseResult'),
      _ => match.phase,
    };
  }

  Widget _meta(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Usa94Colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Usa94Colors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Usa94Colors.lime),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
