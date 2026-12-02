import 'dart:async';

import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/i18n/tr.dart';

/// Global toast controller mounted above the app scaffold.
class SnackBarOverlay {
  static final SnackBarOverlay instance = SnackBarOverlay();

  final ValueNotifier<SnackBarData?> snackBarNotifier = ValueNotifier(null);

  void show(
    String message, {
    bool isError = false,
    bool isInfo = false,
    VoidCallback? onPressed,
  }) {
    snackBarNotifier.value = SnackBarData(
      message: message,
      isError: isError,
      isInfo: isInfo,
      onPressed: onPressed,
      timestamp: DateTime.now(),
    );
  }

  void hide() {
    snackBarNotifier.value = null;
  }
}

/// Message, severity, and optional tap action for the global toast overlay.
class SnackBarData {
  final String message;
  final bool isError;
  final bool isInfo;
  final VoidCallback? onPressed;
  final DateTime timestamp;

  SnackBarData({
    required this.message,
    required this.isError,
    required this.isInfo,
    this.onPressed,
    required this.timestamp,
  });
}

/// Renders the current [SnackBarData] above the app; place once near the root.
class SnackBarOverlayWidget extends StatelessWidget {
  const SnackBarOverlayWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<SnackBarData?>(
      valueListenable: SnackBarOverlay.instance.snackBarNotifier,
      builder: (context, data, child) {
        if (data != null) {
          return _ToastOverlay(key: ValueKey(data.timestamp), data: data);
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _ToastOverlay extends StatefulWidget {
  const _ToastOverlay({super.key, required this.data});

  final SnackBarData data;

  @override
  State<_ToastOverlay> createState() => _ToastOverlayState();
}

class _ToastOverlayState extends State<_ToastOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  static const _animationDuration = AppConstants.animationDuration;
  static const _displayDuration = AppConstants.snackbarDisplayDuration;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _animationDuration,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();

    Future.delayed(
      widget.data.onPressed != null ? _displayDuration * 2 : _displayDuration,
      () {
        if (mounted) {
          unawaited(
            _controller.reverse().then((_) {
              if (mounted) SnackBarOverlay.instance.hide();
            }),
          );
        }
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    late final Color backgroundColor;
    late final Color textColor;
    late final IconData icon;

    if (widget.data.isError) {
      backgroundColor = colorScheme.errorContainer;
      textColor = colorScheme.onErrorContainer;
      icon = IconsaxPlusBold.close_circle;
    } else if (widget.data.isInfo) {
      backgroundColor = colorScheme.secondaryContainer;
      textColor = colorScheme.onSecondaryContainer;
      icon = IconsaxPlusBold.info_circle;
    } else {
      backgroundColor = colorScheme.primaryContainer;
      textColor = colorScheme.onPrimaryContainer;
      icon = IconsaxPlusBold.tick_circle;
    }

    final children = <Widget>[
      Icon(icon, color: textColor, size: AppConstants.iconSizeLarge),
      const SizedBox(width: AppConstants.spacingM),
      Expanded(
        child: Text(
          widget.data.message,
          style: TextStyle(
            fontSize: AppConstants.fontSizeSnackbarMessage,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ];

    if (widget.data.onPressed != null) {
      children.addAll([
        const SizedBox(width: AppConstants.spacingS),
        TextButton(
          onPressed: () {
            unawaited(
              _controller.reverse().then((_) {
                if (mounted) SnackBarOverlay.instance.hide();
              }),
            );
            widget.data.onPressed!();
          },
          style: TextButton.styleFrom(
            foregroundColor: textColor,
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingM,
              vertical: AppConstants.spacingS,
            ),
          ),
          child: Text(
            'settings'.tr,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w700,
              fontSize: AppConstants.fontSizeBody,
            ),
          ),
        ),
      ]);
    }

    return Positioned(
      top: MediaQuery.of(context).padding.top + AppConstants.spacingL,
      left: AppConstants.spacingL,
      right: AppConstants.spacingL,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingXL,
                vertical: AppConstants.spacingL,
              ),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(
                  AppConstants.borderRadiusLarge,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.shadow
                        .withValues(alpha: 0.2),
                    blurRadius: AppConstants.snackbarShadowBlur,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: children),
            ),
          ),
        ),
      ),
    );
  }
}
