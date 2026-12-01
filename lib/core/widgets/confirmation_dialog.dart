import 'package:material_ui/material_ui.dart';
import 'package:wave/i18n/tr.dart';

/// Simple confirmation dialog with cancel / confirm actions.
Future<bool> showConfirmationDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel ?? 'cancel'.tr),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel ?? 'confirm'.tr),
        ),
      ],
    ),
  );
  return result ?? false;
}
