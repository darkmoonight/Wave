import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:wave/data/models/db.dart';

/// Opens the Wave Isar database with all collections.
Future<Isar> openWaveIsar() async {
  final dir = await getApplicationSupportDirectory();
  return Isar.open(
    [
      SettingsSchema,
      TrackDbSchema,
      StationDbSchema,
      FmPresetDbSchema,
      PlaylistDbSchema,
      HistoryDbSchema,
      SearchHistoryDbSchema,
    ],
    directory: dir.path,
    name: 'wave',
  );
}
