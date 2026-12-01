import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/widgets/track_tile.dart';
import 'package:wave/domain/entities/track.dart';
import 'package:wave/features/library/application/library_actions.dart';

/// Scrollable list of [TrackTile]s that plays the whole list on tap.
class TrackListView extends ConsumerWidget {
  const TrackListView({
    super.key,
    required this.tracks,
    this.header,
    this.providerId,
    this.onRemoveTrack,
    this.enableHero = true,
    this.shrinkWrap = false,
    this.physics,
    this.padding,
  });

  final List<Track> tracks;
  final Widget? header;
  final String? providerId;
  final void Function(Track track)? onRemoveTrack;
  final bool enableHero;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentKey = ref.watch(currentSourceKeyProvider);
    final offset = header == null ? 0 : 1;

    return ListView.builder(
      shrinkWrap: shrinkWrap,
      physics: physics,
      padding: padding,
      itemCount: tracks.length + offset,
      itemBuilder: (context, i) {
        if (i < offset) return header!;
        final index = i - offset;
        final track = tracks[index];
        final trackKey = providerId == null
            ? 'local:${track.id}'
            : 'remote:$providerId:${track.id}';
        return TrackTile(
          track: track,
          isPlaying: currentKey == trackKey,
          enableHero: enableHero,
          onTap: () => ref
              .read(libraryActionsProvider)
              .playTracks(tracks, index, providerId: providerId),
          onLongPress: () => _actions(context, ref, track),
          onMore: () => _actions(context, ref, track),
        );
      },
    );
  }

  void _actions(BuildContext context, WidgetRef ref, Track track) =>
      showTrackActions(
        context,
        ref,
        track,
        providerId: providerId,
        onRemoveFromPlaylist: onRemoveTrack == null
            ? null
            : () => onRemoveTrack!(track),
      );
}
