import 'package:wave/domain/entities/genre_bucket.dart';
import 'package:wave/domain/entities/unknown_labels.dart';
import 'package:wave/i18n/tr.dart';

/// Localized album title; maps empty/sentinel values to the i18n label.
String displayAlbumTitle(String title) =>
    title.isEmpty || title == unknownAlbumKey ? 'unknownAlbum'.tr : title;

/// Localized artist name; maps empty/sentinel values to the i18n label.
String displayArtistName(String name) =>
    name.isEmpty || name == unknownArtistKey ? 'unknownArtist'.tr : name;

/// Localized genre name; maps the `Unknown` bucket to the i18n label.
String displayGenreName(String genre) =>
    genre.isEmpty || genre == unknownGenreKey ? 'unknownGenre'.tr : genre;

/// Localized "N tracks" label.
String tracksCountLabel(int count) => t.tracks_count(count: count);
