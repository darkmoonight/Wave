import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/network/network_error.dart';
import 'package:wave/core/theme/theme_text.dart';
import 'package:wave/core/widgets/app_back_button.dart';
import 'package:wave/core/widgets/artwork_image.dart';
import 'package:wave/core/widgets/async_state_views.dart';
import 'package:wave/core/widgets/skeletons.dart';
import 'package:wave/core/widgets/list_empty.dart';
import 'package:wave/domain/entities/track.dart';
import 'package:wave/features/library/application/library_actions.dart';
import 'package:wave/features/library/presentation/widgets/track_list_view.dart';
import 'package:wave/i18n/tr.dart';
import 'package:wave/i18n/display_names.dart';

/// Shared layout for album / artist / genre / folder / playlist details.
class TrackCollectionScreen extends ConsumerWidget {
  const TrackCollectionScreen({
    super.key,
    required this.title,
    required this.tracks,
    required this.onRetry,
    this.subtitle,
    this.artworkUri,
    this.artworkId,
    this.icon = IconsaxPlusLinear.music,
    this.actions = const [],
    this.onRemoveTrack,
    this.emptyText,
  });

  final String title;
  final String? subtitle;
  final Uri? artworkUri;
  final String? artworkId;
  final IconData icon;
  final AsyncValue<List<Track>> tracks;
  final VoidCallback onRetry;
  final List<Widget> actions;
  final void Function(Track track)? onRemoveTrack;
  final String? emptyText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: const AppBackButton(),
        centerTitle: true,
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: ThemeText.appBarTitle(Theme.of(context)),
        ),
        actions: actions,
      ),
      body: SafeArea(
        child: tracks.when(
          loading: () => const SkeletonList(),
          error: (e, _) => ErrorRetryStateView(
            message: userErrorMessage(e),
            onRetry: onRetry,
          ),
          data: (list) {
            if (list.isEmpty) {
              return ListEmpty(
                text: emptyText ?? 'emptyLibrary'.tr,
                icon: icon,
              );
            }
            return TrackListView(
              tracks: list,
              onRemoveTrack: onRemoveTrack,
              enableHero: true,
              header: _Header(
                title: title,
                subtitle: subtitle,
                count: list.length,
                artworkUri: artworkUri ?? list.first.artworkUri,
                artworkId: artworkId ?? title,
                icon: icon,
                onPlay: () =>
                    ref.read(libraryActionsProvider).playTracks(list, 0),
                onShuffle: () =>
                    ref.read(libraryActionsProvider).shuffleTracks(list),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.count,
    required this.artworkId,
    required this.icon,
    required this.onPlay,
    required this.onShuffle,
    this.subtitle,
    this.artworkUri,
  });

  final String title;
  final String? subtitle;
  final int count;
  final Uri? artworkUri;
  final String artworkId;
  final IconData icon;
  final VoidCallback onPlay;
  final VoidCallback onShuffle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      child: Column(
        children: [
          ArtworkImage(
            uri: artworkUri,
            id: artworkId,
            size: 160,
            borderRadius: AppConstants.borderRadiusXLarge,
            icon: icon,
          ),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppConstants.spacingXS),
          Text(
            [
              if (subtitle != null && subtitle!.isNotEmpty) subtitle!,
              tracksCountLabel(count),
            ].join(t.meta_separator),
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppConstants.spacingL),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onPlay,
                  icon: const Icon(IconsaxPlusBold.play),
                  label: Text('play'.tr),
                ),
              ),
              const SizedBox(width: AppConstants.spacingM),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: onShuffle,
                  icon: const Icon(IconsaxPlusLinear.shuffle),
                  label: Text('shuffle'.tr),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
