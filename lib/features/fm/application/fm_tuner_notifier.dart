import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/domain/entities/fm_station.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/domain/repositories/fm_repository.dart';
import 'package:wave/features/fm/application/fm_notifiers.dart';

/// Outcome of a tuner action that may start playback.
enum FmPlayResult {
  /// Playback started, was toggled, or nothing needed to be played.
  done,

  /// No stream is bound to the dial frequency; the UI should offer binding.
  needsBinding,
}

/// Dial position and the station metadata known for it.
class FmTunerState {
  const FmTunerState({
    required this.khz,
    this.rds,
    this.stationName,
    this.streamUuid,
    this.streamUrl,
  });

  final int khz;
  final String? rds;
  final String? stationName;
  final String? streamUuid;
  final String? streamUrl;

  /// Snapshot of the dial as an [FmStation] (for playback / saving presets).
  FmStation get station => FmStation(
    frequencyKhz: khz,
    name: stationName,
    rdsPs: rds,
    radioBrowserUuid: streamUuid,
    streamUrl: streamUrl,
  );
}

/// Owns tuner power, tuning, seek, RDS updates and FM playback for the
/// FM screen. The tuner is powered on while the provider is listened to.
class FmTunerNotifier extends Notifier<FmTunerState> {
  static const _defaultKhz = 101700;

  late FmRepository _repo;

  @override
  FmTunerState build() {
    final repo = ref.read(fmRepositoryProvider);
    _repo = repo;
    final (region, stepKhz) = ref.watch(
      settingsProvider.select((s) => (s.fmRegion, s.fmStepKhz)),
    );
    final khz = FmBand.byId(region).snap(_defaultKhz, stepKhz);

    unawaited(
      Future<void>.sync(repo.powerOn).catchError((Object e, StackTrace st) {
        Log.e('FmTuner', 'powerOn failed', e, st);
      }),
    );
    final sub = repo.rdsUpdates().listen(
      (s) {
        state = FmTunerState(
          khz: state.khz,
          rds: s.rdsPs ?? s.name,
          stationName: s.name,
          streamUuid: state.streamUuid,
          streamUrl: state.streamUrl,
        );
      },
      onError: (Object e, StackTrace st) {
        Log.e('FmTuner', 'rdsUpdates error', e, st);
      },
    );
    ref.onDispose(() {
      unawaited(sub.cancel());
      unawaited(repo.powerOff());
    });
    return FmTunerState(khz: khz);
  }

  FmTunerState _withKnown(FmTunerState s, FmStation? known) => FmTunerState(
    khz: s.khz,
    rds: s.rds,
    stationName: known?.name ?? s.stationName,
    streamUuid: known?.radioBrowserUuid,
    streamUrl: known?.streamUrl,
  );

  bool get _fmIsActive {
    final source = ref.read(playbackControllerProvider).source;
    return source is FmSource && source.station.frequencyKhz == state.khz;
  }

  /// Moves the dial without touching the tuner (while the user drags).
  void previewFrequency(int khz) {
    state = FmTunerState(
      khz: khz,
      rds: state.rds,
      stationName: state.stationName,
      streamUuid: state.streamUuid,
      streamUrl: state.streamUrl,
    );
  }

  /// Tunes to [khz]; resumes FM playback when FM is already playing.
  Future<FmPlayResult> tune(int khz, {String? name, FmStation? known}) async {
    state = _withKnown(FmTunerState(khz: khz, stationName: name), known);
    await _repo.tune(khz);
    if (!ref.mounted) return FmPlayResult.done;
    if (known == null) {
      final found = await _repo.lookup(khz);
      if (!ref.mounted || state.khz != khz) return FmPlayResult.done;
      state = _withKnown(state, found);
    }
    final playback = ref.read(playbackControllerProvider);
    if (playback.source is FmSource && playback.isPlaying) return play();
    return FmPlayResult.done;
  }

  /// Plays the dial frequency, looking up a stream when none is bound yet.
  Future<FmPlayResult> play() async {
    await _repo.tune(state.khz);
    if (!ref.mounted) return FmPlayResult.done;
    var station = state.station;
    if ((station.streamUrl ?? '').isEmpty) {
      final found = await _repo.lookup(state.khz);
      if (!ref.mounted) return FmPlayResult.done;
      if (found != null && (found.streamUrl ?? '').isNotEmpty) {
        state = _withKnown(state, found);
        station = state.station;
      } else {
        return FmPlayResult.needsBinding;
      }
    }
    await ref.read(playbackControllerProvider.notifier).play(FmSource(station));
    return FmPlayResult.done;
  }

  Future<FmPlayResult> playPause() async {
    if (_fmIsActive) {
      await ref.read(playbackControllerProvider.notifier).playPause();
      return FmPlayResult.done;
    }
    return play();
  }

  /// Seeks to the next station up or down the band.
  Future<FmPlayResult> seek({required bool up}) async {
    final found = await _repo.seek(up: up);
    if (found == null || !ref.mounted) return FmPlayResult.done;
    return tune(found.frequencyKhz, name: found.name, known: found);
  }

  /// Applies a stream the user bound to [targetKhz]; starts playback when it
  /// is still the dial frequency.
  Future<FmPlayResult> onStreamBound(int targetKhz, FmStation bound) async {
    if (targetKhz != state.khz) return FmPlayResult.done;
    state = _withKnown(state, bound);
    return play();
  }
}

/// Provider for [FmTunerNotifier]; disposed when the FM screen closes.
final fmTunerProvider =
    NotifierProvider.autoDispose<FmTunerNotifier, FmTunerState>(
      FmTunerNotifier.new,
    );
