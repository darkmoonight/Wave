import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

/// Theme-aware shimmer helpers (static only).
class MyShimmer {
  const MyShimmer._();

  /// Returns the mask color used by shimmer child widgets.
  ///
  /// Intentionally opaque white: it only acts as an alpha mask for the
  /// [Shimmer] gradient, which paints the visible (theme-aware) color.
  static Color shimmerMaskColor(BuildContext context) => Colors.white;

  /// Blends surface tones for shimmer base and highlight colors.
  static Color _surfaceTone(
    BuildContext context, {
    required double onSurfaceAlpha,
    double primaryAlpha = 0,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final background = Theme.of(context).cardColor;
    var tone = Color.alphaBlend(
      scheme.onSurface.withValues(alpha: onSurfaceAlpha),
      background,
    );
    if (primaryAlpha > 0) {
      tone = Color.alphaBlend(
        scheme.primary.withValues(alpha: primaryAlpha),
        tone,
      );
    }
    return tone;
  }

  /// Returns base and highlight colors for the shimmer gradient.
  static (Color base, Color highlight) shimmerGradientColors(
    BuildContext context,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return (
        _surfaceTone(context, onSurfaceAlpha: 0.05),
        _surfaceTone(context, onSurfaceAlpha: 0.10, primaryAlpha: 0.06),
      );
    }
    return (
      _surfaceTone(context, onSurfaceAlpha: 0.04),
      _surfaceTone(context, onSurfaceAlpha: 0.08, primaryAlpha: 0.05),
    );
  }

  /// Wraps [child] in a [Shimmer] with theme-appropriate colors.
  static Widget wrap(BuildContext context, Widget child) {
    final (base, highlight) = shimmerGradientColors(context);
    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: child,
    );
  }
}
