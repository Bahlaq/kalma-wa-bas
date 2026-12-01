import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../party/party_models.dart';
import '../state/app_nav_controller.dart';
import '../state/match_controller.dart';
import '../state/party_controller.dart';
import '../state/whoami_controller.dart';
import '../theme/usa94_theme.dart';
import '../widgets/language_picker.dart';

class GamesHubScreen extends StatelessWidget {
  const GamesHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final match = context.watch<MatchController>();

    return Scaffold(
      backgroundColor: Usa94Colors.bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'assets/icons/app_icon.png',
                        width: 54,
                        height: 54,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 54,
                          height: 54,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Usa94Colors.royal, Usa94Colors.red],
                            ),
                          ),
                          child: const Icon(Icons.sports_soccer, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.t('hubEyebrow'),
                            style: const TextStyle(
                              color: Usa94Colors.lime,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.t('hubTitle'),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.t('hubSubtitle'),
                            style: const TextStyle(
                              color: Usa94Colors.muted,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const LanguageButton(),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Text(
                  l10n.t('hubGames'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _GameTile(
                    title: l10n.t('gameKalmaName'),
                    subtitle: l10n.t('gameKalmaBlurb'),
                    badge: l10n.t('gameKalmaBadge'),
                    icon: Icons.sports_soccer,
                    accent: Usa94Colors.royal,
                    status: match.hasActiveMatch
                        ? l10n.t('hubSavedActive')
                        : (match.hasLastFinishedMatch
                            ? l10n.t('hubLastResult')
                            : null),
                    onTap: () => context.read<AppNavController>().openKalma(),
                  ),
                  const SizedBox(height: 12),
                  _GameTile(
                    title: l10n.t('quizName'),
                    subtitle: l10n.t('quizBlurb'),
                    badge: l10n.t('quizBadge'),
                    icon: Icons.quiz_outlined,
                    accent: const Color(0xFF1E4DB7),
                    onTap: () => context.read<AppNavController>().openQuiz(),
                  ),
                  const SizedBox(height: 12),
                  _hubGame(
                    context,
                    l10n,
                    kind: PartyKind.tf,
                    icon: Icons.rule,
                    accent: const Color(0xFF0E7A4C),
                  ),
                  const SizedBox(height: 12),
                  _hubGame(
                    context,
                    l10n,
                    kind: PartyKind.speed,
                    icon: Icons.flash_on,
                    accent: const Color(0xFFB45309),
                  ),
                  const SizedBox(height: 12),
                  _hubGame(
                    context,
                    l10n,
                    kind: PartyKind.link,
                    icon: Icons.hub_outlined,
                    accent: const Color(0xFF1E4DB7),
                  ),
                  const SizedBox(height: 12),
                  _hubGame(
                    context,
                    l10n,
                    kind: PartyKind.career,
                    icon: Icons.route,
                    accent: const Color(0xFF7C3AED),
                  ),
                  const SizedBox(height: 12),
                  _GameTile(
                    title: l10n.t('whoName'),
                    subtitle: l10n.t('whoBlurb'),
                    badge: l10n.t('whoBadge'),
                    icon: Icons.person_search,
                    accent: const Color(0xFF9F1239),
                    onTap: () {
                      context.read<WhoamiController>().enter();
                      context.read<AppNavController>().openWhoami();
                    },
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _hubGame(
  BuildContext context,
  L10n l10n, {
  required PartyKind kind,
  required IconData icon,
  required Color accent,
}) {
  final prefix = switch (kind) {
    PartyKind.tf => 'tf',
    PartyKind.speed => 'speed',
    PartyKind.link => 'link',
    PartyKind.career => 'career',
  };
  return _GameTile(
    title: l10n.t('${prefix}Name'),
    subtitle: l10n.t('${prefix}Blurb'),
    badge: l10n.t('${prefix}Badge'),
    icon: icon,
    accent: accent,
    onTap: () {
      context.read<PartyController>().enter(kind);
      context.read<AppNavController>().openParty();
    },
  );
}

class _GameTile extends StatelessWidget {
  const _GameTile({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.accent,
    required this.onTap,
    this.status,
    this.enabled = true,
  });

  final String title;
  final String subtitle;
  final String badge;
  final IconData icon;
  final Color accent;
  final String? status;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: enabled
                  ? [const Color(0xFF123D2E), Usa94Colors.paper]
                  : [Usa94Colors.paper, Usa94Colors.surface],
            ),
            border: Border.all(
              color: enabled
                  ? Usa94Colors.lime.withValues(alpha: 0.35)
                  : Usa94Colors.line,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: accent.withValues(alpha: 0.25),
                    border: Border.all(color: accent.withValues(alpha: 0.5)),
                  ),
                  child: Icon(icon, color: enabled ? Usa94Colors.lime : Usa94Colors.muted, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                                color: enabled ? Usa94Colors.ink : Usa94Colors.muted,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Usa94Colors.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Usa94Colors.line),
                            ),
                            child: Text(
                              badge,
                              style: TextStyle(
                                color: enabled ? Usa94Colors.lime : Usa94Colors.muted,
                                fontWeight: FontWeight.w800,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Usa94Colors.muted,
                          height: 1.45,
                          fontSize: 13,
                        ),
                      ),
                      if (status != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          status!,
                          style: const TextStyle(
                            color: Usa94Colors.lime,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (enabled)
                  const Icon(Icons.arrow_forward, color: Usa94Colors.lime),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
