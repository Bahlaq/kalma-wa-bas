import 'package:flutter/material.dart';

import '../theme/usa94_theme.dart';

/// Decodes portraits at display size only (faster + less RAM).
/// Blocks system long-press "save image" gestures.
class PlayerPortrait extends StatelessWidget {
  const PlayerPortrait({
    super.key,
    required this.assetPath,
    this.size = 180,
    this.borderRadius = 16,
  });

  final String assetPath;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final px = (size * dpr).round().clamp(64, 512);

    return GestureDetector(
      onLongPress: () {},
      behavior: HitTestBehavior.opaque,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: ColoredBox(
          color: Usa94Colors.surface,
          child: Image.asset(
            assetPath,
            width: size,
            height: size,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
            cacheWidth: px,
            cacheHeight: px,
            excludeFromSemantics: true,
            errorBuilder: (_, __, ___) => SizedBox(
              width: size,
              height: size,
              child: const Icon(
                Icons.sports_soccer,
                color: Usa94Colors.muted,
                size: 48,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
