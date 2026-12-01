import 'package:flutter/material.dart';

import '../data/player_profiles.dart';
import '../theme/usa94_theme.dart';

/// Flag + country + club chips next to a player portrait.
class PlayerMetaBadge extends StatelessWidget {
  const PlayerMetaBadge({
    super.key,
    required this.playerId,
    this.tags = const [],
    this.compact = false,
  });

  final String playerId;
  final List<String> tags;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final profile = profileFor(playerId) ?? profileFromTags(tags);
    if (profile == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(profile.flagEmoji, style: TextStyle(fontSize: compact ? 22 : 28)),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                profile.countryName,
                style: TextStyle(
                  color: Usa94Colors.lime,
                  fontWeight: FontWeight.w800,
                  fontSize: compact ? 13 : 15,
                ),
              ),
            ),
          ],
        ),
        if (profile.clubs.isNotEmpty) ...[
          SizedBox(height: compact ? 8 : 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: profile.clubs
                .map(
                  (club) => Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 8 : 10,
                      vertical: compact ? 4 : 5,
                    ),
                    decoration: BoxDecoration(
                      color: Usa94Colors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Usa94Colors.line),
                    ),
                    child: Text(
                      club,
                      style: TextStyle(
                        color: Usa94Colors.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: compact ? 11 : 12,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ],
    );
  }
}
