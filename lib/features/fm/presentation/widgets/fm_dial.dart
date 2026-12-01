import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/features/fm/application/fm_notifiers.dart';
import 'package:wave/i18n/tr.dart';

/// Big frequency read-out, slider dial and transport buttons.
class FmDial extends StatelessWidget {
  const FmDial({
    super.key,
    required this.khz,
    required this.band,
    required this.stepKhz,
    required this.isPlaying,
    required this.enabled,
    required this.rdsText,
    required this.onSlide,
    required this.onSlideEnd,
    required this.onSeekDown,
    required this.onSeekUp,
    required this.onStepDown,
    required this.onStepUp,
    required this.onPlayPause,
    required this.onEditFrequency,
  });

  final int khz;
  final FmBand band;
  final int stepKhz;
  final bool isPlaying;
  final bool enabled;
  final String? rdsText;
  final ValueChanged<int> onSlide;
  final ValueChanged<int> onSlideEnd;
  final VoidCallback onSeekDown;
  final VoidCallback onSeekUp;
  final VoidCallback onStepDown;
  final VoidCallback onStepUp;
  final VoidCallback onPlayPause;
  final VoidCallback onEditFrequency;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        child: Column(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(
                AppConstants.borderRadiusLarge,
              ),
              onTap: onEditFrequency,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingXL,
                  vertical: AppConstants.spacingS,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      formatFmMhz(khz),
                      style: textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: AppConstants.spacingS),
                    Text('unitMhz'.tr, style: textTheme.titleMedium),
                  ],
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: AppConstants.animationDuration,
              child: Text(
                rdsText ?? ' ',
                key: ValueKey(rdsText),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spacingS),
            Row(
              children: [
                IconButton(
                  tooltip: 'stepDown'.tr,
                  onPressed: onStepDown,
                  icon: const Icon(IconsaxPlusLinear.minus),
                ),
                Expanded(
                  child: Slider(
                    min: band.minKhz.toDouble(),
                    max: band.maxKhz.toDouble(),
                    divisions: band.divisions(stepKhz),
                    value: khz.clamp(band.minKhz, band.maxKhz).toDouble(),
                    onChanged: (v) => onSlide(band.snap(v.round(), stepKhz)),
                    onChangeEnd: (v) =>
                        onSlideEnd(band.snap(v.round(), stepKhz)),
                  ),
                ),
                IconButton(
                  tooltip: 'stepUp'.tr,
                  onPressed: onStepUp,
                  icon: const Icon(IconsaxPlusLinear.add),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filledTonal(
                  tooltip: 'seekDown'.tr,
                  iconSize: 28,
                  onPressed: onSeekDown,
                  icon: const Icon(IconsaxPlusLinear.previous),
                ),
                const SizedBox(width: AppConstants.spacingXL),
                AnimatedContainer(
                  duration: AppConstants.animationDuration,
                  curve: Curves.easeOutCubic,
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: enabled
                        ? colorScheme.primary
                        : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(isPlaying ? 22 : 36),
                  ),
                  child: IconButton(
                    tooltip: isPlaying ? 'pause'.tr : 'play'.tr,
                    onPressed: enabled ? onPlayPause : null,
                    iconSize: 34,
                    color: colorScheme.onPrimary,
                    icon: Icon(
                      isPlaying ? IconsaxPlusBold.pause : IconsaxPlusBold.play,
                    ),
                  ),
                ),
                const SizedBox(width: AppConstants.spacingXL),
                IconButton.filledTonal(
                  tooltip: 'seekUp'.tr,
                  iconSize: 28,
                  onPressed: onSeekUp,
                  icon: const Icon(IconsaxPlusLinear.next),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
