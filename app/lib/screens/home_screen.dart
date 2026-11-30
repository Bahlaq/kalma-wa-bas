import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../state/match_controller.dart';
import '../theme/usa94_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<MatchController>();
    final l10n = context.l10n;
    final active = ctrl.hasActiveMatch;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
      children: [
        Text(
          l10n.t('homeEyebrow'),
          style: const TextStyle(
            color: Usa94Colors.lime,
            fontWeight: FontWeight.w700,
            fontSize: 13,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 14),
        Text.rich(
          TextSpan(
            style: const TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w900,
              height: 1.35,
              color: Usa94Colors.ink,
            ),
            children: [
              TextSpan(text: l10n.t('homeTitle1')),
              TextSpan(
                text: l10n.t('homeTitle1Accent'),
                style: const TextStyle(color: Usa94Colors.lime),
              ),
              TextSpan(text: l10n.t('homeTitle2')),
              TextSpan(
                text: l10n.t('homeTitle2Accent'),
                style: const TextStyle(color: Usa94Colors.royal),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.t('homeBlurb'),
          style: const TextStyle(
            color: Usa94Colors.muted,
            height: 1.85,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 28),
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
            child: Text(active ? l10n.t('resumeMatch') : l10n.t('letsPlay')),
          ),
        ),
        if (active) ...[
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => ctrl.goSetup(fromExisting: true),
            child: Text(l10n.t('newMatch')),
          ),
          const SizedBox(height: 12),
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
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Usa94Colors.lime,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.t('savedMatch', {
                      't0': ctrl.match!.config.teams[0].name,
                      's0': '${ctrl.match!.scores[0]}',
                      's1': '${ctrl.match!.scores[1]}',
                      't1': ctrl.match!.config.teams[1].name,
                    }),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ] else
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              l10n.t('oneDevice'),
              style: const TextStyle(color: Usa94Colors.muted, height: 1.5),
            ),
          ),
        const SizedBox(height: 28),
        _howCard(l10n),
        const SizedBox(height: 20),
        OutlinedButton(
          onPressed: () => _showRules(context, l10n),
          child: Text(l10n.t('howPlay')),
        ),
      ],
    );
  }

  Widget _howCard(L10n l10n) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Usa94Colors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Usa94Colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.t('howQuick'),
            style: const TextStyle(
              color: Usa94Colors.lime,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(l10n.t('how1')),
          const SizedBox(height: 8),
          Text(l10n.t('how2')),
          const SizedBox(height: 8),
          Text(l10n.t('how3')),
          const SizedBox(height: 8),
          Text(l10n.t('how4')),
        ],
      ),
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
