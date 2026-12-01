import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/app/di/provider_refs.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/domain/repositories/fm_repository.dart';
import 'package:wave/core/utils/show_snack_bar.dart';
import 'package:wave/features/fm/application/fm_notifiers.dart';
import 'package:wave/features/fm/application/fm_tuner_notifier.dart';
import 'package:wave/features/fm/presentation/widgets/bind_stream_sheet.dart';
import 'package:wave/features/fm/presentation/widgets/fm_dial.dart';
import 'package:wave/features/fm/presentation/widgets/fm_frequency_dialog.dart';
import 'package:wave/features/fm/presentation/widgets/fm_presets_grid.dart';
import 'package:wave/features/fm/presentation/widgets/fm_scan_sheet.dart';
import 'package:wave/i18n/tr.dart';

/// FM tuner UI (hardware tuner or stream fallback via [FmRepository]).
class FmScreen extends ConsumerStatefulWidget {
  const FmScreen({super.key});

  @override
  ConsumerState<FmScreen> createState() => _FmScreenState();
}

class _FmScreenState extends ConsumerState<FmScreen> {
  FmTunerNotifier get _tuner => ref.read(fmTunerProvider.notifier);

  /// Applies a tuner outcome: offers stream binding when nothing is bound.
  Future<void> _handle(Future<FmPlayResult> action) async {
    final result = await action;
    if (result != FmPlayResult.needsBinding || !mounted) return;
    showSnackBar('fmNoStream'.tr, isInfo: true);
    await _bindStream();
  }

  /// Opens the bind-stream sheet for [khz] (defaults to the dial frequency)
  /// and starts playback when a stream was chosen for the current dial.
  Future<void> _bindStream({int? khz}) async {
    final target = khz ?? ref.read(fmTunerProvider).khz;
    final bound = await showBindStreamSheet(context, frequencyKhz: target);
    if (bound == null || !mounted) return;
    await _handle(_tuner.onStreamBound(target, bound));
  }

  Future<void> _editFrequency(FmBand band, int step) async {
    final khz = await showFmFrequencyDialog(
      context,
      currentKhz: ref.read(fmTunerProvider).khz,
      band: band,
      stepKhz: step,
    );
    if (khz != null) await _handle(_tuner.tune(khz));
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(
      settingsProvider.select(
        (s) => (fmRegion: s.fmRegion, fmStepKhz: s.fmStepKhz, fmRds: s.fmRds),
      ),
    );
    final playback = ref.watch(
      playbackControllerProvider.select(
        (s) => (
          isFm: s.source is FmSource,
          fmKhz: s.source is FmSource
              ? (s.source as FmSource).station.frequencyKhz
              : null,
          isPlaying: s.isPlaying,
          errorMessage: s.engine.errorMessage,
        ),
      ),
    );
    final tuner = ref.watch(fmTunerProvider);
    final capability = ref.watch(fmCapabilityProvider).asData?.value;
    final band = FmBand.byId(settings.fmRegion);
    final step = settings.fmStepKhz;
    final isPlaying =
        playback.isFm && playback.fmKhz == tuner.khz && playback.isPlaying;
    final unsupported = capability == FmCapability.unsupported;

    return ListView(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      children: [
        if (capability != null && capability != FmCapability.hardware) ...[
          _Banner(
            icon: unsupported
                ? IconsaxPlusLinear.warning_2
                : IconsaxPlusLinear.info_circle,
            text: unsupported ? 'fmUnavailable'.tr : 'fmUnsupported'.tr,
            isError: unsupported,
          ),
          const SizedBox(height: AppConstants.spacingM),
        ],
        if (playback.isFm && playback.errorMessage == 'fmNoStream') ...[
          _Banner(
            icon: IconsaxPlusLinear.warning_2,
            text: 'fmNoStream'.tr,
            isError: true,
          ),
          const SizedBox(height: AppConstants.spacingM),
        ],
        FmDial(
          khz: tuner.khz,
          band: band,
          stepKhz: step,
          isPlaying: isPlaying,
          enabled: !unsupported,
          rdsText: settings.fmRds ? tuner.rds : null,
          onSlide: _tuner.previewFrequency,
          onSlideEnd: (v) => _handle(_tuner.tune(v)),
          onSeekDown: () => _handle(_tuner.seek(up: false)),
          onSeekUp: () => _handle(_tuner.seek(up: true)),
          onStepDown: () =>
              _handle(_tuner.tune(band.snap(tuner.khz - step, step))),
          onStepUp: () =>
              _handle(_tuner.tune(band.snap(tuner.khz + step, step))),
          onPlayPause: () => _handle(_tuner.playPause()),
          onEditFrequency: () => _editFrequency(band, step),
        ),
        const SizedBox(height: AppConstants.spacingL),
        Row(
          children: [
            Expanded(
              child: Text(
                'fmPresets'.tr,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'bindStream'.tr,
              icon: const Icon(IconsaxPlusLinear.link_2),
              onPressed: () => _bindStream(),
            ),
            const SizedBox(width: AppConstants.spacingS),
            FmSavePresetButton(station: tuner.station),
            const SizedBox(width: AppConstants.spacingS),
            FilledButton.tonalIcon(
              onPressed: unsupported
                  ? null
                  : () => showFmScanSheet(
                      context,
                      onTune: (s) => _handle(
                        _tuner.tune(s.frequencyKhz, name: s.name, known: s),
                      ),
                    ),
              icon: const Icon(IconsaxPlusLinear.scan),
              label: Text('fmScan'.tr),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingM),
        FmPresetsGrid(
          currentKhz: tuner.khz,
          onTune: (s) =>
              _handle(_tuner.tune(s.frequencyKhz, name: s.name, known: s)),
          onBind: (s) => _bindStream(khz: s.frequencyKhz),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text, this.isError = false});

  final IconData icon;
  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bg = isError
        ? colorScheme.errorContainer
        : colorScheme.secondaryContainer;
    final fg = isError
        ? colorScheme.onErrorContainer
        : colorScheme.onSecondaryContainer;
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      ),
      child: Row(
        children: [
          Icon(icon, color: fg),
          const SizedBox(width: AppConstants.spacingM),
          Expanded(
            child: Text(text, style: TextStyle(color: fg)),
          ),
        ],
      ),
    );
  }
}
