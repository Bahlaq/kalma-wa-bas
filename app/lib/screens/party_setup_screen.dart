import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../party/party_models.dart';
import '../state/party_controller.dart';
import '../theme/usa94_theme.dart';
import '../widgets/rules_card.dart';
import '../widgets/setup_bits.dart';

class PartySetupScreen extends StatelessWidget {
  const PartySetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final party = context.watch<PartyController>();
    final rules = [for (final key in partyRuleKeys(party.kind)) l10n.t(key)];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Text(l10n.t(partyNameKey(party.kind)), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text(l10n.t(_blurbKey(party.kind)), style: const TextStyle(color: Usa94Colors.muted, height: 1.5)),
        const SizedBox(height: 16),
        RulesCard(title: l10n.t('quizRulesTitle'), rules: rules),
        const SizedBox(height: 16),
        RosterForm(
          roster: party.roster,
          onTeams: party.setTeams,
          onSide: party.setSideName,
          onTeam: party.setTeamName,
          onMember: party.setMember,
          onAdd: party.addMember,
          onRemove: party.removeMember,
        ),
        const SizedBox(height: 12),
        ScopeLevelFields(
          scope: party.scope,
          difficulty: party.difficulty,
          onScope: party.setScope,
          onDifficulty: party.setDifficulty,
          league: party.league,
          onLeague: party.setLeague,
        ),
        const SizedBox(height: 12),
        TargetChips(target: party.target, onTarget: party.setTarget),
        const SizedBox(height: 14),
        Text(
          l10n.t('quizPool', {'n': '${party.poolCount}'}),
          style: const TextStyle(color: Usa94Colors.lime, fontWeight: FontWeight.w800),
        ),
        if (party.errorMessage != null) ...[
          const SizedBox(height: 8),
          Text(l10n.t(party.errorMessage!), style: const TextStyle(color: Usa94Colors.red, fontWeight: FontWeight.w700)),
        ],
        const SizedBox(height: 16),
        ElevatedButton(onPressed: party.start, child: Text(l10n.t('quizStart'))),
      ],
    );
  }

  String _blurbKey(PartyKind kind) => switch (kind) {
        PartyKind.tf => 'tfBlurb',
        PartyKind.speed => 'speedBlurb',
        PartyKind.link => 'linkBlurb',
        PartyKind.career => 'careerBlurb',
      };
}
