import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/audio/audio_focus_coordinator.dart';
import 'package:wave/core/audio/gapless_coordinator.dart';
import 'package:wave/core/audio/history_recorder.dart';
import 'package:wave/core/audio/play_queue.dart';
import 'package:wave/core/audio/playable_source_resolver.dart';
import 'package:wave/core/audio/playback_engine.dart';
import 'package:wave/core/audio/playback_settings_sync.dart';
import 'package:wave/core/audio/playback_state.dart';
import 'package:wave/core/audio/queue_ops.dart';
import 'package:wave/core/audio/sleep_timer_notifier.dart';
import 'package:wave/core/audio/wave_audio_handler.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/domain/entities/playable_source.dart';

export 'package:wave/core/audio/playback_engine.dart' show PlaybackPosition;
export 'package:wave/core/audio/playback_state.dart';

/// Owns playback: queue, shuffle/repeat, sleep timer, and engine routing; exposes [PlaybackUiState].
class PlaybackController extends Notifier<PlaybackUiState> {
  StreamSubscription<EngineState>? _engineSub;
  StreamSubscription<void>? _advanceSub;
  final _sleep = SleepTimerController();
  final _queue = PlayQueue();
  late AudioFocusCoordinator _focus;
  late GaplessCoordinator _gapless;
  late final QueueOps _queueOps = QueueOps(
    queue: _queue,
    currentSource: () => state.source,
    hasSource: () => state.hasSource,
    publish: _publishQueue,
    play: play,
    start: _start,
  );
  late final PlaybackSettingsSync _settingsSync = PlaybackSettingsSync(
    handler: () => _handler,
    currentSpeed: () => state.speed,
    setSpeed: setSpeed,
    refreshGapless: () => _gapless.refresh(state.source),
  );
  int _playGeneration = 0;
  EngineStatus? _lastStatus;
  String? _lastIcy;

  WaveAudioHandler get _handler => ref.read(audioHandlerProvider);
  PlayableSourceResolver get _resolver =>
      ref.read(playableSourceResolverProvider);

  @override
  PlaybackUiState build() {
    final handler = _handler;
    _focus = AudioFocusCoordinator(
      settings: () => ref.read(settingsProvider),
      isPlaying: () => state.isPlaying,
      pause: handler.pause,
      resume: handler.play,
      setDucked: handler.streamEngine.setDucked,
    );
    _gapless = GaplessCoordinator(
      queue: _queue,
      resolver: () => _resolver,
      enabled: () => ref.read(settingsProvider).gapless,
      setNext: handler.setGaplessNext,
    );
    handler.onSkipNext = skipNext;
    handler.onSkipPrevious = skipPrevious;
    handler.onPlayRequested = _onPlayRequested;
    ref.onDispose(() {
      handler.onSkipNext = null;
      handler.onSkipPrevious = null;
      handler.onPlayRequested = null;
      unawaited(_engineSub?.cancel());
      unawaited(_advanceSub?.cancel());
      _focus.dispose();
      _sleep.cancel();
    });
    ref.listen(
      settingsProvider.select(selectPlaybackSettings),
      _settingsSync.onChanged,
    );
    unawaited(_focus.attach());
    // Speed starts from the persisted setting; the engine itself was seeded
    // with the same settings in initializeAudio.
    return PlaybackUiState(speed: ref.read(settingsProvider).playbackSpeed);
  }

  Future<void> _onPlayRequested() async {
    if (state.isPlaying) return;
    _focus.clearAutoPause();
    if (state.hasSource &&
        _handler.activeEngine.state.status == EngineStatus.paused) {
      await _handler.streamEngine.resume();
    } else if (state.hasSource) {
      await play(state.source!, queue: state.queue);
    }
  }

  void clearError() {
    if (state.errorKey != null) {
      state = state.copyWith(clearError: true);
    }
  }

  void _ensureEngineListen() {
    unawaited(_engineSub?.cancel());
    unawaited(_advanceSub?.cancel());
    _advanceSub = _handler.streamEngine.advances.listen(
      (_) => _onGaplessAdvance(),
      onError: (Object e, StackTrace st) =>
          Log.e('PlaybackController', 'advances stream error', e, st),
    );
    _engineSub = _handler.activeEngine.stateStream.listen(
      _onEngineState,
      onError: (Object e, StackTrace st) =>
          Log.e('PlaybackController', 'engine state stream error', e, st),
    );
  }

