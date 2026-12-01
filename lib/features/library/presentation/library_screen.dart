import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/app/di/provider_refs.dart';
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/features/library/presentation/widgets/library_overview.dart';
import 'package:wave/features/library/presentation/widgets/library_tabs.dart';
import 'package:wave/features/library/presentation/widgets/scan_banner.dart';
import 'package:wave/i18n/tr.dart';

enum LibrarySegment {
  overview('overview'),
  tracks('tracks'),
  albums('albums'),
  artists('artists'),
  genres('genres'),
  folders('folders'),
  playlists('playlists');

  const LibrarySegment(this.labelKey);

  final String labelKey;
}

/// Library tab: overview plus tracks / albums / artists / ... browsers.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen>
    with AutomaticKeepAliveClientMixin {
  LibrarySegment _segment = LibrarySegment.overview;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // Index once on first launch when folders exist but nothing is scanned.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final folders = ref.read(settingsProvider).libraryFolders;
      if (folders.isEmpty) return;
      final tracks = await ref.read(libraryTracksProvider.future);
      if (tracks.isEmpty && mounted) {
        unawaited(ref.read(scanProgressProvider.notifier).scan());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final scan = ref.watch(scanProgressProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingL,
            vertical: AppConstants.spacingS,
          ),
          child: Row(
            children: [
              for (final s in LibrarySegment.values) ...[
                if (s != LibrarySegment.values.first)
                  const SizedBox(width: AppConstants.spacingS),
                FilterChip(
                  selected: _segment == s,
                  label: Text(s.labelKey.tr),
                  onSelected: (_) => setState(() => _segment = s),
                ),
              ],
            ],
          ),
        ),
        if (scan.scanning) ScanBanner(progress: scan.progress),
        Expanded(
          child: switch (_segment) {
            LibrarySegment.overview => LibraryOverviewView(
              onOpenSegment: (s) => setState(() => _segment = s),
            ),
            LibrarySegment.tracks => const LibraryTracksView(),
            LibrarySegment.albums => const LibraryAlbumsView(),
            LibrarySegment.artists => const LibraryArtistsView(),
            LibrarySegment.genres => const LibraryGenresView(),
            LibrarySegment.folders => const LibraryFoldersView(),
            LibrarySegment.playlists => const LibraryPlaylistsView(),
          },
        ),
      ],
    );
  }
}
