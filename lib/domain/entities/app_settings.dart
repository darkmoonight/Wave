import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings.freezed.dart';

/// Immutable user preferences; persisted through [SettingsRepository].
@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    @Default(false) bool onboard,
    @Default('system') String theme,
    @Default(false) bool materialColor,
    @Default('indigo') String colorPalette,
    @Default(false) bool amoledTheme,
    @Default('ubuntu') String appFont,
    String? language,
    // Appearance / UI
    @Default(true) bool playerArtworkColors,
    @Default(true) bool playerBlurBackground,
    @Default(2) int gridColumns,
    @Default('list') String libraryViewMode,
    @Default(0) int defaultTab,
    // Audio
    @Default(false) bool gapless,
    @Default(0) int crossfadeSeconds,
    @Default(false) bool skipSilence,
    @Default(1.0) double playbackSpeed,
    @Default(true) bool pauseOnHeadsetUnplug,
    @Default(false) bool resumeOnHeadsetConnect,
    @Default(true) bool duckOnFocusLoss,
    // Library
    @Default([]) List<String> libraryFolders,
    @Default([]) List<String> excludedFolders,
    @Default(30) int minTrackSeconds,
    @Default('title') String trackSort,
    @Default('title') String albumSort,
    // Radio
    String? radioCountryCode,
    @Default(true) bool hideBrokenStations,
    @Default(0) int minBitrate,
    @Default('') String codecFilter,
    @Default(true) bool meteredWarning,
    // FM
    @Default('europe') String fmRegion,
    @Default(100) int fmStepKhz,
    @Default(true) bool fmRds,
    // Equalizer
    @Default(false) bool equalizerEnabled,
    @Default([]) List<double> equalizerBands,
  }) = _AppSettings;
}
