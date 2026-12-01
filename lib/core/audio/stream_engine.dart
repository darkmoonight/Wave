import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:wave/core/audio/crossfade_calculator.dart';
import 'package:wave/core/audio/gapless_playlist.dart';
import 'package:wave/core/audio/playback_engine.dart';
import 'package:wave/core/audio/source_mapper.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/domain/entities/app_settings.dart';
import 'package:wave/domain/entities/playable_source.dart';

/// just_audio-backed engine for local files, remote tracks, and internet radio.
///
/// On Android the player is created with an [AudioPipeline] holding an
/// [AndroidEqualizer]; other platforms simply expose a `null` [equalizer].
class StreamEngine implements PlaybackEngine {
  /// Creates an engine. When [player] is omitted, an [AudioPlayer] is built
  /// (with an equalizer pipeline on Android). The equalizer must exist before
  /// the player, hence the factory.
  factory StreamEngine({AudioPlayer? player, AndroidEqualizer? equalizer}) {
    if (player != null) return StreamEngine._(player, equalizer);
    final eq =
        equalizer ??
        (!kIsWeb && Platform.isAndroid ? AndroidEqualizer() : null);
    return StreamEngine._(
      AudioPlayer(
        // Interruptions (ducking, focus loss, becoming noisy) are handled by
        // PlaybackController so the user's settings are honoured.
        handleInterruptions: false,
        audioPipeline: eq == null
            ? null
            : AudioPipeline(androidAudioEffects: [eq]),
      ),
      eq,
    );
  }

  StreamEngine._(this._player, this._equalizer)
    : _playlist = GaplessPlaylist(_player);

  /// Volume multiplier applied while another app asks us to duck.
  static const duckVolume = 0.3;

  final AudioPlayer _player;
  final AndroidEqualizer? _equalizer;
  final GaplessPlaylist _playlist;
  final _controller = StreamController<EngineState>.broadcast();
  final _positionController = StreamController<PlaybackPosition>.broadcast();
  final _advanceController = StreamController<void>.broadcast();
  EngineState _state = EngineState.idle;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<PlaybackEvent>? _eventSub;
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<int?>? _indexSub;

  // Settings-driven state.
  double _speed = 1.0;
  bool _skipSilence = false;
  int _crossfadeSec = 0;
  double _baseVolume = 1.0;
  double _duck = 1.0;
  double _fade = 1.0;
  bool _fadeInArmed = false;
  bool _live = false;

  // Equalizer state.
  bool _eqEnabled = false;
  List<double> _eqGains = const [];
  int _eqGeneration = 0;

  @override
  EngineState get state => _state;

  /// Status / metadata changes. Position ticks are on [positionStream].
  @override
  Stream<EngineState> get stateStream => _controller.stream;

  /// Position / buffered / duration, emitted several times per second.
  Stream<PlaybackPosition> get positionStream => _positionController.stream;

  PlaybackPosition get position => PlaybackPosition(
    position: _state.position,
    buffered: _state.buffered ?? Duration.zero,
    duration: _state.duration,
  );

  /// Emits whenever the player moved on to the prefetched next item by itself
  /// (gapless transition).
  Stream<void> get advances => _advanceController.stream;

  /// Android equalizer, or `null` on platforms without support.
  AndroidEqualizer? get equalizer => _equalizer;

  /// Subscribes to the player and applies the persisted [settings].
  ///
  /// Never throws: failures are logged and the engine stays usable.
  Future<void> init({AppSettings? settings}) async {
    try {
      await _init(settings);
    } catch (e) {
      Log.w('StreamEngine', 'init failed', e);
    }
  }

  void _onStreamError(Object e, StackTrace st) {
    Log.w('StreamEngine', 'stream error', e);
    _emit(_state.copyWith(status: EngineStatus.error, errorMessage: 'error'));
  }

  Future<void> _init(AppSettings? settings) async {
    _positionSub = _player.positionStream.listen((position) {
      _state = _state.copyWith(position: position);
      _emitPosition();
      _updateFade(position);
    }, onError: _onStreamError);
    _eventSub = _player.playbackEventStream.listen((event) {
      final icy = event.icyMetadata?.info?.title;
      final next = _state.copyWith(
        duration: event.duration,
        buffered: event.bufferedPosition,
        icyTitle: icy,
        clearDuration: event.duration == null,
      );
      // Buffer-only updates go to the position stream; status listeners only
      // care when duration or the ICY title actually change.
      final meaningful =
          next.duration != _state.duration || next.icyTitle != _state.icyTitle;
      if (meaningful) {
        _emit(next);
      } else {
        _state = next;
      }
      _emitPosition();
    }, onError: _onStreamError);
    _playerStateSub = _player.playerStateStream.listen((ps) {
      final status = switch (ps.processingState) {
        ProcessingState.idle => EngineStatus.idle,
        ProcessingState.loading => EngineStatus.loading,
        ProcessingState.buffering => EngineStatus.buffering,
        ProcessingState.ready =>
          ps.playing ? EngineStatus.playing : EngineStatus.paused,
        ProcessingState.completed => EngineStatus.paused,
      };
      _emit(_state.copyWith(status: status));
    }, onError: _onStreamError);
    _indexSub = _player.currentIndexStream.listen(
      _onIndexChanged,
      onError: _onStreamError,
    );

    await ensureEqualizer();
    if (settings != null) await applySettings(settings);
  }

