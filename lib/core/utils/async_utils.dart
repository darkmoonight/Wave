import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/core/utils/show_snack_bar.dart';
import 'package:wave/i18n/tr.dart';

/// Runs [action], logging and surfacing any error as a snack bar instead of
/// letting it escape as an unhandled async exception.
Future<void> runGuarded(
  Future<void> Function() action, {
  String tag = 'ui',
}) async {
  try {
    await action();
  } catch (e, st) {
    Log.e(tag, 'action failed', e, st);
    showSnackBar('error'.tr, isError: true);
  }
}

/// Fire-and-forget variant of [runGuarded] for sync UI callbacks.
void unawaitedGuarded(Future<void> Function() action, {String tag = 'ui'}) {
  // ignore: discarded_futures
  runGuarded(action, tag: tag);
}
