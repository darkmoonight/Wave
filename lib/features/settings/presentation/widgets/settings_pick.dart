import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/domain/entities/app_settings.dart';
import 'package:wave/features/settings/presentation/widgets/selection_dialog.dart';
import 'package:wave/features/settings/presentation/widgets/settings_save_actions.dart';

/// Opens a [showSelectionDialog] and saves the choice through [apply].
Future<void> pickSetting<T>(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required IconData icon,
  required List<T> items,
  required T current,
  required String Function(T) label,
  required AppSettings Function(AppSettings settings, T value) apply,
  bool enableSearch = false,
  Widget? Function(T)? leading,
  Future<void> Function(T value)? afterSave,
}) {
  final actions = SettingsSaveActions(ref);
  return showSelectionDialog<T>(
    context: context,
    title: title,
    icon: icon,
    items: items,
    currentValue: current,
    itemBuilder: label,
    leadingBuilder: leading,
    enableSearch: enableSearch,
    onSelected: (value) => runGuarded(() async {
      await actions.save((s) => apply(s, value));
      await afterSave?.call(value);
    }, tag: 'SettingsPick'),
  );
}
