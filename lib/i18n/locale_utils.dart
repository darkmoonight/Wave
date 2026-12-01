import 'package:wave/i18n/strings.g.dart';

/// Parses a stored language code (e.g. `en_US`) into an [AppLocale].
AppLocale appLocaleFromLanguageCode(String? language) {
  if (language == null || language.isEmpty) return AppLocale.enUs;
  return AppLocaleUtils.parse(language.replaceAll('_', '-'));
}

/// Serializes [locale] to `language_COUNTRY`.
String languageCodeFromAppLocale(AppLocale locale) {
  final c = locale.countryCode;
  if (c == null || c.isEmpty) return locale.languageCode;
  return '${locale.languageCode}_${c.toUpperCase()}';
}

/// Applies slang locale.
Future<void> applyAppLocale(AppLocale appLocale) async {
  await LocaleSettings.setLocale(appLocale);
}
