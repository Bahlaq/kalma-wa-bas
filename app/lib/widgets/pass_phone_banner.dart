import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/usa94_theme.dart';

class PassPhoneBanner extends StatelessWidget {
  const PassPhoneBanner({
    super.key,
    required this.holderName,
    required this.teamName,
    required this.guesserName,
    required this.stepLabel,
    required this.onReady,
  });

  final String holderName;
  final String teamName;
  final String guesserName;
  final String stepLabel;
  final VoidCallback onReady;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Usa94Colors.blueDeep, Usa94Colors.royal, Color(0xFF0C5A38)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Usa94Colors.lime.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Usa94Colors.bg.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              stepLabel,
              style: const TextStyle(
                color: Usa94Colors.lime,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Usa94Colors.bg.withValues(alpha: 0.3),
              border:
                  Border.all(color: Usa94Colors.lime.withValues(alpha: 0.5)),
            ),
            child: const Icon(
              Icons.phone_android,
              color: Usa94Colors.lime,
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.t('passPhoneTo'),
            style: TextStyle(
              color: Usa94Colors.ink.withValues(alpha: 0.75),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            holderName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Usa94Colors.ink,
              fontSize: 36,
              fontWeight: FontWeight.w900,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.t('fromTeam', {'name': teamName}),
            style: const TextStyle(
              color: Usa94Colors.lime,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.t('lookAway', {'name': guesserName}),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Usa94Colors.ink.withValues(alpha: 0.7),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onReady,
              child: Text(
                l10n.t('phoneWith', {'name': holderName}),
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
