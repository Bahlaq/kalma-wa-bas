import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../party/roster.dart';
import '../theme/usa94_theme.dart';
import 'league_picker.dart';
import 'member_list_editor.dart';

class SetupCard extends StatelessWidget {
  const SetupCard({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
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

class RosterForm extends StatelessWidget {
  const RosterForm({
    super.key,
    required this.roster,
    required this.onTeams,
    required this.onSide,
    required this.onTeam,
    required this.onMember,
    required this.onAdd,
    required this.onRemove,
  });

  final RosterDraft roster;
  final ValueChanged<bool> onTeams;
  final void Function(int side, String value) onSide;
  final void Function(int side, String value) onTeam;
  final void Function(int side, int index, String value) onMember;
  final ValueChanged<int> onAdd;
  final void Function(int side, int index) onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        SetupCard(
          title: l10n.t('quizModeTitle'),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(l10n.t('quizModeDuel')),
                selected: !roster.teams,
                onSelected: (_) => onTeams(false),
              ),
              ChoiceChip(
                label: Text(l10n.t('quizModeTeams')),
                selected: roster.teams,
                onSelected: (_) => onTeams(true),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (!roster.teams)
          SetupCard(
            title: l10n.t('quizPlayers'),
            child: Column(
              children: [
                StickyField(initial: roster.side0, label: l10n.t('quizPlayerOne'), onChanged: (value) => onSide(0, value)),
                const SizedBox(height: 10),
                StickyField(initial: roster.side1, label: l10n.t('quizPlayerTwo'), onChanged: (value) => onSide(1, value)),
              ],
            ),
          )
        else ...[
          _teamCard(l10n, 0, roster.team0, roster.members0),
          const SizedBox(height: 12),
          _teamCard(l10n, 1, roster.team1, roster.members1),
        ],
      ],
    );
  }

  Widget _teamCard(L10n l10n, int side, String teamName, List<String> members) {
    return SetupCard(
      title: l10n.t(side == 0 ? 'teamFirst' : 'teamSecond'),
      child: Column(
        children: [
          StickyField(
            initial: teamName,
            label: l10n.t('teamName'),
            onChanged: (value) => onTeam(side, value),
          ),
          const SizedBox(height: 10),
          MemberListEditor(
            key: ValueKey('members-$side-${members.length}'),
            members: members,
            removeLabel: l10n.t('removePlayer'),
            labelFor: (index) => l10n.t('rosterMember', {'n': '${index + 1}'}),
            onChanged: (index, value) => onMember(side, index, value),
            onRemove: (index) => onRemove(side, index),
          ),
          if (members.length < RosterDraft.maxMembers) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => onAdd(side),
                icon: const Icon(Icons.add),
                label: Text(l10n.t('addPlayer', {'n': '${RosterDraft.maxMembers}'})),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class StickyField extends StatefulWidget {
  const StickyField({super.key, required this.initial, required this.label, required this.onChanged});

  final String initial;
  final String label;
  final ValueChanged<String> onChanged;

  @override
  State<StickyField> createState() => _StickyFieldState();
}

class _StickyFieldState extends State<StickyField> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      style: const TextStyle(fontWeight: FontWeight.w700),
      decoration: InputDecoration(labelText: widget.label),
      onChanged: widget.onChanged,
    );
  }
}

class ScopeLevelFields extends StatelessWidget {
  const ScopeLevelFields({
    super.key,
    required this.scope,
    required this.difficulty,
    required this.onScope,
    required this.onDifficulty,
    this.league = 'all',
    this.onLeague,
  });

  final String scope;
  final String difficulty;
  final ValueChanged<String> onScope;
  final ValueChanged<String> onDifficulty;
  final String league;
  final ValueChanged<String>? onLeague;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        SetupCard(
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
                ('legends', 'packLegends'),
              ])
                ChoiceChip(
                  label: Text(l10n.t(item.$2)),
                  selected: scope == item.$1,
                  onSelected: (_) => onScope(item.$1),
                ),
            ],
          ),
        ),
        if (onLeague != null) ...[
          const SizedBox(height: 12),
          LeaguePicker(
            pack: scope,
            value: league,
            onChanged: onLeague!,
          ),
        ],
        const SizedBox(height: 12),
        SetupCard(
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
                  selected: difficulty == item.$1,
                  onSelected: (_) => onDifficulty(item.$1),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class TargetChips extends StatelessWidget {
  const TargetChips({super.key, required this.target, required this.onTarget, this.titleKey = 'quizTargetTitle'});

  final int target;
  final ValueChanged<int> onTarget;
  final String titleKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SetupCard(
      title: l10n.t(titleKey),
      child: Wrap(
        spacing: 8,
        children: [
          for (final n in const [5, 7, 10])
            ChoiceChip(
              label: Text(l10n.t('quizFirstTo', {'n': '$n'})),
              selected: target == n,
              onSelected: (_) => onTarget(n),
            ),
        ],
      ),
    );
  }
}
