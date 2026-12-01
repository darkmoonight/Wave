import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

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
      } catch (_) {
        return InternetCheckResult(option: option, isSuccess: false);
      }
    },
  );
}

/// Live online/offline status. Emits `false` immediately when every interface
/// is `none`, otherwise re-probes internet reachability. Distinct values only.
final connectivityProvider = Provider<Connectivity>((ref) => Connectivity());

final isOnlineProvider = StreamProvider<bool>((ref) {
  final connectivity = ref.watch(connectivityProvider);
  final internet = _createIpProbeConnection();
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
      final online = await internet.hasInternetAccess;
      if (mySeq == seq) await emit(online);
    } catch (e) {
      // leave last known; do not crash the provider
    }
  }

  unawaited(
    connectivity.checkConnectivity().then(refresh).catchError((Object _) {}),
  );

  final sub = connectivity.onConnectivityChanged.listen(
    refresh,
    onError: (Object _) {},
  );

  ref.onDispose(() {
    sub.cancel();
    controller.close();
  });

  return controller.stream;
});

/// Synchronous snapshot of [isOnlineProvider]; defaults to `true` while loading.
bool watchIsOnline(WidgetRef ref) =>
    ref.watch(isOnlineProvider).asData?.value ?? true;
