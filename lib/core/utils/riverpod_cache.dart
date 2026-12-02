import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Riverpod [Ref] helpers for caching auto-dispose providers.
extension CacheForExtension on Ref {
  /// Keeps an auto-dispose provider alive for [duration] after creation.
  void cacheFor(Duration duration) {
    final link = keepAlive();
    final timer = Timer(duration, link.close);
    onDispose(timer.cancel);
  }
}
