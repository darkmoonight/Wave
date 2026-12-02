import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/theme/theme_text.dart';
import 'package:wave/core/utils/responsive_utils.dart';
import 'package:wave/i18n/tr.dart';

/// Standard settings row with icon, title, and subtitle.
class SettingsTile extends StatelessWidget {
  final Widget leading;
  final String? title;
  final String? titleText;
  final String? subtitle;
  final String? subtitleText;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;
  final Color? iconColor;

  const SettingsTile({
    super.key,
    required this.leading,
    this.title,
    this.titleText,
    this.subtitle,
    this.subtitleText,
    this.value,
    this.trailing,
    this.onTap,
    this.titleColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    assert(
      title != null || titleText != null,
      'SettingsTile needs title or titleText',
    );
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingL,
        vertical: AppConstants.spacingXS,
      ),
      leading: IconTheme(
        data: IconThemeData(
          color: iconColor ?? titleColor ?? colorScheme.onSurfaceVariant,
          size: AppConstants.iconSizeLarge,
        ),
        child: leading,
      ),
      title: Text(
        titleText ?? title!.tr,
        style: ThemeText.settingsBody(
          context,
          weight: FontWeight.w500,
          color: titleColor ?? colorScheme.onSurface,
        ),
      ),
      subtitle: _buildSubtitle(context, colorScheme),
      trailing: trailing ?? _buildDefaultTrailing(context, colorScheme),
    );
  }

  Widget? _buildSubtitle(BuildContext context, ColorScheme colorScheme) {
    final text = subtitleText ?? subtitle?.tr;
    if (text == null) return null;
    return Text(text, style: ThemeText.settingsLabel(context));
  }

  Widget? _buildDefaultTrailing(BuildContext context, ColorScheme colorScheme) {
    if (value != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.35,
            ),
            child: Text(
              value!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontSize: ResponsiveUtils.getResponsiveFontSize(context, 14),
              ),
            ),
          ),
          const SizedBox(width: AppConstants.spacingS),
          Icon(
            IconsaxPlusLinear.arrow_right_3,
            size: AppConstants.iconSizeMedium,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      );
    }

    if (onTap != null) {
      return Icon(
        IconsaxPlusLinear.arrow_right_3,
        size: AppConstants.iconSizeMedium,
        color: colorScheme.onSurfaceVariant,
      );
    }

    return null;
  }
}