  /// Applies every engine-level audio setting at once. Never throws.
  Future<void> applySettings(AppSettings settings) async {
    try {
      setCrossfade(settings.crossfadeSeconds);
      await setSpeed(settings.playbackSpeed);
      await setSkipSilenceEnabled(settings.skipSilence);
      await applyEqualizer(
        enabled: settings.equalizerEnabled,
        gains: settings.equalizerBands,
      );
    } catch (e) {
      Log.w('StreamEngine', 'applySettings failed', e);
    }
  }

  @override
  Future<void> play(PlayableSource source, {bool gapless = false}) async {
    _live = SourceMapper.isLive(source);
    _fade = 1.0;
    _fadeInArmed = _crossfadeSec > 0 && !_live;
    _playlist.reset();
    _emit(
      _state.copyWith(
        status: EngineStatus.loading,
        position: Duration.zero,
        clearError: true,
        clearIcy: true,
        speed: _effectiveSpeed,
      ),
    );
    _emitPosition();
    try {
      final audioSource = SourceMapper.toAudioSource(source);
      await _applyVolume();
      // A one-item playlist lets the next track be appended later.
      await _playlist.load(audioSource, gapless: gapless && !_live);
      // Re-apply after every source change (live streams stay at 1x).
      await _reapplyPlaybackOptions();
      await _player.play();
    } catch (e) {
      Log.w('StreamEngine', 'play failed', e);
      _emit(_state.copyWith(status: EngineStatus.error, errorMessage: 'error'));
      rethrow;
    }
  }

  /// Publishes an error state (e.g. an i18n key) without touching the player.
  void failWith(String message) {
    _emit(_state.copyWith(status: EngineStatus.error, errorMessage: message));
  }

  // ---------------------------------------------------------------------------
  // Gapless
  // ---------------------------------------------------------------------------

  /// Replaces whatever follows the current item with [next] (or nothing).
  /// Only effective for sources started with `gapless: true`.
  Future<void> setGaplessNext(PlayableSource? next) => _playlist.setNext(next);

  void _onIndexChanged(int? index) {
    if (!_playlist.handleIndexChange(index)) return;
    // The player moved on to the prefetched item by itself.
    _fadeInArmed = _crossfadeSec > 0;
    _emit(
      _state.copyWith(
        position: Duration.zero,
        clearIcy: true,
        clearError: true,
      ),
    );
    _emitPosition();
    if (!_advanceController.isClosed) _advanceController.add(null);
  }

  // ---------------------------------------------------------------------------
  // Transport
  // ---------------------------------------------------------------------------

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() => _player.play();

  @override
  Future<void> stop() async {
    _playlist.reset();
    _fadeInArmed = false;
    _fade = 1.0;
    await _player.stop();
    await _applyVolume();
    _emit(EngineState(volume: _baseVolume, speed: _effectiveSpeed));
    _emitPosition();
  }

  @override
  Future<void> seek(Duration position) async {
    // A manual seek cancels a pending fade-in; fade-out follows the position.
    _fadeInArmed = false;
    await _player.seek(position);
    // Publish on the status stream too so the media session picks up the jump.
    _emit(_state.copyWith(position: position));
    _emitPosition();
    _updateFade(position);
  }

  // ---------------------------------------------------------------------------
  // Volume / crossfade / ducking
  // ---------------------------------------------------------------------------

  @override
  Future<void> setVolume(double volume) async {
    _baseVolume = volume.clamp(0.0, 1.0);
    await _applyVolume();
    _emit(_state.copyWith(volume: _baseVolume));
  }

  /// Ducks (lowers) or restores the volume for a transient focus loss.
  Future<void> setDucked(bool ducked) async {
    _duck = ducked ? duckVolume : 1.0;
    await _applyVolume();
  }

