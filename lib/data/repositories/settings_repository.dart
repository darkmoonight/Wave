import 'package:isar_community/isar.dart';
import 'package:wave/data/mappers/domain_mapper.dart';
import 'package:wave/data/models/db.dart';
import 'package:wave/domain/entities/app_settings.dart';
import 'package:wave/domain/repositories/settings_repository.dart';

/// Isar-backed [SettingsRepository].
class IsarSettingsRepository implements SettingsRepository {
  IsarSettingsRepository(this._isar);

  final Isar _isar;

  @override
  Future<AppSettings> load() async {
    final settings = await _isar.settings.where().findFirst() ?? Settings();
    return DomainMapper.settingsToDomain(settings);
  }

  @override
  Future<void> save(AppSettings settings) async {
    final existing = await _isar.settings.where().findFirst() ?? Settings();
    DomainMapper.applySettingsToIsar(settings, existing);
    await _isar.writeTxn(() => _isar.settings.put(existing));
  }
}
