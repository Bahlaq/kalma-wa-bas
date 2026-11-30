import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/app_languages.dart';
import 'l10n/l10n.dart';
import 'screens/home_screen.dart';
import 'screens/match_screen.dart';
import 'screens/setup_screen.dart';
import 'state/locale_controller.dart';
import 'state/match_controller.dart';
import 'theme/usa94_theme.dart';
import 'widgets/language_picker.dart';
import 'widgets/stadium_backdrop.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await L10n.preload();
  final localeCtrl = LocaleController();
  await localeCtrl.init();
  final controller = MatchController();
  await controller.init();
  runApp(KalmaApp(controller: controller, localeController: localeCtrl));
}

class KalmaApp extends StatelessWidget {
  const KalmaApp({
    super.key,
    required this.controller,
    required this.localeController,
  });

  final MatchController controller;
  final LocaleController localeController;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: controller),
        ChangeNotifierProvider.value(value: localeController),
      ],
      child: Consumer<LocaleController>(
        builder: (context, localeCtrl, _) {
          final lang = localeCtrl.language;
          return MaterialApp(
            title: 'Kalma Wa Bas',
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
                textDirection: lang.isRtl
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const ShellScreen(),
          );
        },
      ),
    );
  }
}

class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<MatchController>();
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: Usa94Colors.bg,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  colors: [Usa94Colors.royal, Usa94Colors.blueDeep],
                ),
                border: Border.all(
                  color: Usa94Colors.lime.withValues(alpha: 0.4),
                ),
              ),
              child: const Icon(
                Icons.sports_soccer,
                color: Usa94Colors.lime,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${l10n.t('appNameWord1')} '),
                      TextSpan(
                        text: l10n.t('appNameWord2'),
                        style: const TextStyle(color: Usa94Colors.lime),
                      ),
                    ],
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                  ),
                ),
                Text(
                  l10n.t('tagline'),
                  style: const TextStyle(
                    fontSize: 9,
                    letterSpacing: 1.4,
                    color: Usa94Colors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          const LanguageButton(),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Usa94Colors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Usa94Colors.line),
                ),
                child: Text(
                  l10n.t('pitch'),
                  style: const TextStyle(
                    color: Usa94Colors.lime,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: Container(
            height: 2,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Usa94Colors.lime,
                  Usa94Colors.royal,
                  Usa94Colors.lime,
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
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
