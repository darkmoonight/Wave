import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/network/network_error.dart';
import 'package:wave/core/theme/theme_text.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/utils/show_snack_bar.dart';
import 'package:wave/core/widgets/app_back_button.dart';
import 'package:wave/core/widgets/artwork_image.dart';
import 'package:wave/core/widgets/async_state_views.dart';
import 'package:wave/core/widgets/skeletons.dart';
import 'package:wave/core/widgets/confirmation_dialog.dart';
import 'package:wave/core/widgets/list_empty.dart';
import 'package:wave/core/widgets/section_header.dart';
import 'package:wave/domain/entities/history_entry.dart';
import 'package:wave/features/history/application/history_notifiers.dart';
import 'package:wave/i18n/tr.dart';

/// Play history grouped loosely by recency, plus top tracks / stations.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  Future<void> _clear(BuildContext context, WidgetRef ref) async {
    final ok = await showConfirmationDialog(
      context,
      title: 'clearHistory'.tr,
      message: 'clearHistoryMessage'.tr,
    );
    if (!ok || !context.mounted) return;
    await ref.read(historyRepositoryProvider).clear();
    if (!context.mounted) return;
    ref.invalidate(historyProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyItemsProvider);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: const AppBackButton(),
        centerTitle: true,
        title: Text(
          'history'.tr,
          style: ThemeText.appBarTitle(Theme.of(context)),
        ),
        actions: [
          IconButton(
            tooltip: 'clearHistory'.tr,
            icon: const Icon(IconsaxPlusLinear.trash),
            onPressed: () =>
                unawaitedGuarded(() => _clear(context, ref), tag: 'History'),
          ),
        ],
      ),
      body: SafeArea(
        child: history.when(
          loading: () => const SkeletonList(),
          error: (e, _) => ErrorRetryStateView(
            message: userErrorMessage(e),
            onRetry: () => ref.invalidate(historyProvider),
          ),
          data: (items) => items.isEmpty
              ? ListEmpty(
                  text: 'emptyHistory'.tr,
                  icon: IconsaxPlusLinear.clock,
                )
              : _HistoryList(items: items),
        ),
      ),
    );
  }
}

class _HistoryList extends ConsumerWidget {
  const _HistoryList({required this.items});

  final List<HistoryItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingXXL),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        return switch (item) {
          HistoryHeaderItem(:final titleKey) => SectionHeader(
            title: titleKey.tr,
          ),
          HistoryRowItem(:final row, :final trailing) => _Row(
            row: row,
            trailing: trailing,
            onTap: () => unawaitedGuarded(() async {
              final ok = await ref.read(historyPlayerProvider)(row);
              if (!context.mounted) return;
              if (!ok) showSnackBar('cannotReplay'.tr, isInfo: true);
            }, tag: 'History'),
          ),
        };
      },
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.row, required this.onTap, this.trailing});

  final HistoryEntry row;
  final VoidCallback onTap;
  final String? trailing;

  IconData get _icon => switch (row.sourceKind) {
    'radio' => IconsaxPlusLinear.radio,
    'fm' => IconsaxPlusLinear.radar_2,
    'remote' => IconsaxPlusLinear.global,
    _ => IconsaxPlusLinear.music,
  };

  @override
  Widget build(BuildContext context) {
    final artwork = row.artworkUri == null
        ? null
        : Uri.tryParse(row.artworkUri!);
    return ListTile(
      onTap: onTap,
      leading: ArtworkImage(
        uri: artwork,
        id: '${row.sourceKind}:${row.sourceId}',
        size: 44,
        icon: _icon,
      ),
      title: Text(
        row.title ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        row.subtitle ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: trailing == null ? null : Text(trailing!),
    );
  }
}
