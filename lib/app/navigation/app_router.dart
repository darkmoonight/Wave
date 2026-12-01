import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/app/di/provider_refs.dart';
import 'package:wave/core/navigation/app_routes.dart';
import 'package:wave/core/navigation/route_transitions.dart';
import 'package:wave/domain/entities/app_settings.dart';
import 'package:wave/features/history/presentation/history_screen.dart';
import 'package:wave/features/library/presentation/view/album_detail_screen.dart';
import 'package:wave/features/library/presentation/view/artist_detail_screen.dart';
import 'package:wave/features/online/presentation/online_playlist_screen.dart';
import 'package:wave/features/onboarding/presentation/onboarding_screen.dart';
import 'package:wave/features/player/presentation/now_playing_screen.dart';
import 'package:wave/features/player/presentation/widgets/equalizer_screen.dart';
import 'package:wave/features/search/presentation/search_screen.dart';
import 'package:wave/features/settings/presentation/view/excluded_folders_page.dart';
import 'package:wave/features/settings/presentation/view/library_folders_page.dart';
import 'package:wave/features/shell/presentation/home_screen.dart';

final _routerRefreshProvider = Provider<ValueNotifier<int>>((ref) {
  final notifier = ValueNotifier(0);
  ref.onDispose(notifier.dispose);
  ref.listen(
    settingsProvider.select((s) => s.onboard),
    (_, _) => notifier.value++,
  );
  return notifier;
});

/// Root navigator key; lets non-widget code (e.g. the metered-data prompt)
/// show dialogs above whatever route is visible.
final rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ref.watch(_routerRefreshProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    refreshListenable: refresh,
    initialLocation: AppRoutes.home,
    redirect: (context, state) {
      final container = ProviderScope.containerOf(context);
      final settings = container.read(settingsProvider);
      return resolveAppRedirect(settings, state.uri.path);
    },
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.player,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const NowPlayingScreen(),
          transitionsBuilder: (context, animation, secondary, child) =>
              slideTransition(animation: animation, child: child),
        ),
      ),
      GoRoute(
        path: AppRoutes.search,
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: AppRoutes.history,
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.album,
        builder: (context, state) => AlbumDetailScreen(
          albumId: AppRoutes.decodeId(state.pathParameters['id']),
        ),
      ),
      GoRoute(
        path: AppRoutes.artist,
        builder: (context, state) => ArtistDetailScreen(
          artistId: AppRoutes.decodeId(state.pathParameters['id']),
        ),
      ),
      GoRoute(
        path: AppRoutes.onlinePlaylist,
        builder: (context, state) => OnlinePlaylistScreen(
          playlistId: AppRoutes.decodeId(state.pathParameters['id']),
          providerId: state.uri.queryParameters['provider'] ?? 'audius',
        ),
      ),
      GoRoute(
        path: AppRoutes.libraryFolders,
        builder: (context, state) => const LibraryFoldersPage(),
      ),
      GoRoute(
        path: AppRoutes.excludedFolders,
        builder: (context, state) => const ExcludedFoldersPage(),
      ),
      GoRoute(
        path: AppRoutes.equalizer,
        builder: (context, state) => const EqualizerScreen(),
      ),
    ],
  );
});

String? resolveAppRedirect(AppSettings settings, String path) {
  if (!settings.onboard) {
    return path == AppRoutes.onboarding ? null : AppRoutes.onboarding;
  }
  if (path == AppRoutes.onboarding) return AppRoutes.home;
  return null;
}

extension GoRouterNavigation on BuildContext {
  /// Pushes a secondary [page] with a horizontal slide.
  Future<T?> pushRouteSide<T>(Widget page) =>
      Navigator.of(this)
          .push<T>(slideRoute<T>(child: page, begin: const Offset(1, 0)));
}
