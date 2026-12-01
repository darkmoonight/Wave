import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/config/settings_catalog.dart';

typedef _GoogleTextThemeBuilder = TextTheme Function([TextTheme?]);

/// One row in the app font picker ([id] is stored in Isar settings).
class _FontEntry {
  const _FontEntry.google(this.id, this._googleTextTheme) : _system = false;

  const _FontEntry.system(this.id) : _googleTextTheme = null, _system = true;

  final String id;
  final _GoogleTextThemeBuilder? _googleTextTheme;
  final bool _system;

  TextTheme apply(TextTheme base) {
    if (_system) {
      return base.apply(fontFamily: AppFont.platformFontFamily());
    }
    return _googleTextTheme!(base);
  }
}

/// Built-in app font choices (Google Fonts or platform default).
class AppFont {
  AppFont._();

  static const String ubuntu = 'ubuntu';
  static const String system = 'system';
  static const String defaultId = ubuntu;
  static const String _labelPrefix = 'font';

  static final List<_FontEntry> _catalog = [
    const _FontEntry.google(ubuntu, GoogleFonts.ubuntuTextTheme),
    const _FontEntry.system(system),
    const _FontEntry.google('dmSans', GoogleFonts.dmSansTextTheme),
    const _FontEntry.google('figtree', GoogleFonts.figtreeTextTheme),
    const _FontEntry.google('inter', GoogleFonts.interTextTheme),
    const _FontEntry.google('manrope', GoogleFonts.manropeTextTheme),
    const _FontEntry.google('montserrat', GoogleFonts.montserratTextTheme),
    const _FontEntry.google('nunito', GoogleFonts.nunitoTextTheme),
    const _FontEntry.google('outfit', GoogleFonts.outfitTextTheme),
    const _FontEntry.google('poppins', GoogleFonts.poppinsTextTheme),
    const _FontEntry.google('raleway', GoogleFonts.ralewayTextTheme),
    const _FontEntry.google('rubik', GoogleFonts.rubikTextTheme),
    const _FontEntry.google('spaceGrotesk', GoogleFonts.spaceGroteskTextTheme),
  ];

  static final Map<String, _FontEntry> _byId = {
    for (final entry in _catalog) entry.id: entry,
  };

  static List<String> get choices => _catalog.map((entry) => entry.id).toList();

  static String resolve(String? id) =>
      SettingsCatalog.resolve(id, choices, defaultId);

  static String label(String id) =>
      SettingsCatalog.label(id, choices, defaultId, _labelPrefix);

  static TextTheme textTheme(String? id, TextTheme baseTheme) =>
      _byId[resolve(id)]!.apply(baseTheme);

  @visibleForTesting
  static String platformFontFamily({String? engineFamily}) {
    final resolved = engineFamily ?? _engineSystemFontFamily;
    if (resolved != null && resolved.isNotEmpty) return resolved;

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'sans-serif',
      TargetPlatform.iOS => '.AppleSystemUIFont',
      TargetPlatform.macOS => '.AppleSystemUIFont',
      TargetPlatform.windows => 'Segoe UI',
      TargetPlatform.linux => 'Roboto',
      _ => 'Roboto',
    };
  }

  static String? get _engineSystemFontFamily =>
      WidgetsBinding.instance.platformDispatcher.systemFontFamily;
}
