import 'package:wave/core/audio/playback_engine.dart';
import 'package:wave/domain/entities/playable_source.dart';

enum PlaybackRepeatMode { off, one, all }

class PlaybackUiState {
  const PlaybackUiState({
    this.source,
    this.engine = EngineState.idle,
    this.queue = const [],
    this.queueIndex = 0,
    this.shuffle = false,
    this.repeat = PlaybackRepeatMode.off,
    this.speed = 1.0,
    this.sleepEndsAt,
    this.icyHistory = const [],
    this.errorKey,
  });

  final PlayableSource? source;

  /// Status / metadata snapshot. Its `position` is only refreshed on status
  /// changes; live progress comes from `playbackPositionProvider`.
  final EngineState engine;
  final List<PlayableSource> queue;
  final int queueIndex;
  final bool shuffle;
  final PlaybackRepeatMode repeat;
  final double speed;
  final DateTime? sleepEndsAt;
  final List<String> icyHistory;

  /// Localized error key to show once in a snackbar (cleared by the UI).
  final String? errorKey;

  bool get hasSource => source != null;
  bool get isPlaying => engine.isPlaying;

  /// True only for radio / FM sources — not for tracks that merely lack a
  /// duration yet (loading).
  bool get isLive => source is InternetRadioSource || source is FmSource;

  Duration? get sleepRemaining {
    final ends = sleepEndsAt;
    if (ends == null) return null;
    final left = ends.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  PlaybackUiState copyWith({
    PlayableSource? source,
    EngineState? engine,
    List<PlayableSource>? queue,
    int? queueIndex,
    bool? shuffle,
    PlaybackRepeatMode? repeat,
    double? speed,
    DateTime? sleepEndsAt,
    List<String>? icyHistory,
    String? errorKey,
    bool clearSource = false,
    bool clearSleep = false,
    bool clearError = false,
  }) => PlaybackUiState(
    source: clearSource ? null : (source ?? this.source),
    engine: engine ?? this.engine,
    queue: queue ?? this.queue,
    queueIndex: queueIndex ?? this.queueIndex,
    shuffle: shuffle ?? this.shuffle,
    repeat: repeat ?? this.repeat,
    speed: speed ?? this.speed,
    sleepEndsAt: clearSleep ? null : (sleepEndsAt ?? this.sleepEndsAt),
    icyHistory: icyHistory ?? this.icyHistory,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
  );
}
