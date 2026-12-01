import 'package:flutter/widgets.dart';

/// Top-level navigation: games hub vs a specific game module.
enum AppSection { hub, kalma, quiz, party, whoami }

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

  void openQuiz() {
    if (section == AppSection.quiz) return;
    section = AppSection.quiz;
    notifyListeners();
  }

  void openParty() {
    section = AppSection.party;
    notifyListeners();
  }

  void openWhoami() {
    section = AppSection.whoami;
    notifyListeners();
  }
}
