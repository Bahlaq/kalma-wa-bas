import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_languages.dart';

class LocaleController extends ChangeNotifier {
  static const _key = 'kalma-locale';

  String _code = 'ar';

  String get code => _code;

  AppLanguage get language => languageByCode(_code);

  Locale get locale => Locale(_code);

  TextDirection get textDirection =>
      language.isRtl ? TextDirection.rtl : TextDirection.ltr;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null &&
        supportedAppLanguages.any((l) => l.code == saved)) {
      _code = saved;
    }
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (!supportedAppLanguages.any((l) => l.code == code)) return;
    if (_code == code) return;
    _code = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
    notifyListeners();
  }
}
