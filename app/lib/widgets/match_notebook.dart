import 'package:flutter/material.dart';

import '../engine/engine.dart' as E;
import '../engine/models.dart';
import '../l10n/l10n.dart';
import '../theme/usa94_theme.dart';

/// End-of-match log: who answered which footballer.
class MatchNotebook extends StatefulWidget {
  const MatchNotebook({super.key, required this.match});

  final MatchState match;

  @override
  State<MatchNotebook> createState() => _MatchNotebookState();
}

class _MatchNotebookState extends State<MatchNotebook> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final history = widget.match.history;
    if (history.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Usa94Colors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Usa94Colors.line),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Row(
                children: [
                  const Icon(Icons.menu_book, color: Usa94Colors.lime, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.t('matchNotebook'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Text(
                    l10n.t('roundsCount', {'n': '${history.length}'}),
                    style: const TextStyle(
                      color: Usa94Colors.muted,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: Usa94Colors.muted,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1, color: Usa94Colors.line),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Column(
                children: [
                  for (final entry in history) _row(l10n, entry),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(L10n l10n, HistoryEntry entry) {
    final answerer = E.historyAnswerer(widget.match, entry);
    final teamColor = entry.winner == null
        ? Usa94Colors.muted
        : (entry.winner == 0 ? Usa94Colors.royal : Usa94Colors.red);
    final answerLabel = entry.reason == 'forbidden'
        ? l10n.t('kalmaForbidden')
        : entry.winner == null
            ? (entry.reason == 'timeout'
                ? l10n.t('notebookTimeout')
                : l10n.t('notebookSkip'))
            : l10n.t('notebookAnswered', {'name': answerer});

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Usa94Colors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Usa94Colors.line),
            ),
            child: Text(
              '${entry.number}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: Usa94Colors.lime,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.player.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  answerLabel,
                  style: TextStyle(
                    color: teamColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MatchStatsStrip extends StatelessWidget {
  const MatchStatsStrip({super.key, required this.match});

  final MatchState match;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rounds = match.history.length;
    final hints = E.historyHintCount(match);
    final correct = E.historyCorrectCount(match);

    Widget cell(String value, String label) {
      return Expanded(
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Usa94Colors.lime,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Usa94Colors.muted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Usa94Colors.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Usa94Colors.line),
      ),
      child: Row(
        children: [
          cell('$rounds', l10n.t('statRounds')),
          Container(width: 1, height: 36, color: Usa94Colors.line),
          cell('$hints', l10n.t('statHints')),
          Container(width: 1, height: 36, color: Usa94Colors.line),
          cell('$correct', l10n.t('statCorrect')),
        ],
      ),
    );
  }
}
