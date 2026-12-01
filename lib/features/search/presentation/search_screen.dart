import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/network/network_error.dart';
import 'package:wave/core/widgets/app_back_button.dart';
import 'package:wave/core/widgets/async_state_views.dart';
import 'package:wave/core/widgets/skeletons.dart';
import 'package:wave/core/widgets/list_empty.dart';
import 'package:wave/core/widgets/search_field.dart';
import 'package:wave/domain/entities/track.dart';
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/features/library/presentation/widgets/track_list_view.dart';
import 'package:wave/features/online/application/online_notifiers.dart';
import 'package:wave/features/radio/application/radio_notifiers.dart';
import 'package:wave/features/radio/presentation/widgets/station_list_view.dart';
import 'package:wave/i18n/tr.dart';

/// Global search with Library | Radio | Online result tabs.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(
      AppConstants.debounceDelay * 2,
      () => mounted ? setState(() => _query = value.trim()) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: const AppBackButton(),
          titleSpacing: 0,
          title: Padding(
            padding: const EdgeInsets.only(right: AppConstants.spacingL),
            child: SearchField(
              controller: _controller,
              autofocus: true,
              onChanged: _onChanged,
              onSubmitted: (v) => setState(() => _query = v.trim()),
            ),
          ),
          bottom: TabBar(
            tabs: [
              Tab(text: 'library'.tr),
              Tab(text: 'radio'.tr),
              Tab(text: 'online'.tr),
            ],
          ),
        ),
        body: SafeArea(
          child: _query.isEmpty
              ? ListEmpty(
                  text: 'searchPrompt'.tr,
                  icon: IconsaxPlusLinear.search_normal_1,
                )
              : TabBarView(
                  children: [
                    _LibraryResults(query: _query),
                    _RadioResults(query: _query),
                    _OnlineResults(query: _query),
                  ],
                ),
        ),
      ),
    );
  }
}

class _LibraryResults extends ConsumerWidget {
  const _LibraryResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(librarySearchProvider(query))
        .when(
          loading: () => const SkeletonList(),
          error: (e, _) => ErrorRetryStateView(
            message: userErrorMessage(e),
            onRetry: () => ref.invalidate(librarySearchProvider(query)),
          ),
          data: (tracks) => tracks.isEmpty
              ? ListEmpty(text: 'noResults'.tr)
              : TrackListView(tracks: tracks),
        );
  }
}

class _RadioResults extends ConsumerWidget {
  const _RadioResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) => StationListView(
    stations: ref.watch(radioSearchProvider(query)),
    onRetry: () => ref.invalidate(radioSearchProvider(query)),
    emptyText: 'noResults'.tr,
  );
}

class _OnlineResults extends ConsumerWidget {
  const _OnlineResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerId = ref.watch(activeOnlineProviderIdProvider);
    if (providerId == null) return ListEmpty(text: 'emptyOnline'.tr);
    final key = (providerId: providerId, query: query);
    return ref
        .watch(onlineSearchProvider(key))
        .when(
          loading: () => const SkeletonList(),
          error: (error, _) => ErrorRetryStateView(
            message: networkErrorMessage(error),
            onRetry: () => ref.invalidate(onlineSearchProvider(key)),
          ),
          data: (List<Track> tracks) => tracks.isEmpty
              ? ListEmpty(text: 'noResults'.tr)
              : TrackListView(tracks: tracks, providerId: providerId),
        );
  }
}
