import 'package:material_ui/material_ui.dart';
import 'package:wave/core/config/settings_catalog.dart';

/// One row in the color palette picker ([id] is stored in Isar settings).
class _PaletteEntry {
  const _PaletteEntry(this.id, this.seedArgb);

  final String id;
  final int seedArgb;
}

/// Built-in accent palettes when dynamic system colors are disabled.
class AppColorPalette {
  AppColorPalette._({required this.id, required this.seedColor});

  final String id;

  /// Tonal seed used to derive a full Material 3 color scheme.
  final Color seedColor;

  static const String defaultId = 'indigo';
  static const String _labelPrefix = 'colorPalette';

  static const List<_PaletteEntry> _catalog = [
    _PaletteEntry('purple', 0xFF6750A4),
    _PaletteEntry('violet', 0xFF7A449B),
    _PaletteEntry('indigo', 0xFF3F5289),
    _PaletteEntry('blue', 0xFF0061A4),
    _PaletteEntry('azure', 0xFF005FA6),
    _PaletteEntry('cyan', 0xFF006874),
    _PaletteEntry('teal', 0xFF006A6A),
    _PaletteEntry('green', 0xFF386A20),
    _PaletteEntry('emerald', 0xFF006E3C),
    _PaletteEntry('amber', 0xFF7D5700),
    _PaletteEntry('orange', 0xFF9A4600),
    _PaletteEntry('coral', 0xFFB44314),
    _PaletteEntry('red', 0xFFBA1A1A),
    _PaletteEntry('rose', 0xFF904A77),
    _PaletteEntry('pink', 0xFF984062),
    _PaletteEntry('slate', 0xFF5C6578),
    _PaletteEntry('charcoal', 0xFF49454F),
    _PaletteEntry('navy', 0xFF1E3A5F),
  ];

  static final Map<String, AppColorPalette> _byId = {
    for (final entry in _catalog)
      entry.id: AppColorPalette._(
        id: entry.id,
        seedColor: Color(entry.seedArgb),
      ),
  };

  /// Persisted palette ids shown in settings.
  static List<String> get choices => _catalog.map((entry) => entry.id).toList();

  /// Normalizes unknown stored values to [defaultId].
  static String resolve(String? id) =>
      SettingsCatalog.resolve(id, choices, defaultId);

  /// Localized label for settings UI.
  static String label(String id) =>
      SettingsCatalog.label(id, choices, defaultId, _labelPrefix);

  /// Returns the palette for [id], falling back to [defaultId].
  static AppColorPalette of(String? id) => _byId[resolve(id)]!;

  /// Preview swatch — primary/tertiary gradient.
  static Widget previewLeading(String id) {
    final scheme = of(id).lightScheme();
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, scheme.tertiary],
        ),
      ),
    );
  }

  ColorScheme lightScheme() =>
      ColorScheme.fromSeed(seedColor: seedColor, brightness: Brightness.light);

  ColorScheme darkScheme() =>
      ColorScheme.fromSeed(seedColor: seedColor, brightness: Brightness.dark);
}
