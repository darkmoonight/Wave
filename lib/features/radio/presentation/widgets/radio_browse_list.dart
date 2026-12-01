import 'dart:async';

import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/network/connectivity_service.dart';
import 'package:wave/core/network/network_error.dart';
import 'package:wave/core/widgets/async_state_views.dart';
import 'package:wave/core/widgets/list_empty.dart';
import 'package:wave/core/widgets/search_field.dart';
import 'package:wave/core/widgets/skeletons.dart';
import 'package:wave/i18n/tr.dart';

/// One browsable row (country, language or tag).
class BrowseEntry {
  const BrowseEntry({
    required this.name,
    required this.count,
    required this.onTap,
    this.leading,
  });

  final String name;
  final int count;
  final VoidCallback onTap;
  final Widget? leading;
}

/// Filterable list of [BrowseEntry] rows backed by an [AsyncValue].
class RadioBrowseList extends StatefulWidget {
  const RadioBrowseList({
    super.key,
    required this.entries,
    required this.onRetry,
    this.fallbackIcon = IconsaxPlusLinear.category,
  });

  final AsyncValue<List<BrowseEntry>> entries;
  final VoidCallback onRetry;
  final IconData fallbackIcon;

  @override
  State<RadioBrowseList> createState() => _RadioBrowseListState();
}

class _RadioBrowseListState extends State<RadioBrowseList> {
  static const _debounce = Duration(milliseconds: 150);

  final _controller = TextEditingController();
  Timer? _debounceTimer;
  String _query = '';

  /// Entries paired with lowercase names, rebuilt only when the data changes.
  List<BrowseEntry>? _indexedSource;
  List<(BrowseEntry, String)> _indexed = const [];

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String text) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounce, () {
      if (!mounted) return;
      final next = text.trim().toLowerCase();
      if (next != _query) setState(() => _query = next);
    });
  }

  List<(BrowseEntry, String)> _indexFor(List<BrowseEntry> all) {
    if (!identical(_indexedSource, all)) {
      _indexedSource = all;
      _indexed = [for (final e in all) (e, e.name.toLowerCase())];
    }
    return _indexed;
  }

  @override
  Widget build(BuildContext context) {
    // Connectivity is watched via a Consumer below for error messaging.
    return widget.entries.when(
      loading: () => const SkeletonList(),
      error: (error, _) => Consumer(
        builder: (context, ref, _) {
          final online = watchIsOnline(ref);
          return ErrorRetryStateView(
            message: networkErrorMessage(error, hasNetwork: online),
            icon: online
                ? IconsaxPlusLinear.warning_2
                : IconsaxPlusLinear.wifi_square,
            onRetry: widget.onRetry,
          );
        },
      ),
      data: (all) {
        final query = _query;
        final list = query.isEmpty
            ? all
            : [
                for (final (entry, lower) in _indexFor(all))
                  if (lower.contains(query)) entry,
              ];
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppConstants.spacingL),
              child: SearchField(
                controller: _controller,
                onChanged: _onQueryChanged,
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? ListEmpty(text: 'noResults'.tr)
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final e = list[i];
                        return ListTile(
                          onTap: e.onTap,
                          leading:
                              e.leading ?? Icon(widget.fallbackIcon, size: 24),
                          title: Text(
                            e.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(
                            '${e.count}',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
