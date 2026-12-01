import 'dart:async';

import 'package:dio/dio.dart';

/// Shared timeouts / fallback limits for multi-host API clients (VPN-safe).
abstract final class HostRacePolicy {
  static const connectTimeout = Duration(seconds: 4);
  static const sendTimeout = Duration(seconds: 4);
  static const receiveTimeout = Duration(seconds: 10);
  static const overallTimeout = Duration(seconds: 15);
  static const maxHosts = 3;
  static const parallelCount = 2;

  /// Applies short per-request Dio timeouts used by Radio / Audius clients.
  static void applyTo(Dio dio) {
    dio.options.connectTimeout = connectTimeout;
    dio.options.sendTimeout = sendTimeout;
    dio.options.receiveTimeout = receiveTimeout;
  }

  /// Dedupes [preferred] then [fallbacks], caps at [maxHosts].
  static List<String> capHosts(
    Iterable<String> preferred, {
    Iterable<String> fallbacks = const [],
    int maxHosts = HostRacePolicy.maxHosts,
  }) {
    final out = <String>[];
    for (final host in [...preferred, ...fallbacks]) {
      if (host.isEmpty || out.contains(host)) continue;
      out.add(host);
      if (out.length >= maxHosts) break;
    }
    return out;
  }
}

/// Tries [hosts] with a short parallel race, then sequential remainder.
///
/// Caps at [maxHosts]. Races the first [parallelCount] hosts for the first
/// success; on total failure of that batch, tries the rest one-by-one.
/// Aborts early when [shouldAbort] returns true (e.g. DNS failure). When
/// [shouldRetry] is set and returns false, that error is rethrown immediately.
///
/// The whole attempt is bounded by [overallTimeout] so UIs leave Loading fast
/// under VPN blackholes.
Future<T> raceHosts<T>({
  required List<String> hosts,
  required Future<T> Function(String host) call,
  bool Function(Object error)? shouldAbort,
  bool Function(Object error)? shouldRetry,
  int maxHosts = HostRacePolicy.maxHosts,
  int parallelCount = HostRacePolicy.parallelCount,
  Duration overallTimeout = HostRacePolicy.overallTimeout,
  String emptyMessage = 'No hosts available',
}) {
  final candidates = hosts.take(maxHosts).toList();
  if (candidates.isEmpty) {
    return Future.error(StateError(emptyMessage));
  }

  return _raceHostsBody(
    candidates: candidates,
    call: call,
    shouldAbort: shouldAbort,
    shouldRetry: shouldRetry,
    parallelCount: parallelCount,
    emptyMessage: emptyMessage,
  ).timeout(
    overallTimeout,
    onTimeout: () => throw DioException(
      requestOptions: RequestOptions(path: candidates.first),
      type: DioExceptionType.receiveTimeout,
      message: 'Host race overall timeout (${overallTimeout.inSeconds}s)',
    ),
  );
}

Future<T> _raceHostsBody<T>({
  required List<String> candidates,
  required Future<T> Function(String host) call,
  required bool Function(Object error)? shouldAbort,
  required bool Function(Object error)? shouldRetry,
  required int parallelCount,
  required String emptyMessage,
}) async {
  Object? lastError;
  final batchSize = parallelCount.clamp(1, candidates.length);
  final firstBatch = candidates.sublist(0, batchSize);
  final rest = candidates.sublist(batchSize);

  try {
    return await _firstSuccess(
      firstBatch.map((host) => _attempt(host, call, shouldAbort, shouldRetry)),
    );
  } on _AbortHostRace catch (e) {
    throw e.error;
  } catch (e) {
    lastError = e;
    if (shouldAbort?.call(e) == true) rethrow;
    if (shouldRetry != null && !shouldRetry(e)) rethrow;
  }

  for (final host in rest) {
    try {
      return await call(host);
    } catch (e) {
      lastError = e;
      if (shouldAbort?.call(e) == true) break;
      if (shouldRetry != null && !shouldRetry(e)) rethrow;
    }
  }

  throw lastError ?? StateError(emptyMessage);
}

Future<T> _attempt<T>(
  String host,
  Future<T> Function(String host) call,
  bool Function(Object error)? shouldAbort,
  bool Function(Object error)? shouldRetry,
) async {
  try {
    return await call(host);
  } catch (e) {
    if (shouldAbort?.call(e) == true) throw _AbortHostRace(e);
    if (shouldRetry != null && !shouldRetry(e)) throw _AbortHostRace(e);
    rethrow;
  }
}

/// Completes with the first successful future; errors only if all fail.
Future<T> _firstSuccess<T>(Iterable<Future<T>> futures) {
  final list = futures.toList();
  if (list.isEmpty) return Future.error(StateError('No futures'));

  final completer = Completer<T>();
  var remaining = list.length;
  Object? lastError;
  StackTrace? lastStack;

  for (final future in list) {
    unawaited(
      future.then(
        (value) {
          if (!completer.isCompleted) completer.complete(value);
        },
        onError: (Object error, StackTrace stack) {
          if (error is _AbortHostRace) {
            if (!completer.isCompleted) {
              completer.completeError(error, stack);
            }
            return;
          }
          lastError = error;
          lastStack = stack;
          remaining--;
          if (remaining == 0 && !completer.isCompleted) {
            completer.completeError(
              lastError ?? StateError('All hosts failed'),
              lastStack,
            );
          }
        },
      ),
    );
  }

  return completer.future;
}

final class _AbortHostRace implements Exception {
  _AbortHostRace(this.error);
  final Object error;
}
