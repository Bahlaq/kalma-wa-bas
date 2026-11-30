import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/players.dart';
import '../engine/models.dart';
import '../state/match_controller.dart';
import '../theme/usa94_theme.dart';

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

  static const _packs = <String, String>{
    'all': 'كل الملاعب',
    'legends': 'أساطير أوروبا',
    'arab': 'نجوم عرب',
    'world': 'أوروبا والعالم',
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
    _difficulty = ['all', 'easy', 'medium', 'hard'].contains(c.difficulty)
        ? c.difficulty
        : 'all';
    _category = _packs.containsKey(c.category) ? c.category : 'all';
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

  MatchConfig _buildConfig() => MatchConfig(
        teams: [
          TeamConfig(
            name: _team0.text.trim().isEmpty ? 'الصقور' : _team0.text.trim(),
            members: [
              _m00.text.trim().isEmpty ? 'عمر' : _m00.text.trim(),
              _m01.text.trim().isEmpty ? 'أحمد' : _m01.text.trim(),
            ],
          ),
          TeamConfig(
            name: _team1.text.trim().isEmpty ? 'النمور' : _team1.text.trim(),
            members: [
              _m10.text.trim().isEmpty ? 'محمد' : _m10.text.trim(),
              _m11.text.trim().isEmpty ? 'خالد' : _m11.text.trim(),
            ],
          ),
        ],
        seconds: _seconds,
        target: _target,
        category: _category,
        difficulty: _difficulty,
      );

  /// Text edits: persist quietly (no full rebuild / hang).
  void _persistNames() {
    context.read<MatchController>().updateSetup(_buildConfig(), notify: false);
  }

  /// Pack / level / time: rebuild pool count.
  void _persistAndRefresh() {
    context.read<MatchController>().updateSetup(_buildConfig());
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

  @override
  Widget build(BuildContext context) {
    final pool = context.select<MatchController, int>((c) => c.poolPreviewCount);
    final err = context.select<MatchController, String?>((c) => c.errorMessage);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        TextButton.icon(
          onPressed: () => context.read<MatchController>().goHome(),
          icon: const Icon(Icons.chevron_right),
          label: const Text('الرئيسية'),
        ),
        const Text(
          'قبل صافرة البداية',
          style: TextStyle(
            color: Usa94Colors.lime,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'سجّلوا الفريقين',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        const Text(
          'فريقان، أربعة أسماء، ملعب، مستوى، ووقت الجولة.',
          style: TextStyle(color: Usa94Colors.muted, height: 1.6),
        ),
        const SizedBox(height: 20),
        _teamCard(
          index: 0,
          teamCtrl: _team0,
          m0: _m00,
          m1: _m01,
          color: Usa94Colors.royal,
        ),
        const SizedBox(height: 14),
        _teamCard(
          index: 1,
          teamCtrl: _team1,
          m0: _m10,
          m1: _m11,
          color: Usa94Colors.red,
        ),
        const SizedBox(height: 18),
        _packCard(),
        const SizedBox(height: 14),
        _levelCard(),
        const SizedBox(height: 14),
        _timeAndTargetCard(),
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
                  '$pool لاعب جاهز في الاختيار الحالي',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        if (err != null) ...[
          const SizedBox(height: 12),
          Text(err, style: const TextStyle(color: Usa94Colors.red)),
        ],
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: () {
              final ctrl = context.read<MatchController>();
              ctrl.updateSetup(_buildConfig());
              ctrl.startNewMatch();
            },
            child: const Text('يلا نبدأ'),
          ),
        ),
      ],
    );
  }

  Widget _teamCard({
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
                'الفريق ${index == 0 ? 'الأول' : 'الثاني'}',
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
              'اسم الفريق',
              index == 0 ? 'مثال: الصقور' : 'مثال: النمور',
            ),
            onChanged: (_) => _persistNames(),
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
              'اللاعب الأول',
              index == 0 ? 'عمر' : 'محمد',
            ),
            onChanged: (_) => _persistNames(),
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
              'اللاعب الثاني',
              index == 0 ? 'أحمد' : 'خالد',
            ),
            onChanged: (_) => _persistNames(),
          ),
        ],
      ),
    );
  }

  Widget _packCard() {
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
          const Text(
            'الملعب / الحزمة',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          ..._packs.entries.map((e) {
            final selected = _category == e.key;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () {
                  setState(() {
                    _category = e.key;
                    // أساطير أوروبا: كل المستويات عشان العدد يكبر
                    if (e.key == 'legends' && _difficulty != 'all') {
                      _difficulty = 'all';
                    }
                  });
                  _persistAndRefresh();
                },
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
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
                    e.value,
                    style: TextStyle(
                      color: selected ? Usa94Colors.lime : Usa94Colors.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _levelCard() {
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
          const Text(
            'المستوى',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          ...difficultyLabels.entries.map((e) {
            final selected = _difficulty == e.key;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () {
                  setState(() => _difficulty = e.key);
                  _persistAndRefresh();
                },
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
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
                    e.value,
                    style: TextStyle(
                      color: selected ? Usa94Colors.lime : Usa94Colors.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _timeAndTargetCard() {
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
          const Text(
            'وقت الجولة',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [30, 45, 60, 90].map((s) {
              final selected = _seconds == s;
              return ChoiceChip(
                label: Text('$s ث'),
                selected: selected,
                onSelected: (_) {
                  setState(() => _seconds = s);
                  _persistAndRefresh();
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          const Text(
            'الفوز (تجاوز ١٠ = ١١ نقطة)',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [5, 7, 11].map((t) {
              final selected = _target == t;
              return ChoiceChip(
                label: Text(t == 11 ? 'أول من يتجاوز ١٠' : 'أول من يوصل $t'),
                selected: selected,
                onSelected: (_) {
                  setState(() => _target = t);
                  _persistAndRefresh();
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
