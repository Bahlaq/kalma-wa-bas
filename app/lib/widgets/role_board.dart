import 'package:flutter/material.dart';

import '../engine/engine.dart' as E;
import '../engine/models.dart';
import '../l10n/l10n.dart';
import '../theme/usa94_theme.dart';

/// Shows who saw the footballer vs who guesses, per team, and whose turn it is.
class RoleBoard extends StatelessWidget {
  const RoleBoard({
    super.key,
    required this.match,
    this.showTurnBadge = false,
    this.compact = false,
  });

  final MatchState match;
  final bool showTurnBadge;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = match.current!;
    return Column(
      children: [
        for (var i = 0; i < 2; i++) ...[
          if (i > 0) SizedBox(height: compact ? 8 : 12),
          _TeamRolesCard(
            match: match,
            teamIndex: i,
            isTurn: showTurnBadge && current.turn == i,
            compact: compact,
            l10n: l10n,
          ),
        ],
      ],
    );
  }
}

class _TeamRolesCard extends StatelessWidget {
  const _TeamRolesCard({
    required this.match,
    required this.teamIndex,
    required this.isTurn,
    required this.compact,
    required this.l10n,
  });

  final MatchState match;
  final int teamIndex;
  final bool isTurn;
  final bool compact;
  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    final team = match.config.teams[teamIndex];
    final clue = E.cluePerson(match, teamIndex);
    final guess = E.guessPerson(match, teamIndex);
    final saw = match.current!.seen[teamIndex];
    final accent = teamIndex == 0 ? Usa94Colors.royal : Usa94Colors.red;
    final accentSoft = teamIndex == 0 ? Usa94Colors.lime : Usa94Colors.red;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: Usa94Colors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isTurn ? Usa94Colors.lime : accent.withValues(alpha: 0.45),
          width: isTurn ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: accent.withValues(alpha: 0.5)),
                ),
                child: Text(
                  team.name,
                  style: TextStyle(
                    color: accentSoft,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ),
              const Spacer(),
              if (isTurn)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Usa94Colors.lime.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Usa94Colors.lime),
                  ),
                  child: Text(
                    l10n.t('yourTurn'),
                    style: const TextStyle(
                      color: Usa94Colors.lime,
                      fontWeight: FontWeight.w900,
                      fontSize: 11,
                    ),
                  ),
                )
              else if (saw)
                Row(
                  children: [
                    const Icon(Icons.check_circle,
                        color: Usa94Colors.lime, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      l10n.t('sawSecret'),
                      style: const TextStyle(
                        color: Usa94Colors.muted,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          SizedBox(height: compact ? 10 : 14),
          Row(
            children: [
              Expanded(
                child: _RoleTile(
                  name: clue,
                  role: l10n.t('roleGivesWord'),
                  icon: Icons.visibility,
                  seen: saw,
                  l10n: l10n,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(
                  Icons.arrow_forward,
                  color: accentSoft.withValues(alpha: 0.8),
                ),
              ),
              Expanded(
                child: _RoleTile(
                  name: guess,
                  role: l10n.t('roleGuesses'),
                  icon: Icons.psychology_alt,
                  seen: false,
                  l10n: l10n,
                  highlight: isTurn,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoleTile extends StatelessWidget {
  const _RoleTile({
    required this.name,
    required this.role,
    required this.icon,
    required this.seen,
    required this.l10n,
    this.highlight = false,
  });

  final String name;
  final String role;
  final IconData icon;
  final bool seen;
  final L10n l10n;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlight
            ? Usa94Colors.royal.withValues(alpha: 0.25)
            : Usa94Colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight ? Usa94Colors.lime : Usa94Colors.line,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Usa94Colors.lime),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  role,
                  style: const TextStyle(
                    color: Usa94Colors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (seen)
                const Icon(Icons.check, size: 16, color: Usa94Colors.lime),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
          if (seen) ...[
            const SizedBox(height: 4),
            Text(
              l10n.t('hasSeenPlayer'),
              style: const TextStyle(
                color: Usa94Colors.lime,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class RoundMetaBar extends StatelessWidget {
  const RoundMetaBar({
    super.key,
    required this.match,
  });

  final MatchState match;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final starter = match.config.teams[match.current!.turn].name;
    final seconds = match.config.seconds;

    Widget chip(IconData icon, String text) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: Usa94Colors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Usa94Colors.line),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: Usa94Colors.lime),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        chip(
          Icons.timer_outlined,
          seconds == 0
              ? l10n.t('noTimer')
              : l10n.t('secondsShort', {'n': '$seconds'}),
        ),
        const SizedBox(width: 8),
        chip(Icons.flag, l10n.t('teamStarts', {'name': starter})),
      ],
    );
  }
}
