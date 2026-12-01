import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/utils/responsive_utils.dart';

/// Animated empty-state placeholder with optional action button.
class ListEmpty extends StatefulWidget {
  const ListEmpty({
    super.key,
    required this.text,
    this.subtitle,
    this.icon = IconsaxPlusLinear.music_library_2,
    this.iconColor,
    this.actionText,
    this.onAction,
  });

  final String text;
  final String? subtitle;
  final IconData icon;
  final Color? iconColor;
  final String? actionText;
  final VoidCallback? onAction;

  @override
  State<ListEmpty> createState() => _ListEmptyState();
}

class _ListEmptyState extends State<ListEmpty>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppConstants.emptyStateAnimation,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.65, curve: Curves.easeOutCubic),
          ),
        );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = ResponsiveUtils.getResponsivePadding(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(padding * 2),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: ResponsiveUtils.isMobile(context)
                    ? AppConstants.listEmptyMaxWidthMobile
                    : AppConstants.listEmptyMaxWidthWide,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.icon,
                      size: ResponsiveUtils.isMobile(context)
                          ? AppConstants.iconSizeXXL
                          : 56,
                      color: widget.iconColor ?? colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: padding * 1.5),
                  Text(
                    widget.text,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: ResponsiveUtils.getResponsiveFontSize(
                        context,
                        18,
                      ),
                    ),
                  ),
                  if (widget.subtitle != null) ...[
                    SizedBox(height: padding * 0.75),
                    Text(
                      widget.subtitle!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: ResponsiveUtils.getResponsiveFontSize(
                          context,
                          14,
                        ),
                      ),
                    ),
                  ],
                  if (widget.actionText != null && widget.onAction != null) ...[
                    SizedBox(height: padding * 2),
                    FilledButton.tonal(
                      onPressed: widget.onAction,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.spacingXL,
                          vertical: AppConstants.spacingM,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            IconsaxPlusLinear.add,
                            size: AppConstants.iconSizeMedium,
                            color: colorScheme.onSecondaryContainer,
                          ),
                          const SizedBox(width: AppConstants.spacingS),
                          Text(
                            widget.actionText!,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
