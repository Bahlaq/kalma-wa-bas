# Kalma Wa Bas — UI translations

`catalog.json` is the single source of truth.

## Languages
ar, en, es, fr, de, it, pt, tr, ru, zh, ja, ko, nl, pl

## Add a new string
1. Add the English (and Arabic) value in `scripts/build_l10n_catalog.ps1` under `$en` (and `$ov.ar`).
2. Optionally add overrides for other languages under `$ov.<code>`.
3. Run:
   ```
   powershell -ExecutionPolicy Bypass -File scripts/build_l10n_catalog.ps1
   powershell -ExecutionPolicy Bypass -File scripts/sync_l10n.ps1
   ```
4. Use `context.l10n.t('yourKey')` or `l10n.t('yourKey', {'name': x})` in the UI.

## Auto-fill rule
Any key missing a language is filled from **English** so new strings appear in every language immediately. Translate the EN placeholders when you can.

## Runtime fallback
`L10n.t` resolves: current locale → `en` → `ar` → key name.
