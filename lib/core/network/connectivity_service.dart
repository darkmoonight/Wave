import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:wave/core/utils/debug_log.dart';

/// Probes reachability of IP-literal endpoints so a broken DNS is not reported
/// as "offline". Uses raw TCP connects (no TLS hostname checks).
InternetConnection _createIpProbeConnection() {
  return InternetConnection.createInstance(
    useDefaultOptions: false,
    customCheckOptions: [
      InternetCheckOption(uri: Uri.parse('https://1.1.1.1')),
      InternetCheckOption(uri: Uri.parse('https://8.8.8.8')),
    ],
    customConnectivityCheck: (option) async {
      try {
        final port = option.uri.hasPort && option.uri.port != 0
            ? option.uri.port
            : 443;
        final socket = await Socket.connect(
          option.uri.host,
          port,
          timeout: const Duration(seconds: 3),
        );
        socket.destroy();
        return InternetCheckResult(option: option, isSuccess: true);
      } catch (e) {
        Log.w('Connectivity', 'probe connect failed', e);
        return InternetCheckResult(option: option, isSuccess: false);
      }
    },
  );
}

/// Platform connectivity plugin instance.
final connectivityProvider = Provider<Connectivity>((ref) => Connectivity());

/// Reachability probe: resolves `true` when the internet is reachable.
/// Override in tests to drive [isOnlineProvider] without sockets.
typedef InternetProbe = Future<bool> Function();

/// Default [InternetProbe] using IP-based connection checks.
final internetProbeProvider = Provider<InternetProbe>((ref) {
  final internet = _createIpProbeConnection();
  ref.onDispose(internet.dispose);
  return () => internet.hasInternetAccess;
});

/// Live online/offline status. Emits `false` immediately when every interface
/// is `none`, otherwise re-probes internet reachability. Distinct values only.
final isOnlineProvider = StreamProvider<bool>((ref) {
  final connectivity = ref.watch(connectivityProvider);
  final probe = ref.watch(internetProbeProvider);
  final controller = StreamController<bool>();
  bool? last;
  var seq = 0;

  Future<void> emit(bool online) async {
    if (controller.isClosed || online == last) return;
    last = online;
    controller.add(online);
  }

  Future<void> refresh(List<ConnectivityResult> results) async {
    final mySeq = ++seq;
    try {
      if (results.every((r) => r == ConnectivityResult.none)) {
        if (mySeq == seq) await emit(false);
        return;
      }
      final online = await probe();
      if (mySeq == seq) await emit(online);
    } catch (e, st) {
      // Leave last known; do not crash the provider.
      Log.e('Connectivity', 'refresh failed', e, st);
    }
  }

  unawaited(
    connectivity.checkConnectivity().then(refresh).catchError((
      Object e,
      StackTrace st,
    ) {
      Log.e('Connectivity', 'initial check failed', e, st);
    }),
  );

  final sub = connectivity.onConnectivityChanged.listen(
    refresh,
    onError: (Object e, StackTrace st) {
      Log.e('Connectivity', 'connectivity stream error', e, st);
    },
  );

  ref.onDispose(() {
    unawaited(sub.cancel());
    unawaited(controller.close());
  });

  return controller.stream;
});

/// Synchronous snapshot of [isOnlineProvider]; defaults to `true` while loading.
bool watchIsOnline(WidgetRef ref) =>
    ref.watch(isOnlineProvider).asData?.value ?? true;
