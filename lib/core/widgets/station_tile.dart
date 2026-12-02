import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/widgets/artwork_image.dart';
import 'package:wave/core/widgets/now_playing_indicator.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/domain/entities/radio_station.dart';
import 'package:wave/i18n/tr.dart';

/// Flag emoji for an ISO 3166-1 alpha-2 [countryCode]; a globe when missing or invalid.
String countryFlagEmoji(String? countryCode) {
  if (countryCode == null || countryCode.length != 2) return '🌐';
  final cc = countryCode.toUpperCase();
  final a = cc.codeUnitAt(0) - 0x41 + 0x1F1E6;
  final b = cc.codeUnitAt(1) - 0x41 + 0x1F1E6;
  return String.fromCharCodes([a, b]);
}

/// List row for an internet radio station with a now-playing indicator.
class StationTile extends StatelessWidget {
  const StationTile({
    super.key,
    required this.station,
    this.onTap,
    this.onLongPress,
    this.onMore,
    this.isPlaying = false,
    this.isFavorite = false,
    this.enableHero = true,
  });

  final RadioStation station;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onMore;
  final bool isPlaying;
  final bool isFavorite;
  final bool enableHero;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final meta = <String>[
      if (station.codec != null && station.codec!.isNotEmpty) station.codec!,
      if (station.bitrate != null && station.bitrate! > 0)
        '${station.bitrate} ${'unitKbps'.tr}',
    ].join(t.meta_separator);

    return ListTile(
      onTap: onTap,
      onLongPress: onLongPress,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingL,
        vertical: AppConstants.spacingXS,
      ),
      leading: ArtworkImage(
        uri: httpUriOrNull(station.favicon),
        id: station.uuid,
        size: AppConstants.artworkSizeS,
        icon: IconsaxPlusLinear.radio,
        heroTag: isPlaying && enableHero ? 'station-${station.uuid}' : null,
      ),
      title: Row(
        children: [
          if (isPlaying) ...[
            LiveNowPlayingIndicator(color: colorScheme.primary, size: 14),
            const SizedBox(width: AppConstants.spacingXS + 2),
          ],
          Expanded(
            child: Text(
              station.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isPlaying ? colorScheme.primary : null,
              ),
            ),
          ),
          Text(countryFlagEmoji(station.countryCode)),
        ],
      ),
      subtitle: Text(
        [
          if (station.country != null && station.country!.isNotEmpty)
            station.country!,
          if (meta.isNotEmpty) meta,
        ].join(t.meta_separator),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: onMore == null
          ? (isFavorite
                ? Icon(
                    IconsaxPlusBold.heart,
                    color: colorScheme.primary,
                    size: 18,
                  )
                : null)
          : IconButton(
              icon: const Icon(
                IconsaxPlusLinear.more,
                size: AppConstants.iconSizeMedium,
              ),
              onPressed: onMore,
            ),
    );
  }
}
