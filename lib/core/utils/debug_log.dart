import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Console logger. `d`/`w` are debug-only; `e` prints in debug and persists to
/// the local error log in release/profile.
abstract final class Log {
  static void d(String tag, String message) {
    if (kDebugMode) debugPrint('[$tag] $message');
  }

  static void w(
    String tag,
    String message, [
    Object? error,
    StackTrace? stack,
  ]) {
    if (!kDebugMode) return;
    debugPrint('[$tag] WARN $message${error != null ? ': $error' : ''}');
    if (stack != null) debugPrint(stack.toString());
  }

  static void e(
    String tag,
    String message, [
    Object? error,
    StackTrace? stack,
  ]) {
    if (kDebugMode) {
      debugPrint('[$tag] ERROR $message${error != null ? ': $error' : ''}');
      if (stack != null) debugPrint(stack.toString());
      return;
    }
    // Release/profile: persist to the local error log (fire-and-forget).
    unawaited(
      appendLocalErrorLog(
        tag,
        error != null ? '$message: $error' : message,
        stack,
      ),
    );
  }
}

const _maxErrorLogBytes = 256 * 1024;

/// Serializes log writes so concurrent callers never interleave or race
/// during rotation.
Future<void> _writeChain = Future<void>.value();

final _urlPattern = RegExp(r'https?://\S+');
final _fileUriPattern = RegExp(r'file://(/[^\s)\]]*)');
final _absPathPattern = RegExp(r'(?<![\w:/.\-])/(?:[\w.\-+@]+/)+([\w.\-+@]+)');

/// Strips query strings / fragments from URLs and collapses absolute file
/// paths to `<path>/basename` so logs don't leak tokens or user directories.
@visibleForTesting
String redactForLog(String s) {
  var out = s.replaceAllMapped(_urlPattern, (m) {
    final raw = m.group(0)!;
    // Keep trailing punctuation that is not part of the URL.
    final trailing = RegExp(r'[)\],.;:]+$').stringMatch(raw) ?? '';
    final urlText = raw.substring(0, raw.length - trailing.length);
    final uri = Uri.tryParse(urlText);
    if (uri == null || uri.host.isEmpty) return '<url>$trailing';
    return '${uri.scheme}://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}'
        '${uri.path}$trailing';
  });
  out = out.replaceAllMapped(
    _fileUriPattern,
    (m) => '<path>/${m.group(1)!.split('/').last}',
  );
  out = out.replaceAllMapped(_absPathPattern, (m) => '<path>/${m.group(1)}');
  return out;
}

Future<void> _rotateIfNeeded(File file) async {
  if (!await file.exists() || await file.length() <= _maxErrorLogBytes) {
    return;
  }
  final old = File('${file.path}.1');
  if (await old.exists()) await old.delete();
  await file.rename(old.path);
  await file.create();
}

Future<void> _write(String source, Object error, StackTrace? stack) async {
  try {
    final dir = await getApplicationSupportDirectory();
    final file = File('${dir.path}/error.log');
    await _rotateIfNeeded(file);
    final buffer = StringBuffer()
      ..writeln(
        '${DateTime.now().toIso8601String()} [$source] '
        '${redactForLog(error.toString())}',
      );
    if (stack != null) buffer.writeln(redactForLog(stack.toString()));
    await file.writeAsString(buffer.toString(), mode: FileMode.append);
  } catch (_) {
    // Never throw from the error logger.
  }
}

/// Appends [error] to `error.log` under the app support directory.
/// Rotates to `error.log.1` when the file exceeds 256 KB. Error and stack are
/// redacted (URL queries, absolute paths). Writes are serialized; never throws.
Future<void> appendLocalErrorLog(
  String source,
  Object error, [
  StackTrace? stack,
]) {
  _writeChain = _writeChain.then((_) => _write(source, error, stack));
  return _writeChain;
}