  /// Sets the crossfade length in seconds (0 disables it).
  ///
  /// The fade is position-driven: volume ramps down over the last [seconds]
  /// of a track and ramps up over the first [seconds] of the next one, so
  /// there are no timers to cancel on seek/pause/stop.
  void setCrossfade(int seconds) {
    _crossfadeSec = math.max(0, seconds);
    if (_crossfadeSec == 0) {
      _fadeInArmed = false;
      _fade = 1.0;
      unawaited(_applyVolume());
    } else {
      _updateFade(_state.position);
    }
  }

  void _updateFade(Duration position) {
    final step = computeCrossfade(
      position: position,
      duration: _state.duration,
      crossfadeSeconds: _crossfadeSec,
      fadeInArmed: _fadeInArmed,
      isLive: _live,
    );
    _fadeInArmed = step.fadeInArmed;
    if (!shouldApplyFade(_fade, step.fade)) return;
    _fade = step.fade;
    unawaited(_applyVolume());
  }

  Future<void> _applyVolume() async {
    final volume = (_baseVolume * _duck * _fade).clamp(0.0, 1.0);
    try {
      await _player.setVolume(volume);
    } catch (e) {
      Log.w('StreamEngine', 'setVolume failed', e);
    }
  }

  // ---------------------------------------------------------------------------
  // Speed / skip silence
  // ---------------------------------------------------------------------------

  double get _effectiveSpeed => _live ? 1.0 : _speed;

  /// Requested speed; live streams keep playing at 1x but remember this value.
  Future<void> setSpeed(double speed) async {
    try {
      _speed = speed.clamp(0.5, 2.0);
      _emit(_state.copyWith(speed: _effectiveSpeed));
      await _player.setSpeed(_effectiveSpeed);
    } catch (e) {
      Log.w('StreamEngine', 'setSpeed failed', e);
    }
  }

  Future<void> setSkipSilenceEnabled(bool enabled) async {
    try {
      _skipSilence = enabled;
      await _player.setSkipSilenceEnabled(enabled);
    } catch (e) {
      Log.w('StreamEngine', 'setSkipSilenceEnabled failed', e);
    }
  }

  Future<void> _reapplyPlaybackOptions() async {
    _emit(_state.copyWith(speed: _effectiveSpeed));
    try {
      await _player.setSpeed(_effectiveSpeed);
      await _player.setSkipSilenceEnabled(_skipSilence);
    } catch (e) {
      Log.w('StreamEngine', 'option re-apply failed', e);
    }
  }

  // ---------------------------------------------------------------------------
  // Equalizer
  // ---------------------------------------------------------------------------

  /// Makes sure the equalizer is ready to receive settings. A no-op on
  /// platforms without an equalizer.
  Future<void> ensureEqualizer() async {
    final eq = _equalizer;
    if (eq == null) return;
    try {
      await eq.setEnabled(_eqEnabled);
    } catch (e) {
      Log.w('StreamEngine', 'equalizer init failed', e);
    }
  }

  /// Applies the enabled flag and per-band [gains] (in dB, by band index).
  ///
  /// Band parameters only exist once the platform player is active (after the
  /// first source is loaded), so gains are applied lazily and never block.
  Future<void> applyEqualizer({
    required bool enabled,
    required List<double> gains,
  }) async {
    final eq = _equalizer;
    if (eq == null) return;
    _eqEnabled = enabled;
    _eqGains = List<double>.of(gains);
    final generation = ++_eqGeneration;
    try {
      await eq.setEnabled(enabled);
    } catch (e) {
      Log.w('StreamEngine', 'equalizer enable failed', e);
    }
    unawaited(_applyEqualizerBands(eq, generation));
  }

  Future<void> _applyEqualizerBands(AndroidEqualizer eq, int generation) async {
    try {
      final params = await eq.parameters;
      // Skip if newer settings arrived while waiting for the platform.
      if (generation != _eqGeneration) return;
      for (final band in params.bands) {
        if (band.index >= _eqGains.length) continue;
        final gain = _eqGains[band.index].clamp(
          params.minDecibels,
          params.maxDecibels,
        );
        await band.setGain(gain);
      }
    } catch (e) {
      Log.w('StreamEngine', 'equalizer bands failed', e);
    }
  }

  void _emit(EngineState next) {
    _state = next;
    if (!_controller.isClosed) _controller.add(next);
  }

  void _emitPosition() {
    if (!_positionController.isClosed) _positionController.add(position);
  }

  @override
  Future<void> dispose() async {
    await _positionSub?.cancel();
    await _eventSub?.cancel();
    await _playerStateSub?.cancel();
    await _indexSub?.cancel();
    await _player.dispose();
    await _controller.close();
    await _positionController.close();
    await _advanceController.close();
  }
}
