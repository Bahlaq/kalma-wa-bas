import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../state/quiz_controller.dart';
import '../theme/usa94_theme.dart';
import '../widgets/rules_card.dart';
import '../widgets/setup_bits.dart';

class QuizSetupScreen extends StatelessWidget {
  const QuizSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final quiz = context.watch<QuizController>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Text(l10n.t('quizSetupTitle'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text(l10n.t('quizSetupBlurb'), style: const TextStyle(color: Usa94Colors.muted, height: 1.5)),
        const SizedBox(height: 16),
        RulesCard(
          title: l10n.t('quizRulesTitle'),
          rules: [
            l10n.t('quizRule1'),
            l10n.t('quizRule2'),
            l10n.t('quizRule3'),
            l10n.t('quizRule4'),
          ],
        ),
        const SizedBox(height: 16),
        RosterForm(
          roster: quiz.roster,
          onTeams: quiz.setTeams,
          onSide: quiz.setSideName,
          onTeam: quiz.setTeamName,
          onMember: quiz.setMember,
          onAdd: quiz.addMember,
          onRemove: quiz.removeMember,
        ),
        const SizedBox(height: 12),
        ScopeLevelFields(
          scope: quiz.scope,
          difficulty: quiz.difficulty,
          onScope: quiz.setScope,
          onDifficulty: quiz.setDifficulty,
        ),
        const SizedBox(height: 12),
        TargetChips(target: quiz.target, onTarget: quiz.setTarget),
        const SizedBox(height: 14),
        Text(
          l10n.t('quizPool', {'n': '${quiz.poolCount}'}),
          style: const TextStyle(color: Usa94Colors.lime, fontWeight: FontWeight.w800),
        ),
        if (quiz.errorMessage != null) ...[
          const SizedBox(height: 8),
          Text(l10n.t(quiz.errorMessage!), style: const TextStyle(color: Usa94Colors.red, fontWeight: FontWeight.w700)),
        ],
        const SizedBox(height: 16),
        ElevatedButton(onPressed: quiz.start, child: Text(l10n.t('quizStart'))),
      ],
    );
  }
}
