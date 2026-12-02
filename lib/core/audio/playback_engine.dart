import 'package:wave/domain/entities/playable_source.dart';

/// Playback status reported by a concrete engine.
enum EngineStatus { idle, loading, playing, paused, buffering, error }

/// Why an engine entered [EngineStatus.error].
enum EngineError {
  generic('error'),
  fmNoStream('fmNoStream'),
  // No dedicated i18n string yet; falls back to the generic message.
  network('error');

  const EngineError(this.messageKey);

  /// i18n key to display with `.tr`.
  final String messageKey;
}

/// Snapshot of the playback engine: status, position, duration, ICY title, and error.
class EngineState {
  const EngineState({
    this.status = EngineStatus.idle,
    this.position = Duration.zero,
    this.duration,
    this.buffered,
    this.icyTitle,
    this.error,
    this.volume = 1.0,
    this.speed = 1.0,
  });

  final EngineStatus status;
  final Duration position;
  final Duration? duration;
  final Duration? buffered;
  final String? icyTitle;
  final EngineError? error;
  final double volume;

  /// Effective playback speed (always 1.0 for live streams).
  final double speed;

  bool get isPlaying => status == EngineStatus.playing;

  EngineState copyWith({
    EngineStatus? status,
    Duration? position,
    Duration? duration,
    Duration? buffered,
    String? icyTitle,
    EngineError? error,
    double? volume,
    double? speed,
    bool clearDuration = false,
    bool clearIcy = false,
    bool clearError = false,
  }) => EngineState(
    status: status ?? this.status,
    position: position ?? this.position,
    duration: clearDuration ? null : (duration ?? this.duration),
    buffered: buffered ?? this.buffered,
    icyTitle: clearIcy ? null : (icyTitle ?? this.icyTitle),
    error: clearError ? null : (error ?? this.error),
    volume: volume ?? this.volume,
    speed: speed ?? this.speed,
  );

  static const idle = EngineState();
}

/// High-frequency playback progress, published separately from [EngineState]
/// so position ticks don't rebuild everything that watches playback status.
class PlaybackPosition {
  const PlaybackPosition({
    this.position = Duration.zero,
    this.buffered = Duration.zero,
    this.duration,
  });

  final Duration position;
  final Duration buffered;
  final Duration? duration;

  /// Played fraction in `[0, 1]`, or 0 when the duration is unknown.
  double get fraction {
    final total = duration?.inMilliseconds ?? 0;
    if (total <= 0) return 0;
    return (position.inMilliseconds / total).clamp(0.0, 1.0);
  }

  static const zero = PlaybackPosition();
}

/// Low-level playback backend (stream or FM tuner).
abstract interface class PlaybackEngine {
  Stream<EngineState> get stateStream;
  EngineState get state;

  Future<void> play(PlayableSource source);
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> setVolume(double volume);
  Future<void> dispose();
}
