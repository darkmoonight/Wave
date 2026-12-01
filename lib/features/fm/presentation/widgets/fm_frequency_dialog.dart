import 'package:material_ui/material_ui.dart';
import 'package:wave/features/fm/application/fm_notifiers.dart';
import 'package:wave/i18n/tr.dart';

/// Asks for a frequency in MHz; returns the snapped value in kHz.
Future<int?> showFmFrequencyDialog(
  BuildContext context, {
  required int currentKhz,
  required FmBand band,
  required int stepKhz,
}) {
  return showDialog<int>(
    context: context,
    builder: (context) => _FmFrequencyDialog(
      currentKhz: currentKhz,
      band: band,
      stepKhz: stepKhz,
    ),
  );
}

class _FmFrequencyDialog extends StatefulWidget {
  const _FmFrequencyDialog({
    required this.currentKhz,
    required this.band,
    required this.stepKhz,
  });

  final int currentKhz;
  final FmBand band;
  final int stepKhz;

  @override
  State<_FmFrequencyDialog> createState() => _FmFrequencyDialogState();
}

class _FmFrequencyDialogState extends State<_FmFrequencyDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: formatFmMhz(widget.currentKhz),
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final mhz = double.tryParse(_controller.text.replaceAll(',', '.'));
    if (mhz == null) {
      setState(() => _error = 'invalidFrequency'.tr);
      return;
    }
    final khz = (mhz * 1000).round();
    if (khz < widget.band.minKhz || khz > widget.band.maxKhz) {
      setState(() => _error = 'invalidFrequency'.tr);
      return;
    }
    Navigator.of(context).pop(widget.band.snap(khz, widget.stepKhz));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('enterFrequency'.tr),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          suffixText: 'unitMhz'.tr,
          helperText:
              '${formatFmMhz(widget.band.minKhz)} – ${formatFmMhz(widget.band.maxKhz)}',
          errorText: _error,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('cancel'.tr),
        ),
        FilledButton(onPressed: _submit, child: Text('confirm'.tr)),
      ],
    );
  }
}
