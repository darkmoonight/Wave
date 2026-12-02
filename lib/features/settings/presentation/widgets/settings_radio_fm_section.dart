import 'package:wave/core/constants/app_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/network/network_error.dart';
import 'package:wave/core/utils/show_snack_bar.dart';
import 'package:wave/core/widgets/station_tile.dart';
import 'package:wave/features/fm/application/fm_notifiers.dart';
import 'package:wave/features/radio/application/radio_notifiers.dart';
import 'package:wave/features/radio/presentation/widgets/add_custom_station_dialog.dart';
import 'package:wave/features/settings/presentation/widgets/settings_pick.dart';
import 'package:wave/features/settings/presentation/widgets/settings_save_actions.dart';
import 'package:wave/features/settings/presentation/widgets/settings_section.dart';
import 'package:wave/features/settings/presentation/widgets/settings_switch_tile.dart';
import 'package:wave/features/settings/presentation/widgets/settings_tile.dart';
import 'package:wave/i18n/tr.dart';

/// Settings section for radio filters and FM options.
class SettingsRadioFmSection extends ConsumerWidget {
  const SettingsRadioFmSection({super.key});

  Future<void> _pickCountry(BuildContext context, WidgetRef ref) async {
    final current = ref.read(settingsProvider).radioCountryCode ?? '';
    try {
      final countries = await ref.read(radioCountriesProvider.future);
      if (!context.mounted) return;
      final names = {
        for (final c in countries)
          if (c.isoCode != null) c.isoCode!: c.name,
      };
      await pickSetting<String>(
        context,
        ref,
        title: 'radioCountry'.tr,
        icon: IconsaxPlusLinear.global,
        items: ['', ...names.keys],
        current: current,
        enableSearch: true,
        label: (code) => code.isEmpty ? 'auto'.tr : names[code] ?? code,
        leading: (code) => code.isEmpty
            ? const Icon(IconsaxPlusLinear.location)
            : Text(
                countryFlagEmoji(code),
                style: const TextStyle(
                  fontSize: AppConstants.fontSizeEmojiFlag,
                ),
              ),
        apply: (s, v) => s.copyWith(radioCountryCode: v.isEmpty ? null : v),
        afterSave: (_) async => ref.invalidate(radioNearbyProvider),
      );
    } catch (e) {
      showSnackBar(networkErrorMessage(e), isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(
      settingsProvider.select(
        (s) => (
          radioCountryCode: s.radioCountryCode,
          hideBrokenStations: s.hideBrokenStations,
          minBitrate: s.minBitrate,
          codecFilter: s.codecFilter,
          fmRegion: s.fmRegion,
          fmStepKhz: s.fmStepKhz,
          fmRds: s.fmRds,
          meteredWarning: s.meteredWarning,
        ),
      ),
    );
    final actions = SettingsSaveActions(ref);

    return SettingsSection(
      title: 'radioAndFm',
      icon: IconsaxPlusBold.radio,
      children: [
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.global),
          title: 'radioCountry',
          value: s.radioCountryCode?.toUpperCase() ?? 'auto'.tr,
          onTap: () => _pickCountry(context, ref),
        ),
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.shield_cross),
          title: 'hideBrokenStations',
          value: s.hideBrokenStations,
          onChanged: (v) =>
              actions.saveGuarded((s) => s.copyWith(hideBrokenStations: v)),
        ),
        _MinBitrateTile(minBitrate: s.minBitrate),
        _CodecFilterTile(codecFilter: s.codecFilter),
        _FmRegionTile(fmRegion: s.fmRegion),
        _FmStepTile(fmStepKhz: s.fmStepKhz),
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.text_block),
          title: 'fmRds',
          value: s.fmRds,
          onChanged: (v) => actions.saveGuarded((s) => s.copyWith(fmRds: v)),
        ),
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.wifi_square),
          title: 'meteredWarning',
          value: s.meteredWarning,
          onChanged: (v) =>
              actions.saveGuarded((s) => s.copyWith(meteredWarning: v)),
        ),
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.add_circle),
          title: 'addCustomStation',
          onTap: () => showAddCustomStationDialog(context),
        ),
      ],
    );
  }
}

class _MinBitrateTile extends ConsumerWidget {
  const _MinBitrateTile({required this.minBitrate});

  static const _bitrates = [0, 64, 96, 128, 192, 256];

  final int minBitrate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsTile(
      leading: const Icon(IconsaxPlusLinear.chart),
      title: 'minBitrate',
      value: minBitrate == 0 ? 'off'.tr : '$minBitrate ${'unitKbps'.tr}',
      onTap: () => pickSetting<int>(
        context,
        ref,
        title: 'minBitrate'.tr,
        icon: IconsaxPlusLinear.chart,
        items: _bitrates,
        current: _bitrates.contains(minBitrate) ? minBitrate : 0,
        label: (v) => v == 0 ? 'off'.tr : '$v ${'unitKbps'.tr}',
        apply: (s, v) => s.copyWith(minBitrate: v),
      ),
    );
  }
}

class _CodecFilterTile extends ConsumerWidget {
  const _CodecFilterTile({required this.codecFilter});

  static const _codecs = ['', 'mp3', 'aac', 'ogg', 'flac'];

  final String codecFilter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsTile(
      leading: const Icon(IconsaxPlusLinear.musicnote),
      title: 'codecFilter',
      value: codecFilter.isEmpty ? 'any'.tr : codecFilter.toUpperCase(),
      onTap: () => pickSetting<String>(
        context,
        ref,
        title: 'codecFilter'.tr,
        icon: IconsaxPlusLinear.musicnote,
        items: _codecs,
        current: _codecs.contains(codecFilter) ? codecFilter : '',
        label: (v) => v.isEmpty ? 'any'.tr : v.toUpperCase(),
        apply: (s, v) => s.copyWith(codecFilter: v),
      ),
    );
  }
}

class _FmRegionTile extends ConsumerWidget {
  const _FmRegionTile({required this.fmRegion});

  final String fmRegion;

  static String _region(String id) =>
      'fmRegion${id[0].toUpperCase()}${id.substring(1)}'.tr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final regions = FmBand.all.map((b) => b.id).toList();
    return SettingsTile(
      leading: const Icon(IconsaxPlusLinear.location),
      title: 'fmRegion',
      value: _region(FmBand.byId(fmRegion).id),
      onTap: () => pickSetting<String>(
        context,
        ref,
        title: 'fmRegion'.tr,
        icon: IconsaxPlusLinear.location,
        items: regions,
        current: FmBand.byId(fmRegion).id,
        label: _region,
        apply: (s, v) =>
            s.copyWith(fmRegion: v, fmStepKhz: FmBand.byId(v).defaultStepKhz),
      ),
    );
  }
}

class _FmStepTile extends ConsumerWidget {
  const _FmStepTile({required this.fmStepKhz});

  static const _steps = [50, 100, 200];

  final int fmStepKhz;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsTile(
      leading: const Icon(IconsaxPlusLinear.ruler),
      title: 'fmStep',
      value: '$fmStepKhz ${'unitKhz'.tr}',
      onTap: () => pickSetting<int>(
        context,
        ref,
        title: 'fmStep'.tr,
        icon: IconsaxPlusLinear.ruler,
        items: _steps,
        current: _steps.contains(fmStepKhz) ? fmStepKhz : 100,
        label: (v) => '$v ${'unitKhz'.tr}',
        apply: (s, v) => s.copyWith(fmStepKhz: v),
      ),
    );
  }
}
