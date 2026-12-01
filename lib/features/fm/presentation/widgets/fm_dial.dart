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
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        child: Column(
          children: [
            _FrequencyReadout(khz: khz, onTap: onEditFrequency),
            _RdsLabel(text: rdsText),
            const SizedBox(height: AppConstants.spacingS),
            _TuneSlider(
              khz: khz,
              band: band,
              stepKhz: stepKhz,
              onSlide: onSlide,
              onSlideEnd: onSlideEnd,
              onStepDown: onStepDown,
              onStepUp: onStepUp,
            ),
            _TransportRow(
              isPlaying: isPlaying,
              enabled: enabled,
              onSeekDown: onSeekDown,
              onSeekUp: onSeekUp,
              onPlayPause: onPlayPause,
            ),
          ],
        ),
      ),
    );
  }
}

class _FrequencyReadout extends StatelessWidget {
  const _FrequencyReadout({required this.khz, required this.onTap});

  final int khz;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
      onTap: onTap,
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
    );
  }
}

class _RdsLabel extends StatelessWidget {
  const _RdsLabel({required this.text});

  final String? text;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AnimatedSwitcher(
      duration: AppConstants.animationDuration,
      child: Text(
        text ?? ' ',
        key: ValueKey(text),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
          letterSpacing: AppConstants.fmDialRdsLetterSpacing,
        ),
      ),
    );
  }
}

class _TuneSlider extends StatelessWidget {
  const _TuneSlider({
    required this.khz,
    required this.band,
    required this.stepKhz,
    required this.onSlide,
    required this.onSlideEnd,
    required this.onStepDown,
    required this.onStepUp,
  });

  final int khz;
  final FmBand band;
  final int stepKhz;
  final ValueChanged<int> onSlide;
  final ValueChanged<int> onSlideEnd;
  final VoidCallback onStepDown;
  final VoidCallback onStepUp;

  @override
  Widget build(BuildContext context) {
    return Row(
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
            onChangeEnd: (v) => onSlideEnd(band.snap(v.round(), stepKhz)),
          ),
        ),
        IconButton(
          tooltip: 'stepUp'.tr,
          onPressed: onStepUp,
          icon: const Icon(IconsaxPlusLinear.add),
        ),
      ],
    );
  }
}

class _TransportRow extends StatelessWidget {
  const _TransportRow({
    required this.isPlaying,
    required this.enabled,
    required this.onSeekDown,
    required this.onSeekUp,
    required this.onPlayPause,
  });

  final bool isPlaying;
  final bool enabled;
  final VoidCallback onSeekDown;
  final VoidCallback onSeekUp;
  final VoidCallback onPlayPause;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton.filledTonal(
          tooltip: 'seekDown'.tr,
          iconSize: AppConstants.fmDialSeekIconSize,
          onPressed: onSeekDown,
          icon: const Icon(IconsaxPlusLinear.previous),
        ),
        const SizedBox(width: AppConstants.spacingXL),
        AnimatedContainer(
          duration: AppConstants.animationDuration,
          curve: Curves.easeOutCubic,
          width: AppConstants.fmDialKnob,
          height: AppConstants.fmDialKnob,
          decoration: BoxDecoration(
            color: enabled
                ? colorScheme.primary
                : colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(
              isPlaying
                  ? AppConstants.fmDialKnobRadiusPlaying
                  : AppConstants.fmDialKnob / 2,
            ),
          ),
          child: IconButton(
            tooltip: isPlaying ? 'pause'.tr : 'play'.tr,
            onPressed: enabled ? onPlayPause : null,
            iconSize: AppConstants.fmDialKnobIconSize,
            color: colorScheme.onPrimary,
            icon: Icon(
              isPlaying ? IconsaxPlusBold.pause : IconsaxPlusBold.play,
            ),
          ),
        ),
        const SizedBox(width: AppConstants.spacingXL),
        IconButton.filledTonal(
          tooltip: 'seekUp'.tr,
          iconSize: AppConstants.fmDialSeekIconSize,
          onPressed: onSeekUp,
          icon: const Icon(IconsaxPlusLinear.next),
        ),
      ],
    );
  }
}
