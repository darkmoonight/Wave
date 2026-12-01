import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/app/di/provider_refs.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/widgets/item_actions_sheet.dart';
import 'package:wave/domain/entities/fm_station.dart';
import 'package:wave/features/fm/application/fm_notifiers.dart';
import 'package:wave/i18n/tr.dart';

/// Grid of saved presets; tap tunes, long-press removes.
class FmPresetsGrid extends ConsumerWidget {
  const FmPresetsGrid({
    super.key,
    required this.currentKhz,
    required this.onTune,
    this.onBind,
  });

  final int currentKhz;
  final ValueChanged<FmStation> onTune;

  /// Called from the long-press menu to bind a stream to a preset.
  final ValueChanged<FmStation>? onBind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presets = ref.watch(fmPresetsProvider).asData?.value ?? const [];
    final colorScheme = Theme.of(context).colorScheme;

    if (presets.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        child: Text(
          'emptyFm'.tr,
          textAlign: TextAlign.center,
          style: TextStyle(color: colorScheme.onSurfaceVariant),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 120,
        mainAxisSpacing: AppConstants.spacingS,
        crossAxisSpacing: AppConstants.spacingS,
        childAspectRatio: 1.5,
      ),
      itemCount: presets.length,
      itemBuilder: (context, i) {
        final p = presets[i];
        final selected = p.frequencyKhz == currentKhz;
        return Material(
          color: selected
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          child: InkWell(
            borderRadius: BorderRadius.circular(
              AppConstants.borderRadiusMedium,
            ),
            onTap: () => onTune(p),
            onLongPress: () => showItemActionsSheet(
              context: context,
              title: (p.name ?? '').isNotEmpty
                  ? p.name!
                  : '${formatFmMhz(p.frequencyKhz)} ${'unitMhz'.tr}',
              subtitle: '${formatFmMhz(p.frequencyKhz)} ${'unitMhz'.tr}',
              artworkId: 'fm:${p.frequencyKhz}',
              actions: [
                if (onBind != null)
                  ActionTile(
                    icon: IconsaxPlusLinear.link_2,
                    label: 'bindStream'.tr,
                    onTap: () => onBind!(p),
                  ),
                ActionTile(
                  icon: IconsaxPlusLinear.trash,
                  label: 'remove'.tr,
                  isDestructive: true,
                  onTap: () => unawaitedGuarded(() async {
                    await ref
                        .read(fmRepositoryProvider)
                        .removePreset(p.frequencyKhz);
                    ref.invalidate(fmPresetsProvider);
                  }, tag: 'FmPresets'),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacingS),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    formatFmMhz(p.frequencyKhz),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected ? colorScheme.onPrimaryContainer : null,
                    ),
                  ),
                  if ((p.name ?? '').isNotEmpty)
                    Text(
                      p.name!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Small icon button that stores the current frequency as a preset.
class FmSavePresetButton extends ConsumerWidget {
  const FmSavePresetButton({super.key, required this.station});

  final FmStation station;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton.filledTonal(
      tooltip: 'savePreset'.tr,
      icon: const Icon(IconsaxPlusLinear.save_2),
      onPressed: () => unawaitedGuarded(() async {
        await ref.read(fmRepositoryProvider).savePreset(station);
        ref.invalidate(fmPresetsProvider);
      }, tag: 'FmPresets'),
    );
  }
}
