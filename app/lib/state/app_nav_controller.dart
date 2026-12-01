import 'package:flutter/widgets.dart';

/// Top-level navigation: games hub vs a specific game module.
enum AppSection { hub, kalma }

class AppNavController extends ChangeNotifier {
  AppSection section = AppSection.hub;

  void openHub() {
    if (section == AppSection.hub) return;
    section = AppSection.hub;
    notifyListeners();
  }

  void openKalma() {
    if (section == AppSection.kalma) return;
    section = AppSection.kalma;
    notifyListeners();
  }
}
