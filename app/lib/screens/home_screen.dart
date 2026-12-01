import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../state/match_controller.dart';
import '../theme/usa94_theme.dart';
import '../widgets/saved_match_card.dart';

/// Kalma Wa Bas lobby — sporty poster vibe, then play / resume.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<MatchController>();
    final l10n = context.l10n;
    final active = ctrl.hasActiveMatch;
    final finished = ctrl.hasLastFinishedMatch;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      children: [
        if (ctrl.hasAnySavedMatch) ...[
          SavedMatchCard(
            match: ctrl.match!,
            onContinue: active ? ctrl.resumeMatch : null,
            onViewResult: finished ? ctrl.viewLastResult : null,
            onNewMatch: () => ctrl.goSetup(fromExisting: true),
          ),
          const SizedBox(height: 14),
        ],
        _HeroPoster(l10n: l10n),
        const SizedBox(height: 14),
        _MarqueeRibbon(l10n: l10n),
        const SizedBox(height: 18),
        Text(
          l10n.t('lobbyRulesTitle'),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.t('lobbyRulesSubtitle'),
          style: const TextStyle(color: Usa94Colors.muted, height: 1.5),
        ),
        const SizedBox(height: 14),
        _RuleStep(
          index: '01',
          title: l10n.t('lobbyRule1Title'),
          body: l10n.t('lobbyRule1Body'),
          icon: Icons.groups,
        ),
        const SizedBox(height: 10),
        _RuleStep(
          index: '02',
          title: l10n.t('lobbyRule2Title'),
          body: l10n.t('lobbyRule2Body'),
          icon: Icons.visibility,
        ),
        const SizedBox(height: 10),
        _RuleStep(
          index: '03',
          title: l10n.t('lobbyRule3Title'),
          body: l10n.t('lobbyRule3Body'),
          icon: Icons.sports_score,
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 54,
          child: ElevatedButton(
            onPressed: () {
              if (active) {
                ctrl.resumeMatch();
              } else {
                ctrl.goSetup();
              }
            },
            child: Text(
              active ? l10n.t('resumeMatch') : l10n.t('letsPlay'),
            ),
          ),
        ),
        if (active) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => ctrl.goSetup(fromExisting: true),
            child: Text(l10n.t('newMatch')),
          ),
        ],
        if (finished) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: ctrl.discardSavedMatch,
            child: Text(l10n.t('clearLastMatch')),
          ),
        ],
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => _showRules(context, l10n),
          child: Text(l10n.t('howPlay')),
        ),
      ],
    );
  }

  void _showRules(BuildContext context, L10n l10n) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.t('rulesTitle')),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.t('rules1')),
              const SizedBox(height: 10),
              Text(l10n.t('rules2')),
              const SizedBox(height: 10),
              Text(l10n.t('rules3')),
              const SizedBox(height: 10),
              Text(l10n.t('kalmaRule3')),
              const SizedBox(height: 10),
              Text(l10n.t('kalmaRule4')),
              const SizedBox(height: 10),
              Text(l10n.t('kalmaRule5')),
              const SizedBox(height: 10),
              Text(l10n.t('rules4')),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.t('ok')),
          ),
        ],
      ),
    );
  }
}

class _HeroPoster extends StatelessWidget {
  const _HeroPoster({required this.l10n});

  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 280,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0B2A6B),
            Color(0xFF123D8C),
            Color(0xFF8B1E2D),
          ],
        ),
        border: Border.all(color: Usa94Colors.lime.withValues(alpha: 0.25)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: 18,
            left: 18,
            child: Text(
              l10n.t('heroEdition'),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                fontSize: 12,
              ),
            ),
          ),
          Positioned(
            top: 40,
            left: 18,
            child: Text(
              '1994',
              style: TextStyle(
                color: const Color(0xFFFFD54F).withValues(alpha: 0.9),
                fontWeight: FontWeight.w900,
                fontSize: 42,
                height: 1,
              ),
            ),
          ),
          // Jersey card
          Align(
            alignment: const Alignment(0.15, -0.05),
            child: Transform.rotate(
              angle: -0.08,
              child: Container(
                width: 168,
                height: 200,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      l10n.t('secretCardLabel'),
                      style: const TextStyle(
                        color: Color(0xFF0B2A6B),
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1E4DB7), Color(0xFFC62828)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            '?',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 72,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.t('whoIsPlayer'),
                      style: const TextStyle(
                        color: Color(0xFF0B2A6B),
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      l10n.t('oneWordOneGoal'),
                      style: const TextStyle(
                        color: Color(0xFF8B1E2D),
                        fontWeight: FontWeight.w800,
                        fontSize: 10,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 22,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD54F),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                l10n.t('admitBadge'),
                style: const TextStyle(
                  color: Color(0xFF1A1A1A),
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            bottom: 18,
            child: Text(
              l10n.t('summerOfFootball'),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontWeight: FontWeight.w700,
                fontSize: 11,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MarqueeRibbon extends StatelessWidget {
  const _MarqueeRibbon({required this.l10n});

  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    final items = [
      l10n.t('ribbonOneWord'),
      l10n.t('ribbonOneGoal'),
      l10n.t('ribbonTwoTeams'),
      l10n.t('ribbonParty'),
    ];
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFC62828),
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: items.length * 3,
        separatorBuilder: (_, __) => const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Icon(Icons.star, color: Color(0xFFFFD54F), size: 14),
        ),
        itemBuilder: (_, i) => Center(
          child: Text(
            items[i % items.length],
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 13,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ),
    );
  }
}

class _RuleStep extends StatelessWidget {
  const _RuleStep({
    required this.index,
    required this.title,
    required this.body,
    required this.icon,
  });

  final String index;
  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Usa94Colors.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Usa94Colors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Usa94Colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Usa94Colors.line),
            ),
            child: Icon(icon, color: Usa94Colors.lime, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$index  $title',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    color: Usa94Colors.muted,
                    height: 1.45,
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
