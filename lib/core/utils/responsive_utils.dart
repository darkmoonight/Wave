import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';

/// Breakpoint helpers and responsive sizing for adaptive layouts.
class ResponsiveUtils {
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;
  static const double desktopBreakpoint = 1440;

  /// Whether the current width is below the mobile breakpoint.
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < mobileBreakpoint;

  /// Whether the current width falls within the tablet range.
  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= mobileBreakpoint &&
      MediaQuery.of(context).size.width < tabletBreakpoint;

  /// Whether the current width is at or above the desktop layout threshold.
  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= tabletBreakpoint;

  /// Whether [NavigationRail] should replace the bottom [NavigationBar].
  static bool useNavigationRail(BuildContext context) =>
      MediaQuery.of(context).size.width >=
      AppConstants.navigationRailBreakpoint;

  /// Prefer centered dialogs for forms on tablet/desktop.
  static bool useDialogForForms(BuildContext context) => !isMobile(context);

  /// Returns screen-edge padding scaled to the current form factor.
  static double getResponsivePadding(BuildContext context) {
    if (isMobile(context)) return 10;
    if (isTablet(context)) return 16;
    return 24;
  }

  /// Scales [baseFontSize] up on larger screens.
  static double getResponsiveFontSize(
    BuildContext context,
    double baseFontSize,
  ) {
    if (isMobile(context)) return baseFontSize;
    if (isTablet(context)) return baseFontSize * 1.1;
    return baseFontSize * 1.2;
  }

  /// Caps content width on desktop; otherwise returns unbounded width.
  static double getMaxContentWidth(BuildContext context) {
    if (isDesktop(context)) return 1200;
    return double.infinity;
  }
}
