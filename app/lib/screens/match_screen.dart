import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/player_photos.dart';
import '../engine/engine.dart' as E;
import '../engine/models.dart';
import '../l10n/l10n.dart';
import '../platform/screen_secure.dart';
import '../state/match_controller.dart';
import '../theme/usa94_theme.dart';
import '../widgets/match_notebook.dart';
import '../widgets/pass_phone_banner.dart';
import '../widgets/player_meta_badge.dart';
import '../widgets/player_portrait.dart';
import '../widgets/role_board.dart';
import '../widgets/scoreboard.dart';
import '../widgets/secret_card.dart';

class MatchScreen extends StatefulWidget {
  const MatchScreen({super.key});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  final _hintCtrl = TextEditingController();
  String? _hintError;

  /// After handoff card; before/during secret hold-to-reveal.
  bool _phoneReady = false;

  @override
  void initState() {
    super.initState();
    ScreenSecure.setEnabled(true);
  }

  @override
  void dispose() {
    ScreenSecure.setEnabled(false);
    _hintCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ctrl = context.watch<MatchController>();
    final match = ctrl.match;
    if (match == null) {
      return Center(child: Text(l10n.t('noMatch')));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
      children: [
        Row(
          children: [
            TextButton.icon(
              onPressed: ctrl.goHome,
              icon: const Icon(Icons.arrow_back),
              label: Text(l10n.t('home')),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Usa94Colors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Usa94Colors.line),
              ),
              child: Text(
                match.phase == 'finished'
                    ? l10n.t('result')
                    : l10n.t('roundN', {'n': '${match.current?.number ?? ''}'}),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Usa94Colors.lime,
                  fontSize: 12,
                ),
              ),
            ),
            TextButton(
              onPressed: () => _confirmEnd(context, ctrl),
              child: Text(l10n.t('end')),
            ),
          ],
        ),
        if (match.phase != 'finished') ...[
          Scoreboard(match: match),
          const SizedBox(height: 8),
          Text(
            l10n.t('winRule', {'n': '${match.config.target}'}),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Usa94Colors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
        ],
        switch (match.phase) {
          'reveal' => _reveal(match, ctrl),
          'ready' => _ready(match, ctrl),
          'playing' => _playing(match, ctrl),
          'result' => _result(match, ctrl),
          'finished' => _finished(match, ctrl),
          _ => const SizedBox.shrink(),
        },
      ],
    );
  }

  Widget _reveal(MatchState match, MatchController ctrl) {
    final l10n = context.l10n;
    final step = match.current!.revealStep;
    final clue = E.cluePerson(match, step);
    final guess = E.guessPerson(match, step);
    final team = match.config.teams[step];
    final seen = match.current!.seen[step];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _pill(
              l10n.t('seerPill', {
                'n': '1',
                'name': E.cluePerson(match, 0),
              }),
              step == 0,
              step > 0 || match.current!.seen[0],
            ),
            const SizedBox(width: 8),
            _pill(
              l10n.t('seerPill', {
                'n': '2',
                'name': E.cluePerson(match, 1),
              }),
              step == 1,
              match.current!.seen[1],
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Usa94Colors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Usa94Colors.line),
          ),
          child: Text(
            l10n.t('revealRolesHint', {
              'seer': clue,
              'guesser': guess,
              'team': team.name,
            }),
            style: const TextStyle(
              color: Usa94Colors.muted,
              height: 1.5,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (!_phoneReady)
          PassPhoneBanner(
            holderName: clue,
            teamName: team.name,
            guesserName: guess,
            stepLabel: l10n.t('revealStep', {'a': '${step + 1}', 'b': '2'}),
            onReady: () => setState(() => _phoneReady = true),
          )
        else ...[
          Text(
            l10n.t('holdToSee', {'name': clue}),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.t('holdHint', {'name': guess}),
            style: const TextStyle(color: Usa94Colors.muted, height: 1.6),
          ),
          const SizedBox(height: 16),
          SecretCard(
            key: ValueKey(match.current!.player.id),
            player: match.current!.player,
            onHeld: ctrl.markSeen,
            onReleased: () {},
          ),
          if (seen) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  setState(() => _phoneReady = false);
                  ctrl.acknowledge();
                },
                child: Text(
                  step == 0
                      ? l10n.t('nextPassPhone')
                      : l10n.t('nextRef'),
                ),
              ),
            ),
          ],
        ],
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _confirmReroll(context, ctrl),
          icon: const Icon(Icons.shuffle),
          label: Text(l10n.t('rerollPlayer')),
        ),
      ],
    );
  }

  Widget _pill(String label, bool active, bool done) {
    final bg = active
        ? Usa94Colors.royal
        : done
            ? Usa94Colors.surface
            : Usa94Colors.paper;
    final fg = active
        ? Usa94Colors.ink
        : done
            ? Usa94Colors.lime
            : Usa94Colors.muted;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? Usa94Colors.lime : Usa94Colors.line,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: fg,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _ready(MatchState match, MatchController ctrl) {
    final l10n = context.l10n;
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Usa94Colors.lime.withValues(alpha: 0.15),
            border: Border.all(color: Usa94Colors.lime.withValues(alpha: 0.45)),
          ),
          child: const Icon(Icons.check, color: Usa94Colors.lime, size: 34),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.t('secretShared'),
          style: const TextStyle(
            color: Usa94Colors.lime,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.t('refWhistle'),
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.t('readyBlurb'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Usa94Colors.muted, height: 1.6),
        ),
        const SizedBox(height: 18),
        RoleBoard(match: match, showTurnBadge: true),
        const SizedBox(height: 12),
        RoundMetaBar(match: match),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: ctrl.startRound,
            icon: const Icon(Icons.play_arrow),
            label: Text(l10n.t('startRound')),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.t('turnHelp'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Usa94Colors.muted, fontSize: 12, height: 1.5),
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => _confirmReroll(context, ctrl),
          child: Text(l10n.t('rerollPlayer')),
        ),
      ],
    );
  }

  Widget _playing(MatchState match, MatchController ctrl) {
    final l10n = context.l10n;
    final c = match.current!;
    final left = E.remaining(match);
    final timeLabel = left == null
        ? '∞'
        : () {
            final total = left.ceil();
            final m = total ~/ 60;
            final s = total % 60;
            return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
          }();
    final teamColor = c.turn == 0 ? Usa94Colors.royal : Usa94Colors.red;
    final rawError = _hintError;
    final hintError = rawError == null
        ? null
        : (rawError.startsWith('err') ? l10n.t(rawError) : rawError);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Usa94Colors.paper,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Usa94Colors.line),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: ctrl.togglePause,
                icon: Icon(c.paused ? Icons.play_arrow : Icons.pause),
              ),
              Expanded(
                child: Text(
                  c.paused ? l10n.t('paused') : l10n.t('timeRunning'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                timeLabel,
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: (left != null && left <= 15)
                      ? Usa94Colors.red
                      : Usa94Colors.lime,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (c.paused)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Usa94Colors.paper,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Usa94Colors.lime.withValues(alpha: 0.4)),
            ),
            child: Column(
              children: [
                Text(
                  l10n.t('takeBreath'),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: ctrl.togglePause,
                  child: Text(l10n.t('resumeRound')),
                ),
              ],
            ),
          )
        else ...[
          RoleBoard(match: match, showTurnBadge: true, compact: true),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Usa94Colors.paper,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: teamColor.withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.t('teamTurn', {'name': match.config.teams[c.turn].name}),
                  style: TextStyle(
                    color: c.turn == 0 ? Usa94Colors.lime : Usa94Colors.red,
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.t('currentTurnDetail', {
                    'clue': E.cluePerson(match, c.turn),
                    'guess': E.guessPerson(match, c.turn),
                  }),
                  style: const TextStyle(
                    color: Usa94Colors.muted,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.t('kalmaForbiddenShort'),
                  style: const TextStyle(color: Usa94Colors.red, fontWeight: FontWeight.w800, height: 1.4),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.t('saysOneWord', {'name': E.cluePerson(match, c.turn)}),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.t(
                    'guessesPlayer',
                    {'name': E.guessPerson(match, c.turn)},
                  ),
                  style: const TextStyle(color: Usa94Colors.muted),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _hintCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.t('hintField'),
                    errorText: hintError,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final err = ctrl.addHint(_hintCtrl.text);
                      setState(() {
                        _hintError = err;
                        if (err == null) _hintCtrl.clear();
                      });
                    },
                    icon: const Icon(Icons.swap_horiz),
                    label: Text(l10n.t('switchTurn')),
                  ),
                ),
              ],
            ),
          ),
          if (c.hints.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: c.hints
                  .map(
                    (h) => Chip(
                      label: Text(h.word.isEmpty ? '—' : h.word),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            l10n.t('whoGuessed'),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Usa94Colors.royal,
                foregroundColor: Usa94Colors.ink,
              ),
              onPressed: () => ctrl.award(0),
              child: Text(
                l10n.t('pointForGuesser', {
                  'team': match.config.teams[0].name,
                  'name': E.guessPerson(match, 0),
                }),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Usa94Colors.red,
                foregroundColor: Usa94Colors.ink,
              ),
              onPressed: () => ctrl.award(1),
              child: Text(
                l10n.t('pointForGuesser', {
                  'team': match.config.teams[1].name,
                  'name': E.guessPerson(match, 1),
                }),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => _confirmSkip(context, ctrl),
            child: Text(l10n.t('skipRound')),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => _confirmForbidden(context, ctrl, match),
            child: Text(l10n.t('kalmaForbidden')),
          ),
        ],
      ],
    );
  }

  Widget _result(MatchState match, MatchController ctrl) {
    final l10n = context.l10n;
    final outcome = match.current!.outcome!;
    final won = outcome.winner != null;
    final photo = photoAssetFor(match.current!.player.id);
    final difficulty = switch (match.current!.player.difficulty) {
      'easy' => l10n.t('levelEasy'),
      'medium' => l10n.t('levelMedium'),
      'hard' => l10n.t('levelHard'),
      _ => l10n.t('customDifficulty'),
    };
    final targetHit = E.matchWinner(match) != -1;
    final forbidden = outcome.reason == 'forbidden';

    return Column(
      children: [
        Icon(
          won ? Icons.emoji_events : Icons.timer,
          size: 48,
          color: won ? Usa94Colors.lime : Usa94Colors.muted,
        ),
        const SizedBox(height: 10),
        Text(
          targetHit
              ? l10n.t('matchOverPast10')
              : forbidden
                  ? l10n.t('kalmaForbidden')
                  : won
                      ? l10n.t('sayGoal')
                      : outcome.reason == 'timeout'
                          ? l10n.t('timeUp')
                          : l10n.t('noPointsRound'),
          style: const TextStyle(
            color: Usa94Colors.lime,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          won
              ? l10n.t('pointFor', {
                  'name': match.config.teams[outcome.winner!].name,
                })
              : outcome.reason == 'timeout'
                  ? l10n.t('nextRoundWhistle')
                  : l10n.t('changePlayer'),
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
          textAlign: TextAlign.center,
        ),
        if (won && !forbidden) ...[
          const SizedBox(height: 8),
          Text(
            l10n.t('notebookAnswered', {
              'name': E.guessPerson(match, outcome.winner!),
            }),
            style: TextStyle(
              color: outcome.winner == 0 ? Usa94Colors.royal : Usa94Colors.red,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Usa94Colors.paper,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Usa94Colors.line),
          ),
          child: Column(
            children: [
              Text(l10n.t('thePlayerWas')),
              const SizedBox(height: 12),
              PlayerPortrait(
                assetPath: photo,
                name: match.current!.player.name,
                size: 140,
              ),
              const SizedBox(height: 12),
              Text(
                match.current!.player.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              PlayerMetaBadge(
                playerId: match.current!.player.id,
                tags: match.current!.player.tags,
                compact: true,
              ),
              const SizedBox(height: 8),
              Text(
                difficulty,
                style: const TextStyle(color: Usa94Colors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              setState(() => _phoneReady = false);
              ctrl.continueMatch();
            },
            child: Text(
              targetHit ? l10n.t('showChampions') : l10n.t('nextPlayerRound'),
            ),
          ),
        ),
        if (won)
          TextButton(
            onPressed: ctrl.undoResult,
            child: Text(l10n.t('undoPoint')),
          ),
      ],
    );
  }

  Widget _finished(MatchState match, MatchController ctrl) {
    final l10n = context.l10n;
    final scores = match.scores;
    final tie = scores[0] == scores[1];
    final winner = tie ? null : (scores[0] > scores[1] ? 0 : 1);
    final title = tie
        ? l10n.t('tieRematch')
        : match.endReason == 'target'
            ? l10n.t('teamWonPast10', {
                'name': match.config.teams[winner!].name,
              })
            : l10n.t('teamLeading', {
                'name': match.config.teams[winner!].name,
              });

    return Column(
      children: [
        const Icon(Icons.emoji_events, size: 64, color: Usa94Colors.lime),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 16),
        Text(
          '${scores[0]}  —  ${scores[1]}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w900,
            color: Usa94Colors.lime,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${match.config.teams[0].name}  ·  ${match.config.teams[1].name}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Usa94Colors.muted,
          ),
        ),
        const SizedBox(height: 16),
        MatchStatsStrip(match: match),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              ctrl.clearFinishedAndHome();
              ctrl.goSetup();
            },
            icon: const Icon(Icons.refresh),
            label: Text(l10n.t('playAgain')),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () {
            ctrl.clearFinishedAndHome();
            ctrl.goSetup(fromExisting: true);
          },
          child: Text(l10n.t('changeSettings')),
        ),
        const SizedBox(height: 18),
        MatchNotebook(match: match),
        const SizedBox(height: 12),
        TextButton(
          onPressed: ctrl.clearFinishedAndHome,
          child: Text(l10n.t('home')),
        ),
      ],
    );
  }

  void _confirmReroll(BuildContext context, MatchController ctrl) {
    final l10n = L10n.read(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.t('rerollConfirmTitle')),
        content: Text(l10n.t('rerollConfirmBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.t('keepPlaying')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              final err = ctrl.rerollPlayer();
              setState(() => _phoneReady = false);
              if (err != null && context.mounted) {
                final msg = err.startsWith('err') ? l10n.t(err) : err;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(msg)),
                );
              }
            },
            child: Text(l10n.t('rerollPlayer')),
          ),
        ],
      ),
    );
  }

  void _confirmForbidden(BuildContext context, MatchController ctrl, MatchState match) {
    final l10n = L10n.read(context);
    final other = match.config.teams[1 - match.current!.turn].name;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.t('kalmaForbiddenTitle')),
        content: Text(l10n.t('kalmaForbiddenBody', {'name': other})),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.t('keepPlaying'))),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ctrl.forbiddenWord();
            },
            child: Text(l10n.t('kalmaForbidden')),
          ),
        ],
      ),
    );
  }

  void _confirmSkip(BuildContext context, MatchController ctrl) {
    final l10n = L10n.read(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.t('skipConfirmTitle')),
        content: Text(l10n.t('skipConfirmBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.t('keepPlaying')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ctrl.skipRound();
            },
            child: Text(l10n.t('skipRoundShort')),
          ),
        ],
      ),
    );
  }

  void _confirmEnd(BuildContext context, MatchController ctrl) {
    final l10n = L10n.read(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.t('endConfirmTitle')),
        content: Text(l10n.t('endConfirmBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.t('keepPlaying')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ctrl.endMatch();
            },
            child: Text(l10n.t('end')),
          ),
        ],
      ),
    );
  }
}
