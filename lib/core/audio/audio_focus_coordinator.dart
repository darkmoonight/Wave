// AudioDeviceType is flagged experimental by audio_session but is the only way
// to tell headsets from the built-in speaker.
// ignore_for_file: experimental_member_use

import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/domain/entities/app_settings.dart';

/// Reacts to audio focus, "becoming noisy" and device changes: ducks, pauses
/// and resumes according to the user's settings.
///
/// Remembers *why* playback was paused automatically so it only resumes what
/// it paused itself.
class AudioFocusCoordinator {
  AudioFocusCoordinator({
    required this.settings,
    required this.isPlaying,
    required this.pause,
    required this.resume,
    required this.setDucked,
  });

  final AppSettings Function() settings;
  final bool Function() isPlaying;
  final Future<void> Function() pause;
  final Future<void> Function() resume;
  final Future<void> Function(bool ducked) setDucked;

  StreamSubscription<void>? _noisySub;
  StreamSubscription<AudioInterruptionEvent>? _interruptionSub;
  StreamSubscription<AudioDevicesChangedEvent>? _devicesSub;
  bool _pausedByUnplug = false;
  bool _pausedByFocusLoss = false;
  bool _disposed = false;

  Future<void> attach() async {
    try {
      final session = await AudioSession.instance;
      if (_disposed) return;
      await session.configure(const AudioSessionConfiguration.music());
      if (_disposed) return;
      _noisySub = session.becomingNoisyEventStream.listen(
        (_) {
          if (settings().pauseOnHeadsetUnplug && isPlaying()) {
            _pausedByUnplug = true;
            unawaited(_guarded('pause', pause));
          }
        },
        onError: (Object e, StackTrace _) =>
            Log.w('AudioFocus', 'session stream', e),
      );
      _interruptionSub = session.interruptionEventStream.listen(
        _onInterruption,
        onError: (Object e, StackTrace _) =>
            Log.w('AudioFocus', 'session stream', e),
      );
      _devicesSub = session.devicesChangedEventStream.listen(
        _onDevicesChanged,
        onError: (Object e, StackTrace _) =>
            Log.w('AudioFocus', 'session stream', e),
      );
    } catch (e) {
      Log.w('AudioFocus', 'audio session setup failed', e);
    }
  }

  /// Forgets automatic pauses; call on any user-initiated transport action.
  void clearAutoPause() {
    _pausedByUnplug = false;
    _pausedByFocusLoss = false;
  }

  void dispose() {
    _disposed = true;
    unawaited(_noisySub?.cancel());
    unawaited(_interruptionSub?.cancel());
    unawaited(_devicesSub?.cancel());
  }

  void _onInterruption(AudioInterruptionEvent event) {
    if (event.begin) {
      switch (event.type) {
        case AudioInterruptionType.duck:
          if (settings().duckOnFocusLoss) {
            unawaited(_guarded('duck', () => setDucked(true)));
          } else {
            _pauseForFocusLoss();
          }
        case AudioInterruptionType.pause:
        case AudioInterruptionType.unknown:
          _pauseForFocusLoss();
      }
    } else {
      unawaited(_guarded('unduck', () => setDucked(false)));
      switch (event.type) {
        case AudioInterruptionType.duck:
        case AudioInterruptionType.pause:
          if (_pausedByFocusLoss) {
            _pausedByFocusLoss = false;
            unawaited(_guarded('resume', resume));
          }
        case AudioInterruptionType.unknown:
          // Focus was lost indefinitely; never resume on our own.
          _pausedByFocusLoss = false;
      }
    }
  }

  void _pauseForFocusLoss() {
    if (!isPlaying()) return;
    _pausedByFocusLoss = true;
    unawaited(_guarded('pause', pause));
  }

  void _onDevicesChanged(AudioDevicesChangedEvent event) {
    if (!_pausedByUnplug || isPlaying()) return;
    if (!settings().resumeOnHeadsetConnect) return;
    final connected = event.devicesAdded.any(
      (d) => d.isOutput && _isHeadsetType(d.type),
    );
    if (!connected) return;
    _pausedByUnplug = false;
    unawaited(_guarded('resume on headset connect', resume));
  }

  static bool _isHeadsetType(AudioDeviceType type) => switch (type) {
    AudioDeviceType.wiredHeadset ||
    AudioDeviceType.wiredHeadphones ||
    AudioDeviceType.bluetoothA2dp ||
    AudioDeviceType.bluetoothSco ||
    AudioDeviceType.bluetoothLe ||
    AudioDeviceType.usbAudio => true,
    _ => false,
  };

  Future<void> _guarded(String what, Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      Log.w('AudioFocus', '$what failed', e);
    }
  }
}
