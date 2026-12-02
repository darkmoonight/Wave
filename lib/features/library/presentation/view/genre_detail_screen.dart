import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/features/library/presentation/widgets/track_collection_screen.dart';
import 'package:wave/i18n/display_names.dart';
import 'package:wave/domain/entities/genre_bucket.dart';

/// Tracks of one genre.
class GenreDetailScreen extends ConsumerWidget {
  const GenreDetailScreen({super.key, required this.genre});

  /// Genre name exactly as stored (`Unknown` bucket maps to empty genre).
  final String genre;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = genre == unknownGenreKey ? '' : genre;
    return TrackCollectionScreen(
      title: displayGenreName(genre),
      artworkId: 'genre-$genre',
      icon: IconsaxPlusLinear.music_filter,
      tracks: ref.watch(genreTracksProvider(key)),
      onRetry: () => ref.invalidate(genreTracksProvider(key)),
    );
  }
}
