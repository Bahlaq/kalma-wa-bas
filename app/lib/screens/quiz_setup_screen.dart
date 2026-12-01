import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../state/quiz_controller.dart';
import '../theme/usa94_theme.dart';

class QuizSetupScreen extends StatelessWidget {
  const QuizSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final quiz = context.watch<QuizController>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Text(
          l10n.t('quizSetupTitle'),
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.t('quizSetupBlurb'),
          style: const TextStyle(color: Usa94Colors.muted, height: 1.5),
        ),
        const SizedBox(height: 18),
        _card(
          title: l10n.t('quizModeTitle'),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(l10n.t('quizModeDuel')),
                selected: !quiz.teams,
                onSelected: (_) => quiz.setTeams(false),
              ),
              ChoiceChip(
                label: Text(l10n.t('quizModeTeams')),
                selected: quiz.teams,
                onSelected: (_) => quiz.setTeams(true),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (!quiz.teams) _duelNames(quiz, l10n) else _teamNames(quiz, l10n),
        const SizedBox(height: 12),
        _card(
          title: l10n.t('quizScopeTitle'),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in const [
                ('all', 'quizScopeAll'),
                ('arab', 'quizScopeArab'),
                ('europe', 'quizScopeEurope'),
                ('world', 'quizScopeWorld'),
              ])
                ChoiceChip(
                  label: Text(l10n.t(item.$2)),
                  selected: quiz.scope == item.$1,
                  onSelected: (_) => quiz.setScope(item.$1),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          title: l10n.t('levelTitle'),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in const [
                ('all', 'levelAll'),
                ('easy', 'levelEasy'),
                ('medium', 'levelMedium'),
                ('hard', 'levelHard'),
              ])
                ChoiceChip(
                  label: Text(l10n.t(item.$2)),
                  selected: quiz.difficulty == item.$1,
                  onSelected: (_) => quiz.setDifficulty(item.$1),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          title: l10n.t('quizTargetTitle'),
          child: Wrap(
            spacing: 8,
            children: [
              for (final n in const [5, 7, 10])
                ChoiceChip(
                  label: Text(l10n.t('quizFirstTo', {'n': '$n'})),
                  selected: quiz.target == n,
                  onSelected: (_) => quiz.setTarget(n),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.t('quizPool', {'n': '${quiz.poolCount}'}),
          style: const TextStyle(color: Usa94Colors.lime, fontWeight: FontWeight.w800),
        ),
        if (quiz.errorMessage != null) ...[
          const SizedBox(height: 8),
          Text(
            l10n.t(quiz.errorMessage!),
            style: const TextStyle(color: Usa94Colors.red, fontWeight: FontWeight.w700),
          ),
        ],
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: quiz.start,
          child: Text(l10n.t('quizStart')),
        ),
      ],
    );
  }

  Widget _duelNames(QuizController quiz, L10n l10n) {
    return _card(
      title: l10n.t('quizPlayers'),
      child: Column(
        children: [
          _field(l10n.t('quizPlayerOne'), quiz.sideName0, (v) => quiz.updateNames(sideName0: v)),
          const SizedBox(height: 10),
          _field(l10n.t('quizPlayerTwo'), quiz.sideName1, (v) => quiz.updateNames(sideName1: v)),
        ],
      ),
    );
  }

  Widget _teamNames(QuizController quiz, L10n l10n) {
    return Column(
      children: [
        _card(
          title: l10n.t('teamFirst'),
          child: Column(
            children: [
              _field(l10n.t('teamName'), quiz.team0, (v) => quiz.updateNames(team0: v)),
              const SizedBox(height: 10),
              _field(l10n.t('playerOne'), quiz.m00, (v) => quiz.updateNames(m00: v)),
              const SizedBox(height: 10),
              _field(l10n.t('playerTwo'), quiz.m01, (v) => quiz.updateNames(m01: v)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          title: l10n.t('teamSecond'),
          child: Column(
            children: [
              _field(l10n.t('teamName'), quiz.team1, (v) => quiz.updateNames(team1: v)),
              const SizedBox(height: 10),
              _field(l10n.t('playerOne'), quiz.m10, (v) => quiz.updateNames(m10: v)),
              const SizedBox(height: 10),
              _field(l10n.t('playerTwo'), quiz.m11, (v) => quiz.updateNames(m11: v)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _field(String label, String initial, ValueChanged<String> onChanged) {
    return TextFormField(
      initialValue: initial,
      style: const TextStyle(fontWeight: FontWeight.w700),
      decoration: InputDecoration(labelText: label),
      onChanged: onChanged,
    );
  }

  Widget _card({required String title, required Widget child}) {
    return Container(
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
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
