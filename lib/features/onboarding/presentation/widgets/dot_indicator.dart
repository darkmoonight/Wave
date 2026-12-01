import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';

/// Animated page indicator dot for onboarding carousels.
class DotIndicator extends StatelessWidget {
  const DotIndicator({
    super.key,
    this.isActive = false,
    this.isCompleted = false,
  });

  final bool isActive;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: AppConstants.longAnimation,
      curve: Curves.easeInOutCubic,
      height: 8,
      width: isActive ? 24 : 8,
      decoration: BoxDecoration(
        color: _getDotColor(colorScheme),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Color _getDotColor(ColorScheme colorScheme) {
    if (isActive) return colorScheme.primary;
    if (isCompleted) return colorScheme.primaryContainer;
    return colorScheme.surfaceContainerHighest;
  }
}
