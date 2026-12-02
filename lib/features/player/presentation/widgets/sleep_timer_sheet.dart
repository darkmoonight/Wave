import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/utils/navigation_helper.dart';
import 'package:wave/core/utils/responsive_utils.dart';
import 'package:wave/core/widgets/modal_sheet_drag_handle.dart';
import 'package:wave/features/player/application/player_notifiers.dart';
import 'package:wave/i18n/tr.dart';

/// Shows the sleep timer picker.
Future<void> showSleepTimerSheet(BuildContext context) =>
    NavigationHelper.showModalSheet<void>(
      context: context,
      child: const SleepTimerSheet(),
    );

/// Sheet for starting or cancelling the sleep timer.
class SleepTimerSheet extends ConsumerWidget {
  const SleepTimerSheet({super.key});

  static const _minutes = [5, 10, 15, 30, 45, 60, 90];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(playbackControllerProvider.notifier);
    final endsAt = ref.watch(
      playbackControllerProvider.select((s) => s.sleepEndsAt),
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spacingL,
          0,
          AppConstants.spacingL,
          AppConstants.spacingL,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ModalSheetDragHandle(
                isMobile: ResponsiveUtils.isMobile(context),
              ),
            ),
            Text(
              'sleepTimer'.tr,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (endsAt != null)
              Padding(
                padding: const EdgeInsets.only(top: AppConstants.spacingS),
                child: _Countdown(endsAt: endsAt),
              ),
            const SizedBox(height: AppConstants.spacingL),
            Wrap(
              spacing: AppConstants.spacingS,
              runSpacing: AppConstants.spacingS,
              children: [
                for (final m in _minutes)
                  ActionChip(
                    avatar: const Icon(IconsaxPlusLinear.timer_1, size: 18),
                    label: Text(t.minutes_value(m: m)),
                    onPressed: () {
                      controller.setSleepTimer(Duration(minutes: m));
                      NavigationHelper.back(context);
                    },
                  ),
              ],
            ),
            if (endsAt != null) ...[
              const SizedBox(height: AppConstants.spacingL),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: () {
                    controller.setSleepTimer(null);
                    NavigationHelper.back(context);
                  },
                  icon: const Icon(IconsaxPlusLinear.close_circle),
                  label: Text('cancelTimer'.tr),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Countdown extends StatefulWidget {
  const _Countdown({required this.endsAt});

  final DateTime endsAt;

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  Timer? _timer;
  late Duration _left;

  @override
  void initState() {
    super.initState();
    _left = _remaining();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _left = _remaining());
    });
  }

  @override
  void didUpdateWidget(covariant _Countdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.endsAt != widget.endsAt) {
      _left = _remaining();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Duration _remaining() {
    final left = widget.endsAt.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      t.time_remaining_value(time: formatDuration(_left)),
      style: TextStyle(color: Theme.of(context).colorScheme.primary),
    );
  }
}
