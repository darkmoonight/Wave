import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:wave/core/audio/playback_engine.dart';
import 'package:wave/core/audio/stream_engine.dart';
import 'package:wave/core/network/validating_image_cache.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/domain/entities/app_settings.dart';
import 'package:wave/domain/entities/playable_source.dart';

/// Thrown when an FM preset/frequency has no stream bound to it.
class FmNoStreamException implements Exception {
  const FmNoStreamException();

  @override
  String toString() => EngineError.fmNoStream.messageKey;
}

/// audio_service handler that plays every source through [StreamEngine].
class WaveAudioHandler extends BaseAudioHandler with SeekHandler {
  WaveAudioHandler({
    required StreamEngine streamEngine,
    required this._artworkCache,
  }) : _stream = streamEngine {
    // Lives as long as the handler, which owns [_stream].
    unawaited(
      _stream.stateStream
          .listen(
            _onEngineState,
            onError: (Object e, StackTrace st) =>
                Log.e('WaveAudioHandler', 'engine state stream error', e, st),
          )
          .asFuture<void>(),
    );
  }

  final StreamEngine _stream;
  final CacheManager _artworkCache;

  PlayableSource? _current;
  Duration? _lastPublishedDuration;
  String? _lastPublishedIcy;

  /// Wired by [PlaybackController] so media-session / headset actions work.
  Future<void> Function()? onSkipNext;
  Future<void> Function()? onSkipPrevious;
  Future<void> Function()? onPlayRequested;

  PlaybackEngine get activeEngine => _stream;

  /// The concrete just_audio engine (equalizer, ducking, gapless, crossfade).
  StreamEngine get streamEngine => _stream;

  /// Starts [source]. With [gapless], track sources are loaded into a playlist
  /// so a following track can be appended via [setGaplessNext].
  Future<void> playSource(PlayableSource source, {bool gapless = false}) async {
    await _stream.stop();
    _current = source;
    _lastPublishedDuration = null;
    _lastPublishedIcy = null;
    _publishMediaItem(source);

    if (source is FmSource) {
      final url = source.station.streamUrl;
      if (url == null || url.isEmpty) {
        _stream.failWith(EngineError.fmNoStream);
        throw const FmNoStreamException();
      }
    }
    await _stream.play(source, gapless: gapless);
  }

  /// Updates the media session after a gapless transition to [source].
  void onGaplessAdvance(PlayableSource source) {
    _current = source;
    _lastPublishedDuration = null;
    _lastPublishedIcy = null;
    _publishMediaItem(source);
  }

  /// Queues (or clears, when null) the track that follows the current one.
  Future<void> setGaplessNext(PlayableSource? next) =>
      _stream.setGaplessNext(next);

  /// Applies persisted audio settings (speed, skip silence, equalizer, ...).
  Future<void> applySettings(AppSettings settings) =>
      _stream.applySettings(settings);

  @override
  Future<void> setSpeed(double speed) async {
    await _stream.setSpeed(speed);
  }

  Future<void> setSkipSilenceEnabled(bool enabled) async {
    await _stream.setSkipSilenceEnabled(enabled);
  }

  /// Publishes [source] immediately; remote art is resolved to a local file
  /// asynchronously so broken hosts never reach audio_service's HTTP loader.
  void _publishMediaItem(PlayableSource source) {
    mediaItem.add(
      _toMediaItem(source, artUri: _localArtUri(source.artworkUri)),
    );
    unawaited(_resolveRemoteArt(source));
  }

  MediaItem _toMediaItem(PlayableSource source, {Uri? artUri}) {
    final extras = <String, dynamic>{
      'kind': switch (source) {
        LocalTrackSource() => 'local',
        RemoteTrackSource() => 'remote',
        InternetRadioSource() => 'radio',
        FmSource() => 'fm',
      },
    };
    return MediaItem(
      id: source.key,
      title: source.displayTitle,
      artist: source.displaySubtitle,
      artUri: artUri,
      isLive: source is InternetRadioSource || source is FmSource,
      extras: extras,
    );
  }

  /// File artwork only — remote URLs are prefetched via the artwork cache.
  static Uri? _localArtUri(Uri? uri) {
    if (uri == null) return null;
    if (uri.isScheme('file')) return uri;
    return null;
  }

  Future<void> _resolveRemoteArt(PlayableSource source) async {
    final uri = source.artworkUri;
    if (uri == null || !isDecodableNetworkImageUri(uri)) return;
    try {
      final file = await _artworkCache
          .getSingleFile(uri.toString())
          .timeout(const Duration(seconds: 10));
      if (_current?.key != source.key) return;
      final current = mediaItem.value;
      if (current == null || current.id != source.key) return;
      // Patch art only so ICY title / duration updates are preserved.
      mediaItem.add(current.copyWith(artUri: Uri.file(file.path)));
    } catch (e) {
      // Leave artUri null; the notification stays without cover art.
      Log.w('WaveAudioHandler', 'art resolve failed', e);
    }
  }

  void _onEngineState(EngineState state) {
    final playing = state.isPlaying;
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
          MediaControl.stop,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
          MediaAction.skipToNext,
          MediaAction.skipToPrevious,
        },
        playing: playing,
        processingState: switch (state.status) {
          EngineStatus.idle => AudioProcessingState.idle,
          EngineStatus.loading => AudioProcessingState.loading,
          EngineStatus.buffering => AudioProcessingState.buffering,
          EngineStatus.playing ||
          EngineStatus.paused => AudioProcessingState.ready,
          EngineStatus.error => AudioProcessingState.error,
        },
        updatePosition: state.position,
        bufferedPosition: state.buffered ?? Duration.zero,
        speed: state.speed,
      ),
    );

    final item = mediaItem.value;
    if (item == null) return;

    final icy = state.icyTitle;
    final duration = state.duration;
    var next = item;
    var changed = false;
    if (icy != null && icy.isNotEmpty && icy != _lastPublishedIcy) {
      _lastPublishedIcy = icy;
      next = next.copyWith(displayTitle: icy);
      changed = true;
    }
    if (duration != null && duration != _lastPublishedDuration) {
      _lastPublishedDuration = duration;
      next = next.copyWith(duration: duration);
      changed = true;
    }
    if (changed) mediaItem.add(next);
  }

  @override
  Future<void> play() async {
    final custom = onPlayRequested;
    if (custom != null) {
      await custom();
      return;
    }
    final current = _current;
    if (current == null) return;
    if (_stream.state.status == EngineStatus.paused) {
      await _stream.resume();
    } else {
      await playSource(current);
    }
  }

  @override
  Future<void> pause() => _stream.pause();

  @override
  Future<void> stop() async {
    await _stream.stop();
    _current = null;
    await super.stop();
  }

  @override
  Future<void> seek(Duration position) => _stream.seek(position);

  @override
  Future<void> skipToNext() async {
    final custom = onSkipNext;
    if (custom != null) {
      await custom();
      return;
    }
  }

  @override
  Future<void> skipToPrevious() async {
    final custom = onSkipPrevious;
    if (custom != null) {
      await custom();
      return;
    }
  }
}

/// Creates and initializes [WaveAudioHandler] with the stream engine.
Future<WaveAudioHandler> createWaveAudioHandler({
  required CacheManager artworkCache,
  AppSettings? settings,
}) async {
  // The engine builds its equalizer + AudioPipeline before the AudioPlayer.
  final stream = StreamEngine();
  await stream.init(settings: settings);
  return WaveAudioHandler(streamEngine: stream, artworkCache: artworkCache);
}
