import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/audio/equalizer_controller.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/theme/theme_text.dart';
import 'package:wave/core/widgets/app_back_button.dart';
import 'package:wave/core/widgets/list_empty.dart';
import 'package:wave/i18n/tr.dart';

/// Formats a band center frequency (Hz) as `60 Hz` or `3.6 kHz`.
String _bandLabel(double hz) {
  if (hz < 1000) return '${hz.round()} ${'unitHz'.tr}';
  final khz = hz / 1000;
  final text = khz == khz.roundToDouble()
      ? khz.round().toString()
      : khz.toStringAsFixed(1);
  return '$text ${'unitKhz'.tr}';
}

/// Android equalizer; shows an unavailable message elsewhere.
class EqualizerScreen extends ConsumerWidget {
  const EqualizerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final equalizer = ref.watch(equalizerControllerProvider);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: const AppBackButton(),
        centerTitle: true,
        title: Text(
          'equalizer'.tr,
          style: ThemeText.appBarTitle(Theme.of(context)),
        ),
      ),
      body: SafeArea(
        child: !equalizer.isAvailable
            ? ListEmpty(
                text: 'equalizerUnavailable'.tr,
                icon: IconsaxPlusLinear.sound,
              )
            : _EqualizerBody(equalizer: equalizer),
      ),
    );
  }
}

class _EqualizerBody extends ConsumerWidget {
  const _EqualizerBody({required this.equalizer});

  final EqualizerController equalizer;

  /// Saves the enabled flag and current band gains; the audio itself is
  /// already updated live through [EqualizerController] / its bands.
  Future<void> _persist(WidgetRef ref, {bool? enabled, EqualizerBands? bands}) {
    final gains = bands?.gains;
    return ref
        .read(settingsProvider.notifier)
        .update(
          (s) => s.copyWith(
            equalizerEnabled: enabled ?? s.equalizerEnabled,
            equalizerBands: gains ?? s.equalizerBands,
          ),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final equalizerEnabled = ref.watch(
      settingsProvider.select((s) => s.equalizerEnabled),
    );
    return ListView(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      children: [
        StreamBuilder<bool>(
          stream: equalizer.enabledStream,
          initialData: equalizerEnabled,
          builder: (context, enabled) => SwitchListTile(
            title: Text('equalizerEnable'.tr),
            value: enabled.data ?? false,
            onChanged: (value) {
              unawaitedGuarded(() async {
                await equalizer.setEnabled(value);
                await _persist(ref, enabled: value);
              }, tag: 'Equalizer');
            },
          ),
        ),
        // Band parameters only exist once the player has loaded a source.
        FutureBuilder<EqualizerBands?>(
          future: equalizer.loadBands(),
          builder: (context, snap) {
            final bands = snap.data;
            if (bands == null) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppConstants.spacingL,
                ),
                child: Text(
                  'nothingPlaying'.tr,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final band in bands.bands)
                  StreamBuilder<double>(
                    stream: band.gainStream,
                    initialData: band.gain,
                    builder: (context, gain) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_bandLabel(band.centerFrequencyHz)),
                        Slider(
                          min: bands.minDecibels,
                          max: bands.maxDecibels,
                          value: (gain.data ?? 0).clamp(
                            bands.minDecibels,
                            bands.maxDecibels,
                          ),
                          onChanged: band.setGain,
                          onChangeEnd: (_) => unawaitedGuarded(
                            () => _persist(ref, bands: bands),
                            tag: 'Equalizer',
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
