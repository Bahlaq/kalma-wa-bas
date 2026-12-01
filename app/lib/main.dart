import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/app_languages.dart';
import 'l10n/l10n.dart';
import 'party/party_models.dart';
import 'screens/games_hub_screen.dart';
import 'screens/home_screen.dart';
import 'screens/match_screen.dart';
import 'screens/party_play_screen.dart';
import 'screens/party_setup_screen.dart';
import 'screens/quiz_play_screen.dart';
import 'screens/quiz_setup_screen.dart';
import 'screens/setup_screen.dart';
import 'screens/whoami_play_screen.dart';
import 'screens/whoami_setup_screen.dart';
import 'state/app_nav_controller.dart';
import 'state/locale_controller.dart';
import 'state/match_controller.dart';
import 'state/party_controller.dart';
import 'state/quiz_controller.dart';
import 'state/whoami_controller.dart';
import 'theme/usa94_theme.dart';
import 'widgets/language_picker.dart';
import 'widgets/skeleton.dart';
import 'widgets/stadium_backdrop.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Show skeleton immediately while prefs / catalog warm up.
  runApp(const BootSkeleton());

  await L10n.preload();
  final localeCtrl = LocaleController();
  final matchCtrl = MatchController();
  final quizCtrl = QuizController();
  final partyCtrl = PartyController();
  final whoamiCtrl = WhoamiController();
  // Parallel local IO — no duplicate sequential awaits.
  await Future.wait([
    localeCtrl.init(),
    matchCtrl.init(),
    quizCtrl.init(),
    partyCtrl.init(),
    whoamiCtrl.init(),
  ]);
  final navCtrl = AppNavController();

  runApp(
    KalmaApp(
      matchController: matchCtrl,
      localeController: localeCtrl,
      navController: navCtrl,
      quizController: quizCtrl,
      partyController: partyCtrl,
      whoamiController: whoamiCtrl,
    ),
  );
}

class KalmaApp extends StatelessWidget {
  const KalmaApp({
    super.key,
    required this.matchController,
    required this.localeController,
    required this.navController,
    required this.quizController,
    required this.partyController,
    required this.whoamiController,
  });

  final MatchController matchController;
  final LocaleController localeController;
  final AppNavController navController;
  final QuizController quizController;
  final PartyController partyController;
  final WhoamiController whoamiController;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: matchController),
        ChangeNotifierProvider.value(value: localeController),
        ChangeNotifierProvider.value(value: navController),
        ChangeNotifierProvider.value(value: quizController),
        ChangeNotifierProvider.value(value: partyController),
        ChangeNotifierProvider.value(value: whoamiController),
      ],
      child: Consumer<LocaleController>(
        builder: (context, localeCtrl, _) {
          final lang = localeCtrl.language;
          return MaterialApp(
            title: 'Kalma Games',
            debugShowCheckedModeBanner: false,
            theme: buildUsa94Theme(),
            locale: localeCtrl.locale,
            supportedLocales: [
              for (final l in supportedAppLanguages) Locale(l.code),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) {
              return Directionality(
                textDirection:
                    lang.isRtl ? TextDirection.rtl : TextDirection.ltr,
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const RootShell(),
          );
        },
      ),
    );
  }
}

class RootShell extends StatelessWidget {
  const RootShell({super.key});

  @override
  Widget build(BuildContext context) {
    final section = context.watch<AppNavController>().section;
    return switch (section) {
      AppSection.hub => const GamesHubScreen(),
      AppSection.kalma => const KalmaShell(),
      AppSection.quiz => const QuizShell(),
      AppSection.party => const PartyShell(),
      AppSection.whoami => const WhoamiShell(),
    };
  }
}

class KalmaShell extends StatelessWidget {
  const KalmaShell({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<MatchController>();
    final l10n = context.l10n;
    final nav = context.read<AppNavController>();

    return Scaffold(
      backgroundColor: Usa94Colors.bg,
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.t('back'),
          onPressed: () {
            if (ctrl.view == AppView.match) {
              ctrl.goHome();
              return;
            }
            if (ctrl.view == AppView.setup) {
              ctrl.goHome();
              return;
            }
            nav.openHub();
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/icons/app_icon.png',
                width: 36,
                height: 36,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Usa94Colors.royal, Usa94Colors.red],
                    ),
                  ),
                  child: const Icon(Icons.sports_soccer, color: Colors.white, size: 20),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.t('gameKalmaName'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    l10n.t('gameKalmaBadge'),
                    style: const TextStyle(
                      fontSize: 9,
                      letterSpacing: 1.2,
                      color: Usa94Colors.muted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: const [
          LanguageButton(),
          SizedBox(width: 8),
        ],
      ),
      body: StadiumBackdrop(
        child: switch (ctrl.view) {
          AppView.home => const HomeScreen(),
          AppView.setup => const SetupScreen(),
          AppView.match => const MatchScreen(),
        },
      ),
    );
  }
}

class QuizShell extends StatelessWidget {
  const QuizShell({super.key});

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizController>();
    final l10n = context.l10n;
    final nav = context.read<AppNavController>();

    return Scaffold(
      backgroundColor: Usa94Colors.bg,
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.t('back'),
          onPressed: () {
            if (quiz.view == QuizView.play) {
              quiz.playAgain();
              return;
            }
            quiz.playAgain();
            nav.openHub();
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(
          l10n.t('quizName'),
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: const [
          LanguageButton(),
          SizedBox(width: 8),
        ],
      ),
      body: StadiumBackdrop(
        child: switch (quiz.view) {
          QuizView.setup => const QuizSetupScreen(),
          QuizView.play => const QuizPlayScreen(),
        },
      ),
    );
  }
}

class PartyShell extends StatelessWidget {
  const PartyShell({super.key});

  @override
  Widget build(BuildContext context) {
    final party = context.watch<PartyController>();
    final l10n = context.l10n;
    final nav = context.read<AppNavController>();
    return Scaffold(
      backgroundColor: Usa94Colors.bg,
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.t('back'),
          onPressed: () {
            if (party.view == PartyView.play) {
              party.leave();
              return;
            }
            party.leave();
            nav.openHub();
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(l10n.t(partyNameKey(party.kind)), style: const TextStyle(fontWeight: FontWeight.w900)),
        actions: const [LanguageButton(), SizedBox(width: 8)],
      ),
      body: StadiumBackdrop(
        child: switch (party.view) {
          PartyView.setup => const PartySetupScreen(),
          PartyView.play => const PartyPlayScreen(),
        },
      ),
    );
  }
}

class WhoamiShell extends StatelessWidget {
  const WhoamiShell({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<WhoamiController>();
    final l10n = context.l10n;
    final nav = context.read<AppNavController>();
    return Scaffold(
      backgroundColor: Usa94Colors.bg,
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.t('back'),
          onPressed: () {
            if (game.view == WhoamiView.play) {
              game.leave();
              return;
            }
            game.leave();
            nav.openHub();
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(l10n.t('whoName'), style: const TextStyle(fontWeight: FontWeight.w900)),
        actions: const [LanguageButton(), SizedBox(width: 8)],
      ),
      body: StadiumBackdrop(
        child: switch (game.view) {
          WhoamiView.setup => const WhoamiSetupScreen(),
          WhoamiView.play => const WhoamiPlayScreen(),
        },
      ),
    );
  }
}
