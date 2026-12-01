import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/audio/playback_engine.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/domain/repositories/fm_repository.dart';
import 'package:wave/core/utils/async_utils.dart';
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

  /// Fire-and-forget [_applyResult]; failures are logged and surfaced.
  void _handle(Future<FmPlayResult> action) =>
      unawaitedGuarded(() => _applyResult(action), tag: 'FmScreen');

  void _onBindStream({int? khz}) =>
      unawaitedGuarded(() => _bindStream(khz: khz), tag: 'FmScreen');

  void _onEditFrequency(FmBand band, int step) =>
      unawaitedGuarded(() => _editFrequency(band, step), tag: 'FmScreen');

  /// Applies a tuner outcome: offers stream binding when nothing is bound.
  Future<void> _applyResult(Future<FmPlayResult> action) async {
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
    await _applyResult(_tuner.onStreamBound(target, bound));
  }

  Future<void> _editFrequency(FmBand band, int step) async {
    final khz = await showFmFrequencyDialog(
      context,
      currentKhz: ref.read(fmTunerProvider).khz,
      band: band,
      stepKhz: step,
    );
    if (khz == null || !mounted) return;
    await _applyResult(_tuner.tune(khz));
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(AppConstants.spacingL),
          sliver: SliverMainAxisGroup(
            slivers: [
              const SliverToBoxAdapter(child: _FmBanners()),
              SliverToBoxAdapter(
                child: _FmDialSection(
                  onResult: _handle,
                  onEditFrequency: _onEditFrequency,
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: AppConstants.spacingL),
              ),
              SliverToBoxAdapter(
                child: _FmPresetsHeader(
                  onBindStream: _onBindStream,
                  onResult: _handle,
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: AppConstants.spacingM),
              ),
              _FmPresets(onResult: _handle, onBindStream: _onBindStream),
            ],
          ),
        ),
      ],
    );
  }
}

typedef _ResultHandler = void Function(Future<FmPlayResult> action);

/// Capability / missing-stream banners above the dial.
class _FmBanners extends ConsumerWidget {
  const _FmBanners();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final capability = ref.watch(fmCapabilityProvider).asData?.value;
    final noStream = ref.watch(
      playbackControllerProvider.select(
        (s) => s.source is FmSource && s.engine.error == EngineError.fmNoStream,
      ),
    );
    final unsupported = capability == FmCapability.unsupported;

    return Column(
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
        if (noStream) ...[
          _Banner(
            icon: IconsaxPlusLinear.warning_2,
            text: EngineError.fmNoStream.messageKey.tr,
            isError: true,
          ),
          const SizedBox(height: AppConstants.spacingM),
        ],
      ],
    );
  }
}

/// The tuning dial and its controls.
class _FmDialSection extends ConsumerWidget {
  const _FmDialSection({required this.onResult, required this.onEditFrequency});

  final _ResultHandler onResult;
  final void Function(FmBand band, int step) onEditFrequency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (region, step, showRds) = ref.watch(
      settingsProvider.select((s) => (s.fmRegion, s.fmStepKhz, s.fmRds)),
    );
    final tuner = ref.watch(fmTunerProvider);
    final notifier = ref.read(fmTunerProvider.notifier);
    final unsupported =
        ref.watch(fmCapabilityProvider).asData?.value ==
        FmCapability.unsupported;
    final isPlaying = ref.watch(
      playbackControllerProvider.select((s) {
        final source = s.source;
        return source is FmSource &&
            source.station.frequencyKhz == tuner.khz &&
            s.isPlaying;
      }),
    );
    final band = FmBand.byId(region);

    return FmDial(
      khz: tuner.khz,
      band: band,
      stepKhz: step,
      isPlaying: isPlaying,
      enabled: !unsupported,
      rdsText: showRds ? tuner.rds : null,
      onSlide: notifier.previewFrequency,
      onSlideEnd: (v) => onResult(notifier.tune(v)),
      onSeekDown: () => onResult(notifier.seek(up: false)),
      onSeekUp: () => onResult(notifier.seek(up: true)),
      onStepDown: () =>
          onResult(notifier.tune(band.snap(tuner.khz - step, step))),
      onStepUp: () =>
          onResult(notifier.tune(band.snap(tuner.khz + step, step))),
      onPlayPause: () => onResult(notifier.playPause()),
      onEditFrequency: () => onEditFrequency(band, step),
    );
  }
}

/// "Presets" title with bind / save / scan actions.
class _FmPresetsHeader extends ConsumerWidget {
  const _FmPresetsHeader({required this.onBindStream, required this.onResult});

  final void Function({int? khz}) onBindStream;
  final _ResultHandler onResult;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final station = ref.watch(fmTunerProvider.select((t) => t.station));
    final unsupported =
        ref.watch(fmCapabilityProvider).asData?.value ==
        FmCapability.unsupported;

    return Row(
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
          onPressed: () => onBindStream(),
        ),
        const SizedBox(width: AppConstants.spacingS),
        FmSavePresetButton(station: station),
        const SizedBox(width: AppConstants.spacingS),
        FilledButton.tonalIcon(
          onPressed: unsupported
              ? null
              : () => showFmScanSheet(
                  context,
                  onTune: (s) => onResult(
                    ref
                        .read(fmTunerProvider.notifier)
                        .tune(s.frequencyKhz, name: s.name, known: s),
                  ),
                ),
          icon: const Icon(IconsaxPlusLinear.scan),
          label: Text('fmScan'.tr),
        ),
      ],
    );
  }
}

/// Saved presets grid; only depends on the current dial frequency.
class _FmPresets extends ConsumerWidget {
  const _FmPresets({required this.onResult, required this.onBindStream});

  final _ResultHandler onResult;
  final void Function({int? khz}) onBindStream;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final khz = ref.watch(fmTunerProvider.select((t) => t.khz));
    return FmPresetsGrid(
      currentKhz: khz,
      onTune: (s) => onResult(
        ref
            .read(fmTunerProvider.notifier)
            .tune(s.frequencyKhz, name: s.name, known: s),
      ),
      onBind: (s) => onBindStream(khz: s.frequencyKhz),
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
