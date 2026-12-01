/// Named route paths for Wave.
abstract final class AppRoutes {
  static const home = '/';
  static const onboarding = '/onboarding';
  static const player = '/player';
  static const search = '/search';
  static const history = '/history';
  static const equalizer = '/equalizer';
  static const libraryFolders = '/settings/folders';
  static const excludedFolders = '/settings/excluded-folders';
  static const album = '/library/album/:id';
  static const artist = '/library/artist/:id';
  static const onlinePlaylist = '/online/playlist/:id';

  /// Path segment used when an id would otherwise be empty.
  static const emptyId = '_';

  static String _seg(String id) =>
      Uri.encodeComponent(id.isEmpty ? emptyId : id);

  /// Reverses [_seg] for ids read from `state.pathParameters`.
  static String decodeId(String? segment) =>
      segment == null || segment == emptyId ? '' : segment;

  static String radioStationPath(String id) => '/radio/station/${_seg(id)}';
  static String albumPath(String id) => '/library/album/${_seg(id)}';
  static String artistPath(String id) => '/library/artist/${_seg(id)}';
  static String onlinePlaylistPath(String id, {String? providerId}) =>
      '/online/playlist/${_seg(id)}'
      '${providerId == null ? '' : '?provider=${Uri.encodeQueryComponent(providerId)}'}';
}
