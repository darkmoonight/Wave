import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:go_router/go_router.dart';
import 'package:wave/core/navigation/app_routes.dart';
import 'package:wave/core/network/connectivity_service.dart';
import 'package:wave/core/network/network_error.dart';
import 'package:wave/core/widgets/album_card.dart';
import 'package:wave/core/widgets/async_state_views.dart';
import 'package:wave/core/widgets/list_empty.dart';
import 'package:wave/core/widgets/offline_banner.dart';
import 'package:wave/core/widgets/search_field.dart';
import 'package:wave/core/widgets/section_header.dart';
import 'package:wave/core/widgets/skeletons.dart';
import 'package:wave/core/widgets/track_tile.dart';
import 'package:wave/domain/entities/album.dart';
import 'package:wave/domain/entities/track.dart';
import 'package:wave/features/library/application/library_actions.dart';
import 'package:wave/features/library/presentation/widgets/track_list_view.dart';
import 'package:wave/features/online/application/online_notifiers.dart';
import 'package:wave/i18n/tr.dart';

/// Online tab (Audius): search, trending, genres and playlists.
class OnlineScreen extends ConsumerStatefulWidget {
  const OnlineScreen({super.key});

  @override
  ConsumerState<OnlineScreen> createState() => _OnlineScreenState();
}

class _OnlineScreenState extends ConsumerState<OnlineScreen>
    with AutomaticKeepAliveClientMixin {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  String? _genre;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(AppConstants.debounceDelay * 2, () {
      if (mounted) {
        setState(() {
          _query = value.trim();
          _genre = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final providerId = ref.watch(activeOnlineProviderIdProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const OfflineBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spacingL,
            AppConstants.spacingS,
            AppConstants.spacingL,
            AppConstants.spacingS,
          ),
          child: Row(
            children: [
              Expanded(
                child: SearchField(
                  controller: _controller,
                  onChanged: _onChanged,
                ),
              ),
            ],
          ),
        ),
        if (providerId != null)
          _GenreChips(
            genres: ref.watch(onlineGenresProvider(providerId)),
            selected: _genre,
            onSelected: (g) => setState(() {
              _genre = g;
              _controller.clear();
              _query = '';
            }),
          ),
        Expanded(
          child: providerId == null
              ? ListEmpty(text: 'emptyOnline'.tr)
              : _query.isNotEmpty
              ? _Results(providerId: providerId, query: _query)
              : _genre != null
              ? _GenreResults(providerId: providerId, genre: _genre!)
              : _Browse(providerId: providerId),
        ),
      ],
    );
  }
}

class _GenreChips extends StatelessWidget {
  const _GenreChips({
    required this.genres,
    required this.selected,
    required this.onSelected,
  });

  final List<String> genres;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingL),
      child: Row(
        children: [
          for (final g in genres) ...[
            ChoiceChip(
              label: Text(g),
              selected: selected == g,
              onSelected: (v) => onSelected(v ? g : null),
            ),
            const SizedBox(width: AppConstants.spacingS),
          ],
        ],
      ),
    );
  }
}

class _Browse extends ConsumerWidget {
  const _Browse({required this.providerId});

  final String providerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trending = ref.watch(onlineTrendingProvider(providerId));
    final albums = ref.watch(onlineAlbumsProvider(providerId));
    final currentKey = ref.watch(currentSourceKeyProvider);

    final online = watchIsOnline(ref);
    return trending.when(
      loading: () => const SkeletonList(),
      error: (error, _) => ErrorRetryStateView(
        message: networkErrorMessage(error, hasNetwork: online),
        icon: online
            ? IconsaxPlusLinear.warning_2
            : IconsaxPlusLinear.wifi_square,
        onRetry: () {
          ref.invalidate(onlineTrendingProvider(providerId));
          ref.invalidate(onlineAlbumsProvider(providerId));
        },
      ),
      data: (tracks) {
        if (tracks.isEmpty) return ListEmpty(text: 'emptyOnline'.tr);
        final albumList = albums.asData?.value ?? const <Album>[];
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: SectionHeader(title: 'trending'.tr)),
            SliverList(
              delegate: SliverChildBuilderDelegate((context, i) {
                final track = tracks[i];
                return TrackTile(
                  track: track,
                  isPlaying: currentKey == 'remote:$providerId:${track.id}',
                  onTap: () => ref
                      .read(libraryActionsProvider)
                      .playTracks(tracks, i, providerId: providerId),
                  onLongPress: () => showTrackActions(
                    context,
                    ref,
                    track,
                    providerId: providerId,
                  ),
                  onMore: () => showTrackActions(
                    context,
                    ref,
                    track,
                    providerId: providerId,
                  ),
                );
              }, childCount: tracks.length),
            ),
            if (albumList.isNotEmpty) ...[
              SliverToBoxAdapter(child: SectionHeader(title: 'playlists'.tr)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingL,
                ),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 180,
                    mainAxisSpacing: AppConstants.spacingL,
                    crossAxisSpacing: AppConstants.spacingL,
                    childAspectRatio: 0.8,
                  ),
                  delegate: SliverChildBuilderDelegate((context, i) {
                    final album = albumList[i];
                    return AlbumCard(
                      album: album,
                      onTap: () => context.push(
                        AppRoutes.onlinePlaylistPath(
                          album.id,
                          providerId: providerId,
                        ),
                      ),
                    );
                  }, childCount: albumList.length),
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: AppConstants.spacingL),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({required this.providerId, required this.query});

  final String providerId;
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (providerId: providerId, query: query);
    final online = watchIsOnline(ref);
    return ref
        .watch(onlineSearchProvider(key))
        .when(
          loading: () => const SkeletonList(),
          error: (error, _) => ErrorRetryStateView(
            message: networkErrorMessage(error, hasNetwork: online),
            icon: online
                ? IconsaxPlusLinear.warning_2
                : IconsaxPlusLinear.wifi_square,
            onRetry: () => ref.invalidate(onlineSearchProvider(key)),
          ),
          data: (List<Track> tracks) => tracks.isEmpty
              ? ListEmpty(
                  text: 'noResults'.tr,
                  icon: IconsaxPlusLinear.search_normal_1,
                )
              : TrackListView(tracks: tracks, providerId: providerId),
        );
  }
}

class _GenreResults extends ConsumerWidget {
  const _GenreResults({required this.providerId, required this.genre});

  final String providerId;
  final String genre;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (providerId: providerId, genre: genre);
    final online = watchIsOnline(ref);
    return ref
        .watch(onlineGenreTrendingProvider(key))
        .when(
          loading: () => const SkeletonList(),
          error: (error, _) => ErrorRetryStateView(
            message: networkErrorMessage(error, hasNetwork: online),
            icon: online
                ? IconsaxPlusLinear.warning_2
                : IconsaxPlusLinear.wifi_square,
            onRetry: () => ref.invalidate(onlineGenreTrendingProvider(key)),
          ),
          data: (List<Track> tracks) => tracks.isEmpty
              ? ListEmpty(
                  text: 'noResults'.tr,
                  icon: IconsaxPlusLinear.search_normal_1,
                )
              : TrackListView(tracks: tracks, providerId: providerId),
        );
  }
}
