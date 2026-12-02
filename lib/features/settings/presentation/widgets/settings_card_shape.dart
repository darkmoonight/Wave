import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';

/// Card shape and divider colors for grouped settings cards.
abstract final class SettingsCardShape {
  static ShapeBorder? cardShape({
    required bool amoledTheme,
    required ColorScheme colorScheme,
  }) {
    if (!amoledTheme) return null;

    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppConstants.borderRadiusXLarge),
      side: BorderSide(
        color: settingsDividerColor(colorScheme),
        width: AppConstants.borderWidthThin,
      ),
    );
  }

  static Color settingsDividerColor(ColorScheme colorScheme) =>
      colorScheme.outlineVariant.withValues(alpha: 0.3);
}
