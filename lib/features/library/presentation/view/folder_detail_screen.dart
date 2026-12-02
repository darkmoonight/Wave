import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/features/library/presentation/widgets/track_collection_screen.dart';

/// Tracks stored under one library folder.
class FolderDetailScreen extends ConsumerWidget {
  const FolderDetailScreen({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = p.basename(path);
    return TrackCollectionScreen(
      title: name.isEmpty ? path : name,
      subtitle: path,
      artworkId: path,
      icon: IconsaxPlusLinear.folder_2,
      tracks: ref.watch(folderTracksProvider(path)),
      onRetry: () => ref.invalidate(folderTracksProvider(path)),
    );
  }
}
