import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/core/network/connectivity_service.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/domain/entities/playable_source.dart';

/// Asks the user before the first network stream is played over mobile data.
///
/// The confirmation UI is injected via [confirm] (set once from the app shell,
/// which owns a `BuildContext`); once the user agrees, the guard stays open for
/// the rest of the session so the dialog is never repeated.
class MeteredGuard {
  MeteredGuard({required this._connectivity});

  final Connectivity _connectivity;

  /// Shows the confirmation dialog; resolves to `true` when the user agrees.
  Future<bool> Function()? confirm;

  bool _allowedThisSession = false;
  Future<bool>? _pending;

  /// Whether [source] streams over the network.
  static bool usesNetwork(PlayableSource source) => switch (source) {
    LocalTrackSource() => false,
    RemoteTrackSource() => true,
    InternetRadioSource() => true,
    FmSource() => true,
  };

  /// Returns `true` when playback may proceed.
  ///
  /// When [interactive] is `false` the user is never prompted: the result is
  /// `false` if a confirmation would have been required (used for silent
  /// prefetching of the next gapless track).
  Future<bool> check(
    PlayableSource source, {
    required bool warningEnabled,
    bool interactive = true,
  }) async {
    if (!warningEnabled || _allowedThisSession || !usesNetwork(source)) {
      return true;
    }
    if (!await _isOnMobileData()) return true;
    if (!interactive) return false;

    final prompt = confirm;
    if (prompt == null) return true;
    // Collapse concurrent requests (e.g. rapid taps) into one dialog.
    final result = await (_pending ??= prompt().whenComplete(
      () => _pending = null,
    ));
    if (result) _allowedThisSession = true;
    return result;
  }

  Future<bool> _isOnMobileData() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return results.contains(ConnectivityResult.mobile) &&
          !results.contains(ConnectivityResult.wifi) &&
          !results.contains(ConnectivityResult.ethernet);
    } catch (e) {
      Log.w('MeteredGuard', 'connectivity check failed', e);
      return false;
    }
  }
}

/// Guard that asks before streaming over metered data; see [MeteredGuard].
final meteredGuardProvider = Provider<MeteredGuard>(
  (ref) => MeteredGuard(connectivity: ref.watch(connectivityProvider)),
);
