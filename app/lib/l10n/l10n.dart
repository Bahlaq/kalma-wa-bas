import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../state/locale_controller.dart';

/// Central translations. New keys added to catalog.json are auto-filled
/// for every language by scripts/build_l10n_catalog.ps1 (EN fallback).
class L10n {
  L10n._(this._code, this._catalog);

  final String _code;
  final Map<String, Map<String, String>> _catalog;

  static Map<String, Map<String, String>>? _cached;

  static Future<void> preload() async {
    if (_cached != null) return;
    final raw = await rootBundle.loadString('assets/l10n/catalog.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    _cached = {
      for (final e in decoded.entries)
        e.key: {
          for (final loc in (e.value as Map<String, dynamic>).entries)
            loc.key: loc.value.toString(),
        },
    };
  }

  static L10n of(BuildContext context) {
    final code = context.watch<LocaleController>().code;
    assert(_cached != null, 'Call L10n.preload() before runApp');
    return L10n._(code, _cached!);
  }

  static L10n read(BuildContext context) {
    final code = context.read<LocaleController>().code;
    return L10n._(code, _cached!);
  }

  /// Lookup with `{name}` / `{n}` placeholders. Falls back: locale → en → key.
  String t(String key, [Map<String, String>? params]) {
    var value = _catalog[key]?[_code] ??
        _catalog[key]?['en'] ??
        _catalog[key]?['ar'] ??
        key;
    if (params != null) {
      for (final e in params.entries) {
        value = value.replaceAll('{${e.key}}', e.value);
      }
    }
    return value;
  }

  String call(String key, [Map<String, String>? params]) => t(key, params);

  // —— Convenience getters (optional sugar) ——
  String get appName => t('appName');
  String get language => t('language');
  String get chooseLanguage => t('chooseLanguage');
  String get home => t('home');
  String get ok => t('ok');
  String get letsPlay => t('letsPlay');
  String get newMatch => t('newMatch');
  String get end => t('end');
}

extension L10nX on BuildContext {
  L10n get l10n => L10n.of(this);
}
