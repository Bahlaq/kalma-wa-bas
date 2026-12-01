import 'package:flutter/material.dart';

import '../theme/usa94_theme.dart';

/// Lightweight shimmer placeholders while bootstrap / heavy screens load.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    super.key,
    this.height = 16,
    this.width,
    this.radius = 10,
  });

  final double height;
  final double? width;
  final double radius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = 0.35 + (_controller.value * 0.35);
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: Usa94Colors.surface.withValues(alpha: t),
            borderRadius: BorderRadius.circular(widget.radius),
            border: Border.all(color: Usa94Colors.line.withValues(alpha: 0.6)),
          ),
        );
      },
    );
  }
}

class BootSkeleton extends StatelessWidget {
  const BootSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildUsa94Theme(),
      home: Scaffold(
        backgroundColor: Usa94Colors.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: 120, height: 14),
                const SizedBox(height: 14),
                const SkeletonBox(width: 220, height: 34, radius: 12),
                const SizedBox(height: 10),
                const SkeletonBox(width: 280, height: 16),
                const SizedBox(height: 28),
                for (var i = 0; i < 4; i++) ...[
                  const SkeletonBox(height: 88, radius: 16),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