  void _onEngineState(EngineState engine) {
    var icyHistory = state.icyHistory;
    final icy = engine.icyTitle;
    if (icy != null && icy.isNotEmpty && icy != _lastIcy) {
      _lastIcy = icy;
      icyHistory = [
        icy,
        ...icyHistory,
      ].take(AppConstants.icyHistoryLimit).toList();
    }

    final previous = _lastStatus;
    _lastStatus = engine.status;
    if (previous != EngineStatus.playing &&
        engine.status == EngineStatus.playing) {
      _recordCurrent();
    }
    final duration = engine.duration;
    if (previous == EngineStatus.playing &&
        engine.status == EngineStatus.paused &&
        duration != null &&
        engine.position >= duration) {
      unawaited(_guarded('onCompleted', _onCompleted));
    }

    state = state.copyWith(engine: engine, icyHistory: icyHistory);
  }

  Future<void> _guarded(String what, Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      Log.w('PlaybackController', '$what failed', e);
    }
  }

  Future<void> _onCompleted() async {
    switch (_queue.repeat) {
      case PlaybackRepeatMode.one:
        await seek(Duration.zero);
        await _handler.play();
      case PlaybackRepeatMode.all:
        await skipNext();
      case PlaybackRepeatMode.off:
        if (_queue.nextIndex(wrap: false) != null) await skipNext();
    }
  }

  void _recordCurrent() {
    final source = state.source;
    if (source != null) {
      unawaited(ref.read(historyRecorderProvider).record(source));
    }
  }

  Future<void> play(
    PlayableSource source, {
    List<PlayableSource>? queue,
  }) async {
    if (!await _resolver.isAllowed(source)) return;
    _queue.load(source, list: queue);
    state = state.copyWith(queue: List.of(_queue.items));
    await _start(source, _queue.index, 'play');
  }

  /// Switches the UI to [source] and starts it, unless a newer play/jump
  /// supersedes it while resolving.
  Future<void> _start(PlayableSource source, int index, String label) async {
    final generation = ++_playGeneration;
    _focus.clearAutoPause();
    _gapless.invalidate();
    state = state.copyWith(
      source: source,
      queueIndex: index,
      engine: const EngineState(status: EngineStatus.loading),
      icyHistory: const [],
      clearError: true,
    );
    _lastIcy = null;
    _ensureEngineListen();

    try {
      final resolved = await _resolver.resolve(source);
      if (generation != _playGeneration) return;
      // Radio / FM resolution changes the URL shown in the UI; remote
      // resolution is internal to the engine.
      if (resolved is! RemoteTrackSource && !identical(resolved, source)) {
        state = state.copyWith(source: resolved);
      }
      try {
        await _handler.playSource(
          resolved,
          gapless: ref.read(settingsProvider).gapless,
        );
      } on FmNoStreamException {
        // The engine already published the 'fmNoStream' error state.
      }
      if (generation != _playGeneration) return;
      // Speed / skip-silence are re-applied by the engine after each source
      // change; this keeps the UI state and media session in sync.
      await setSpeed(state.speed, persist: false);
      state = state.copyWith(engine: _handler.activeEngine.state);
      unawaited(_gapless.refresh(state.source));
    } catch (e, st) {
      if (generation != _playGeneration) return;
      Log.e('PlaybackController', '$label failed', e, st);
      state = state.copyWith(
        engine: const EngineState(
          status: EngineStatus.error,
          error: EngineError.generic,
        ),
        errorKey: 'error',
      );
    }
  }

  /// The player advanced into the prefetched track on its own.
  void _onGaplessAdvance() {
    if (_queue.isEmpty) return;
    final index = _queue.nextIndex()!;
    final source = _queue.jumpTo(index)!;
    _lastIcy = null;
    state = state.copyWith(
      source: source,
      queueIndex: index,
      icyHistory: const [],
    );
    _handler.onGaplessAdvance(source);
    _recordCurrent();
    unawaited(_gapless.refresh(source));
  }

  Future<void> playPause() async {
    if (state.isPlaying) {
      await pause();
    } else {
      _focus.clearAutoPause();
      await _handler.play();
    }
  }

  /// User-initiated pause; clears any "paused automatically" bookkeeping.
  Future<void> pause() {
    _focus.clearAutoPause();
    return _handler.pause();
  }

  Future<void> stop() async {
    _focus.clearAutoPause();
    await _handler.stop();
    state = state.copyWith(clearSource: true, engine: EngineState.idle);
  }

  Future<void> seek(Duration position) => _handler.seek(position);

  Future<void> skipNext() async {
    final next = _queue.nextIndex();
    if (next == null) return;
    await _queueOps.jumpTo(next);
  }

  Future<void> skipPrevious() async {
    if (_queue.isEmpty) return;
    final position = _handler.streamEngine.position.position;
    if (position >
        const Duration(seconds: AppConstants.restartThresholdSeconds)) {
      await seek(Duration.zero);
      return;
    }
    await _queueOps.jumpTo(_queue.previousIndex()!);
  }

  /// Publishes the [PlayQueue] into UI state and re-syncs gapless prefetch.
  void _publishQueue({bool refreshGapless = true}) {
    state = state.copyWith(
      queue: List.of(_queue.items),
      queueIndex: _queue.index,
      shuffle: _queue.shuffle,
      repeat: _queue.repeat,
    );
    if (refreshGapless) unawaited(_gapless.refresh(state.source));
  }

  Future<void> playNext(PlayableSource source) => _queueOps.playNext(source);

  Future<void> addToQueue(PlayableSource source) =>
      _queueOps.addToQueue(source);

  void reorderQueue(int oldIndex, int newIndex) =>
      _queueOps.reorder(oldIndex, newIndex);

  void removeFromQueue(int index) => _queueOps.remove(index);

  void clearQueue() => _queueOps.clear();

  void toggleShuffle() => _queueOps.toggleShuffle();

  void cycleRepeat() => _queueOps.cycleRepeat();

  /// Applies [speed] to the engine. When [persist] is true (default), also
  /// writes `playbackSpeed` via [SettingsNotifier].
  Future<void> setSpeed(double speed, {bool persist = true}) async {
    state = state.copyWith(speed: speed);
    try {
      await _handler.setSpeed(speed);
    } catch (e) {
      Log.w('PlaybackController', 'setSpeed failed', e);
    }
    if (!persist) return;
    final persisted = ref.read(settingsProvider).playbackSpeed;
    if (persisted != speed) {
      await ref
          .read(settingsProvider.notifier)
          .update((s) => s.copyWith(playbackSpeed: speed));
    }
  }

  void setSleepTimer(Duration? duration) {
    if (duration == null) {
      _sleep.cancel();
      state = state.copyWith(clearSleep: true);
      return;
    }
    final ends = _sleep.start(duration, () {
      unawaited(_guarded('sleep stop', stop));
      state = state.copyWith(clearSleep: true);
    });
    state = state.copyWith(sleepEndsAt: ends);
  }
}

/// Provider for [PlaybackController] and its [PlaybackUiState].
final playbackControllerProvider =
    NotifierProvider<PlaybackController, PlaybackUiState>(
      PlaybackController.new,
    );

/// Current source identity; lists should watch this instead of full playback state.
final currentSourceKeyProvider = Provider<String?>((ref) {
  return ref.watch(playbackControllerProvider.select((s) => s.source?.key));
});

/// Whether audio is currently playing; rebuilds only when that flag flips.
final isPlayingProvider = Provider<bool>((ref) {
  return ref.watch(playbackControllerProvider.select((s) => s.isPlaying));
});

/// Position / buffered / duration ticks, straight from the engine. Only
/// progress widgets should watch this.
final playbackPositionProvider = StreamProvider<PlaybackPosition>((ref) async* {
  final engine = ref.watch(audioHandlerProvider).streamEngine;
  yield engine.position;
  yield* engine.positionStream;
});
