import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/leagues.dart';
import '../engine/models.dart';
import '../l10n/l10n.dart';
import '../state/match_controller.dart';
import '../theme/usa94_theme.dart';
import '../widgets/rules_card.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late final TextEditingController _team0;
  late final TextEditingController _team1;
  late final TextEditingController _m00;
  late final TextEditingController _m01;
  late final TextEditingController _m10;
  late final TextEditingController _m11;
  late int _seconds;
  late int _target;
  late String _difficulty;
  late String _category;
  late String _league;

  static const _packKeys = ['all', 'arab', 'europe', 'world', 'legends'];
  static const _packL10n = {
    'all': 'packAll',
    'legends': 'packLegends',
    'arab': 'packArab',
    'europe': 'packEurope',
    'world': 'packWorld',
  };
  static const _levelKeys = ['all', 'easy', 'medium', 'hard'];
  static const _levelL10n = {
    'all': 'levelAll',
    'easy': 'levelEasy',
    'medium': 'levelMedium',
    'hard': 'levelHard',
  };

  @override
  void initState() {
    super.initState();
    final c = context.read<MatchController>().setupConfig;
    _team0 = TextEditingController(text: c.teams[0].name);
    _team1 = TextEditingController(text: c.teams[1].name);
    _m00 = TextEditingController(text: c.teams[0].members[0]);
    _m01 = TextEditingController(text: c.teams[0].members[1]);
    _m10 = TextEditingController(text: c.teams[1].members[0]);
    _m11 = TextEditingController(text: c.teams[1].members[1]);
    _seconds = c.seconds == 0 ? 60 : c.seconds;
    _target = [5, 7, 11].contains(c.target) ? c.target : 11;
    _difficulty = _levelKeys.contains(c.difficulty) ? c.difficulty : 'all';
    _category = _packKeys.contains(c.category) ? c.category : 'all';
    _league = leagueIds.contains(c.league) ? c.league : 'all';
  }

  @override
  void dispose() {
    _team0.dispose();
    _team1.dispose();
    _m00.dispose();
    _m01.dispose();
    _m10.dispose();
    _m11.dispose();
    super.dispose();
  }

  MatchConfig _buildConfig(L10n l10n) => MatchConfig(
        teams: [
          TeamConfig(
            name: _team0.text.trim().isEmpty
                ? l10n.t('defaultTeam0')
                : _team0.text.trim(),
            members: [
              _m00.text.trim().isEmpty
                  ? l10n.t('defaultM00')
                  : _m00.text.trim(),
              _m01.text.trim().isEmpty
                  ? l10n.t('defaultM01')
                  : _m01.text.trim(),
            ],
          ),
          TeamConfig(
            name: _team1.text.trim().isEmpty
                ? l10n.t('defaultTeam1')
                : _team1.text.trim(),
            members: [
              _m10.text.trim().isEmpty
                  ? l10n.t('defaultM10')
                  : _m10.text.trim(),
              _m11.text.trim().isEmpty
                  ? l10n.t('defaultM11')
                  : _m11.text.trim(),
            ],
          ),
        ],
        seconds: _seconds,
        target: _target,
        category: _category,
        difficulty: _difficulty,
        league: _league,
      );

  void _persistNames(L10n l10n) {
    context
        .read<MatchController>()
        .updateSetup(_buildConfig(l10n), notify: false);
  }

  void _persistAndRefresh(L10n l10n) {
    context.read<MatchController>().updateSetup(_buildConfig(l10n));
    setState(() {});
  }

  InputDecoration _fieldDeco(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFF1A3A2E),
      labelStyle: const TextStyle(
        color: Usa94Colors.lime,
        fontWeight: FontWeight.w700,
      ),
      hintStyle: TextStyle(color: Usa94Colors.muted.withValues(alpha: 0.7)),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Usa94Colors.line, width: 1.4),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Usa94Colors.line, width: 1.4),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Usa94Colors.lime, width: 2),
      ),
    );
  }

  String _errText(L10n l10n, String? code) {
    if (code == null) return '';
    if (code.startsWith('err')) return l10n.t(code);
    return code;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pool = context.select<MatchController, int>((c) => c.poolPreviewCount);
    final err = context.select<MatchController, String?>((c) => c.errorMessage);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        TextButton.icon(
          onPressed: () => context.read<MatchController>().goHome(),
          icon: const Icon(Icons.chevron_right),
          label: Text(l10n.t('home')),
        ),
        Text(
          l10n.t('beforeKickoff'),
          style: const TextStyle(
            color: Usa94Colors.lime,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.t('registerTeams'),
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.t('setupBlurb'),
          style: const TextStyle(color: Usa94Colors.muted, height: 1.6),
        ),
        const SizedBox(height: 20),
        _teamCard(l10n, index: 0, teamCtrl: _team0, m0: _m00, m1: _m01, color: Usa94Colors.royal),
        const SizedBox(height: 14),
        _teamCard(l10n, index: 1, teamCtrl: _team1, m0: _m10, m1: _m11, color: Usa94Colors.red),
        const SizedBox(height: 18),
        _packCard(l10n),
        const SizedBox(height: 14),
        _leagueCard(l10n),
        const SizedBox(height: 14),
        _levelCard(l10n),
        const SizedBox(height: 14),
        _timeAndTargetCard(l10n),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Usa94Colors.paper,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Usa94Colors.line),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Usa94Colors.lime.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Usa94Colors.lime.withValues(alpha: 0.35),
                  ),
                ),
                child: const Icon(Icons.groups, color: Usa94Colors.lime),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.t('poolReady', {'n': '$pool'}),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        if (err != null) ...[
          const SizedBox(height: 12),
          Text(
            _errText(l10n, err),
            style: const TextStyle(color: Usa94Colors.red),
          ),
        ],
        const SizedBox(height: 20),
        RulesCard(
          title: l10n.t('kalmaRulesTitle'),
          rules: [
            l10n.t('kalmaRule1'),
            l10n.t('kalmaRule2'),
            l10n.t('kalmaRule3'),
            l10n.t('kalmaRule4'),
            l10n.t('kalmaRule5'),
            l10n.t('kalmaRule6'),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: () {
              final ctrl = context.read<MatchController>();
              ctrl.updateSetup(_buildConfig(l10n));
              ctrl.startNewMatch();
            },
            child: Text(l10n.t('startMatch')),
          ),
        ),
      ],
    );
  }

  Widget _teamCard(
    L10n l10n, {
    required int index,
    required TextEditingController teamCtrl,
    required TextEditingController m0,
    required TextEditingController m1,
    required Color color,
  }) {
    return Container(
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
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                index == 0 ? l10n.t('teamFirst') : l10n.t('teamSecond'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Usa94Colors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: teamCtrl,
            style: const TextStyle(
              color: Usa94Colors.ink,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
            cursorColor: Usa94Colors.lime,
            textInputAction: TextInputAction.next,
            decoration: _fieldDeco(
              l10n.t('teamName'),
              index == 0 ? l10n.t('teamHint0') : l10n.t('teamHint1'),
            ),
            onChanged: (_) => _persistNames(l10n),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: m0,
            style: const TextStyle(
              color: Usa94Colors.ink,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
            cursorColor: Usa94Colors.lime,
            textInputAction: TextInputAction.next,
            decoration: _fieldDeco(
              l10n.t('playerOne'),
              index == 0 ? l10n.t('defaultM00') : l10n.t('defaultM10'),
            ),
            onChanged: (_) => _persistNames(l10n),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: m1,
            style: const TextStyle(
              color: Usa94Colors.ink,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
            cursorColor: Usa94Colors.lime,
            textInputAction: TextInputAction.done,
            decoration: _fieldDeco(
              l10n.t('playerTwo'),
              index == 0 ? l10n.t('defaultM01') : l10n.t('defaultM11'),
            ),
            onChanged: (_) => _persistNames(l10n),
          ),
        ],
      ),
    );
  }

  Widget _packCard(L10n l10n) {
    return _optionCard(
      title: l10n.t('packTitle'),
      children: [
        for (final key in _packKeys)
          _optionTile(
            label: l10n.t(_packL10n[key]!),
            selected: _category == key,
            onTap: () {
              setState(() {
                _category = key;
                if (key != 'all') _league = 'all';
              });
              _persistAndRefresh(l10n);
            },
          ),
      ],
    );
  }

  Widget _leagueCard(L10n l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Usa94Colors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Usa94Colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.t('leagueTitle'),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.t('leagueHint'),
            style: const TextStyle(color: Usa94Colors.muted, height: 1.4),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final id in leagueIds)
                ChoiceChip(
                  label: Text(l10n.t(leagueL10n[id]!)),
                  selected: _league == id,
                  onSelected: (_) {
                    setState(() {
                      _league = id;
                      if (id != 'all') _category = 'all';
                    });
                    _persistAndRefresh(l10n);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _levelCard(L10n l10n) {
    return _optionCard(
      title: l10n.t('levelTitle'),
      children: [
        for (final key in _levelKeys)
          _optionTile(
            label: l10n.t(_levelL10n[key]!),
            selected: _difficulty == key,
            onTap: () {
              setState(() => _difficulty = key);
              _persistAndRefresh(l10n);
            },
          ),
      ],
    );
  }

  Widget _optionCard({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Usa94Colors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Usa94Colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _optionTile({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: selected
                ? Usa94Colors.royal.withValues(alpha: 0.35)
                : Usa94Colors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? Usa94Colors.lime : Usa94Colors.line,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Usa94Colors.lime : Usa94Colors.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  Widget _timeAndTargetCard(L10n l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Usa94Colors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Usa94Colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.t('roundTime'),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [30, 45, 60, 90].map((s) {
              final selected = _seconds == s;
              return ChoiceChip(
                label: Text(l10n.t('secondsShort', {'n': '$s'})),
                selected: selected,
                onSelected: (_) {
                  setState(() => _seconds = s);
                  _persistAndRefresh(l10n);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Text(
            l10n.t('winTitle'),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [5, 7, 11].map((t) {
              final selected = _target == t;
              return ChoiceChip(
                label: Text(
                  t == 11
                      ? l10n.t('winPast10')
                      : l10n.t('winFirstTo', {'n': '$t'}),
                ),
                selected: selected,
                onSelected: (_) {
                  setState(() => _target = t);
                  _persistAndRefresh(l10n);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
