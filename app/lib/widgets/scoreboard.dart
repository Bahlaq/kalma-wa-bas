import 'package:flutter/material.dart';

import '../engine/models.dart';
import '../theme/usa94_theme.dart';

class Scoreboard extends StatelessWidget {
  const Scoreboard({super.key, required this.match});

  final MatchState match;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Usa94Colors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Usa94Colors.line),
      ),
      child: Column(
        children: [
          Container(
            height: 3,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Usa94Colors.lime, Usa94Colors.royal, Usa94Colors.lime],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Expanded(child: _team(0)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Usa94Colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Usa94Colors.line),
                  ),
                  child: Text(
                    '${match.scores[0]}  —  ${match.scores[1]}',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Usa94Colors.lime,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                Expanded(child: _team(1)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _team(int i) {
    final team = match.config.teams[i];
    final color = i == 0 ? Usa94Colors.royal : Usa94Colors.red;
    return Column(
      crossAxisAlignment:
          i == 0 ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: Text(
            team.name,
            style: TextStyle(
              color: color == Usa94Colors.royal ? Usa94Colors.lime : Usa94Colors.red,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}
