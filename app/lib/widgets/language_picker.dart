import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_languages.dart';
import '../l10n/l10n.dart';
import '../state/locale_controller.dart';
import '../theme/usa94_theme.dart';

Future<void> showLanguagePicker(BuildContext context) async {
  final l10n = context.l10n;
  final localeCtrl = context.read<LocaleController>();

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Usa94Colors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Usa94Colors.line,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.chooseLanguage,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: supportedAppLanguages.length,
                itemBuilder: (_, i) {
                  final lang = supportedAppLanguages[i];
                  final selected = lang.code == localeCtrl.code;
                  return ListTile(
                    leading: Text(
                      selected ? '✓' : '○',
                      style: TextStyle(
                        color: selected ? Usa94Colors.lime : Usa94Colors.muted,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    title: Text(
                      lang.nativeName,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: selected ? Usa94Colors.lime : Usa94Colors.ink,
                      ),
                    ),
                    subtitle: Text(
                      lang.englishName,
                      style: const TextStyle(color: Usa94Colors.muted),
                    ),
                    onTap: () async {
                      await localeCtrl.setLanguage(lang.code);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}

class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final code = context.watch<LocaleController>().code.toUpperCase();
    return IconButton(
      tooltip: context.l10n.language,
      onPressed: () => showLanguagePicker(context),
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Usa94Colors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Usa94Colors.line),
        ),
        child: Text(
          code,
          style: const TextStyle(
            color: Usa94Colors.lime,
            fontWeight: FontWeight.w900,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
