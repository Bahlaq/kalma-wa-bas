import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/player_photos.dart';
import '../engine/models.dart';
import '../l10n/l10n.dart';
import '../platform/screen_secure.dart';
import '../theme/usa94_theme.dart';
import 'player_meta_badge.dart';
import 'player_portrait.dart';

class SecretCard extends StatefulWidget {
  const SecretCard({
    super.key,
    required this.player,
    required this.onHeld,
    required this.onReleased,
  });

  final Player player;
  final VoidCallback onHeld;
  final VoidCallback onReleased;

  @override
  State<SecretCard> createState() => _SecretCardState();
}

class _SecretCardState extends State<SecretCard> {
  bool _revealed = false;

  Future<void> _show() async {
    if (_revealed) return;
    HapticFeedback.mediumImpact();
    await ScreenSecure.setEnabled(true);
    setState(() => _revealed = true);
    widget.onHeld();
  }

  Future<void> _hide() async {
    if (!_revealed) return;
    setState(() => _revealed = false);
    widget.onReleased();
  }

  String _difficultyLabel(L10n l10n) {
    switch (widget.player.difficulty) {
      case 'easy':
        return l10n.t('levelEasy');
      case 'medium':
        return l10n.t('levelMedium');
      case 'hard':
        return l10n.t('levelHard');
      case 'custom':
        return l10n.t('customDifficulty');
      default:
        return widget.player.difficulty;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final photo = photoAssetFor(widget.player.id);

    return Listener(
      onPointerDown: (_) => _show(),
      onPointerUp: (_) => _hide(),
      onPointerCancel: (_) => _hide(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _revealed
                ? [Usa94Colors.paper, Usa94Colors.surface]
                : [Usa94Colors.blueDeep, Usa94Colors.royal],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _revealed ? Usa94Colors.lime : Usa94Colors.line,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            if (!_revealed) ...[
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Usa94Colors.bg.withValues(alpha: 0.35),
                  border: Border.all(
                    color: Usa94Colors.lime.withValues(alpha: 0.4),
                  ),
                ),
                child: const Icon(Icons.lock, color: Usa94Colors.lime, size: 34),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.t('playerHidden'),
                style: const TextStyle(
                  color: Usa94Colors.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.t('onePerTeamSees'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Usa94Colors.ink.withValues(alpha: 0.75),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: Usa94Colors.lime,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.visibility, color: Usa94Colors.bg),
                    const SizedBox(width: 8),
                    Text(
                      l10n.t('holdToReveal'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Usa94Colors.bg,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Text(
                l10n.t('secretYours'),
                style: const TextStyle(
                  color: Usa94Colors.lime,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              PlayerPortrait(
                assetPath: photo,
                name: widget.player.name,
                size: 176,
              ),
              const SizedBox(height: 14),
              Text(
                widget.player.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: Usa94Colors.ink,
                ),
              ),
              const SizedBox(height: 10),
              PlayerMetaBadge(
                playerId: widget.player.id,
                tags: widget.player.tags,
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: Usa94Colors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Usa94Colors.line),
                ),
                child: Text(
                  _difficultyLabel(l10n),
                  style: const TextStyle(
                    color: Usa94Colors.lime,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.t('releaseToHide'),
                style: const TextStyle(color: Usa94Colors.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
