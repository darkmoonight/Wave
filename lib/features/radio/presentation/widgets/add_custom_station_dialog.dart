import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/utils/show_snack_bar.dart';
import 'package:wave/features/radio/application/radio_notifiers.dart';
import 'package:wave/i18n/tr.dart';

/// Prompts for a station name + stream URL and stores it as a favorite.
Future<void> showAddCustomStationDialog(BuildContext context) =>
    showDialog<void>(
      context: context,
      builder: (_) => const AddCustomStationDialog(),
    );

/// Dialog for adding a custom radio station by stream URL.
class AddCustomStationDialog extends ConsumerStatefulWidget {
  const AddCustomStationDialog({super.key});

  @override
  ConsumerState<AddCustomStationDialog> createState() =>
      _AddCustomStationDialogState();
}

class _AddCustomStationDialogState
    extends ConsumerState<AddCustomStationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _url = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _url.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(radioRepositoryProvider)
          .addCustomStation(name: _name.text.trim(), url: _url.text.trim());
      if (!mounted) return;
      ref.invalidate(radioFavoritesProvider);
      Navigator.of(context).pop();
      showSnackBar('stationAdded'.tr);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('addCustomStation'.tr),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              autofocus: true,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: 'stationName'.tr),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'fieldRequired'.tr : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _url,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(labelText: 'streamUrl'.tr),
              validator: (v) {
                final uri = Uri.tryParse((v ?? '').trim());
                final ok =
                    uri != null &&
                    (uri.isScheme('http') || uri.isScheme('https')) &&
                    uri.host.isNotEmpty;
                return ok ? null : 'invalidUrl'.tr;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text('cancel'.tr),
        ),
        FilledButton(
          onPressed: _saving
              ? null
              : () => unawaitedGuarded(_save, tag: 'AddCustomStation'),
          child: Text('save'.tr),
        ),
      ],
    );
  }
}
