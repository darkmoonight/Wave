import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wave/core/utils/debug_log.dart';

/// Result of requesting the runtime permissions the app needs.
class AppPermissions {
  const AppPermissions({required this.audio, required this.notification});

  final bool audio;
  final bool notification;
}

/// Wraps platform runtime-permission requests (audio library, notifications).
class PermissionService {
  const PermissionService();

  bool get _isMobile => Platform.isAndroid || Platform.isIOS;

  /// Requests audio + notification access. Desktop platforms need neither, so
  /// they report both as granted. Returns null when the request itself fails.
  Future<AppPermissions?> requestAppPermissions() async {
    if (!_isMobile) {
      return const AppPermissions(audio: true, notification: true);
    }
    try {
      var audio = await Permission.audio.request();
      if (!audio.isGranted && Platform.isAndroid) {
        audio = await Permission.storage.request();
      }
      final notif = await Permission.notification.request();
      return AppPermissions(
        audio: audio.isGranted,
        notification: notif.isGranted,
      );
    } catch (e, st) {
      Log.w('Permissions', 'request failed', e, st);
      return null;
    }
  }
}

/// Provides the [PermissionService].
final permissionServiceProvider = Provider<PermissionService>(
  (ref) => const PermissionService(),
);
