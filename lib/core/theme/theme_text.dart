import 'package:material_ui/material_ui.dart';
import 'package:wave/core/utils/responsive_utils.dart';

/// Shared text-style helpers for cards and player widgets.
class ThemeText {
  ThemeText._();

  /// Centered app-bar title.
  static TextStyle? appBarTitle(ThemeData theme) => theme.textTheme.titleMedium
      ?.copyWith(fontWeight: FontWeight.w600, fontSize: 18);

  /// Primary body text inside settings rows and dialogs.
  static TextStyle? settingsBody(
    BuildContext context, {
    double size = 15,
    FontWeight weight = FontWeight.w600,
    Color? color,
  }) => Theme.of(context).textTheme.bodyLarge?.copyWith(
    fontWeight: weight,
    color: color,
    fontSize: ResponsiveUtils.getResponsiveFontSize(context, size),
  );

  /// Secondary label text inside settings controls.
  static TextStyle? settingsLabel(
    BuildContext context, {
    double size = 13,
    Color? color,
  }) => Theme.of(context).textTheme.bodyMedium?.copyWith(
    fontWeight: FontWeight.w500,
    color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
    fontSize: ResponsiveUtils.getResponsiveFontSize(context, size),
  );

  /// Centered title for empty, error, and loading state views.
  static TextStyle? stateTitle(ThemeData theme) => theme.textTheme.titleMedium
      ?.copyWith(fontWeight: FontWeight.w600, fontSize: 18);
}
