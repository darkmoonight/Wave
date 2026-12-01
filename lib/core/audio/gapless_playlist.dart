import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:wave/core/audio/source_mapper.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/domain/entities/playable_source.dart';

/// Keeps a just_audio playlist of "current + prefetched next" for gapless
/// playback. Playlist edits are serialized so they never interleave.
class GaplessPlaylist {
  GaplessPlaylist(this._player);

  final AudioPlayer _player;
  bool _active = false;
  int? _lastIndex;
  Future<void> _ops = Future.value();

  bool get isActive => _active;

  /// Loads [source] as a one-item playlist (gapless) or a plain source.
  Future<void> load(AudioSource source, {required bool gapless}) async {
    _lastIndex = null;
    _active = false;
    if (gapless) {
      _active = true;
      _lastIndex = 0;
      await _player.setAudioSources([source], initialIndex: 0);
    } else {
      await _player.setAudioSource(source);
    }
  }

  void reset() {
    _active = false;
    _lastIndex = null;
  }

  /// Replaces whatever follows the current item with [next] (or nothing).
  /// Only track sources are queued; radio/FM streams are never prefetched.
  Future<void> setNext(PlayableSource? next) {
    return _enqueue(() async {
      if (!_active) return;
      final current = _player.currentIndex ?? 0;
      while (_player.audioSources.length > current + 1) {
        await _player.removeAudioSourceAt(_player.audioSources.length - 1);
      }
      if (next is LocalTrackSource || next is RemoteTrackSource) {
        await _player.addAudioSource(SourceMapper.toAudioSource(next!));
      }
    });
  }

  /// Returns true when [index] means the player moved on to the prefetched
  /// item by itself; finished items are then dropped from the playlist.
  bool handleIndexChange(int? index) {
    if (!_active || index == null) return false;
    final last = _lastIndex;
    _lastIndex = index;
    if (last == null || index <= last) return false;
    unawaited(
      _enqueue(() async {
        while ((_player.currentIndex ?? 0) > 0) {
          await _player.removeAudioSourceAt(0);
        }
      }),
    );
    return true;
  }

  Future<void> _enqueue(Future<void> Function() op) {
    _ops = _ops.then((_) async {
      try {
        await op();
      } catch (e) {
        Log.w('GaplessPlaylist', 'playlist op failed', e);
      }
    });
    return _ops;
  }
}
