import 'package:flutter/material.dart';

import '../theme/usa94_theme.dart';

/// Decodes portraits at display size only (faster + less RAM).
/// Blocks system long-press "save image" gestures.
class PlayerPortrait extends StatelessWidget {
  const PlayerPortrait({
    super.key,
    this.assetPath,
    this.name = '',
    this.size = 180,
    this.borderRadius = 16,
  });

  final String? assetPath;
  final String name;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final px = (size * dpr).round().clamp(64, 512);
    final radius = BorderRadius.circular(borderRadius);

    return GestureDetector(
      onLongPress: () {},
      behavior: HitTestBehavior.opaque,
      child: ClipRRect(
        borderRadius: radius,
        child: ColoredBox(
          color: Usa94Colors.surface,
          child: assetPath == null
              ? _fallback()
              : Image.asset(
                  assetPath!,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                  gaplessPlayback: true,
                  cacheWidth: px,
                  cacheHeight: px,
                  excludeFromSemantics: true,
                  errorBuilder: (_, __, ___) => _fallback(),
                ),
        ),
      ),
    );
  }

  Widget _fallback() {
    final trimmed = name.trim();
    final letter = trimmed.isEmpty ? '?' : String.fromCharCode(trimmed.runes.first);
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Usa94Colors.royal, Usa94Colors.blueDeep, Usa94Colors.red],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.sports_soccer,
              size: size * 0.42,
              color: Colors.white.withValues(alpha: 0.18),
            ),
            Text(
              letter,
              style: TextStyle(
                color: Usa94Colors.ink,
                fontWeight: FontWeight.w900,
                fontSize: size * 0.34,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
