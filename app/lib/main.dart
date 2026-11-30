import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'screens/match_screen.dart';
import 'screens/setup_screen.dart';
import 'state/match_controller.dart';
import 'theme/usa94_theme.dart';
import 'widgets/stadium_backdrop.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = MatchController();
  await controller.init();
  runApp(KalmaApp(controller: controller));
}

class KalmaApp extends StatelessWidget {
  const KalmaApp({super.key, required this.controller});

  final MatchController controller;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: controller,
      child: MaterialApp(
        title: 'كلمة وبس',
        debugShowCheckedModeBanner: false,
        theme: buildUsa94Theme(),
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const ShellScreen(),
      ),
    );
  }
}

class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<MatchController>();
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
                border: Border.all(color: Usa94Colors.lime.withValues(alpha: 0.4)),
              ),
              child: const Icon(
                Icons.sports_soccer,
                color: Usa94Colors.lime,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: 'كلمة '),
                      TextSpan(
                        text: 'وبس',
                        style: TextStyle(color: Usa94Colors.lime),
                      ),
                    ],
                  ),
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
                ),
                Text(
                  'PARTY FOOTBALL',
                  style: TextStyle(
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Usa94Colors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Usa94Colors.line),
                ),
                child: const Text(
                  'ملعب',
                  style: TextStyle(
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
