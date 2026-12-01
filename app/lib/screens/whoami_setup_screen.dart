import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../state/whoami_controller.dart';
import '../theme/usa94_theme.dart';
import '../widgets/rules_card.dart';
import '../widgets/setup_bits.dart';

class WhoamiSetupScreen extends StatelessWidget {
  const WhoamiSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final game = context.watch<WhoamiController>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Text(l10n.t('whoName'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text(l10n.t('whoBlurb'), style: const TextStyle(color: Usa94Colors.muted, height: 1.5)),
        const SizedBox(height: 16),
        RulesCard(
          title: l10n.t('quizRulesTitle'),
          rules: [l10n.t('whoRule1'), l10n.t('whoRule2'), l10n.t('whoRule3'), l10n.t('whoRule4')],
        ),
        const SizedBox(height: 16),
        RosterForm(
          roster: game.roster,
          onTeams: game.setTeams,
          onSide: game.setSideName,
          onTeam: game.setTeamName,
          onMember: game.setMember,
          onAdd: game.addMember,
          onRemove: game.removeMember,
        ),
        const SizedBox(height: 12),
        ScopeLevelFields(
          scope: game.scope,
          difficulty: game.difficulty,
          onScope: game.setScope,
          onDifficulty: game.setDifficulty,
          league: game.league,
          onLeague: game.setLeague,
        ),
        const SizedBox(height: 12),
        TargetChips(target: game.target, onTarget: game.setTarget),
        const SizedBox(height: 12),
        SetupCard(
          title: l10n.t('whoAskLimit'),
          child: Wrap(
            spacing: 8,
            children: [
              for (final n in const [5, 7, 10])
                ChoiceChip(
                  label: Text(l10n.t('whoAsks', {'n': '$n'})),
                  selected: game.askLimit == n,
                  onSelected: (_) => game.setAskLimit(n),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.t('quizPool', {'n': '${game.poolCount}'}),
          style: const TextStyle(color: Usa94Colors.lime, fontWeight: FontWeight.w800),
        ),
        if (game.errorMessage != null) ...[
          const SizedBox(height: 8),
          Text(l10n.t(game.errorMessage!), style: const TextStyle(color: Usa94Colors.red, fontWeight: FontWeight.w700)),
        ],
        const SizedBox(height: 16),
        ElevatedButton(onPressed: game.start, child: Text(l10n.t('quizStart'))),
      ],
    );
  }
}
