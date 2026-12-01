import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/app/di/provider_refs.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/navigation/app_routes.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/utils/responsive_utils.dart';
import 'package:wave/core/utils/show_snack_bar.dart';
import 'package:wave/core/widgets/sort_menu.dart';
import 'package:wave/core/widgets/view_mode_toggle.dart';
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/features/library/presentation/library_screen.dart';
import 'package:wave/features/online/presentation/online_screen.dart';
import 'package:wave/features/radio/presentation/radio_screen.dart';
import 'package:wave/features/settings/presentation/view/settings.dart';
import 'package:wave/features/shell/presentation/widgets/mini_player.dart';
import 'package:wave/i18n/tr.dart';

/// Root shell with library, radio, online, and settings tabs.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  int tabIndex = 0;
  late TabController tabController;

  static const _titles = ['library', 'radio', 'online', 'settingsFull'];

  @override
  void initState() {
    super.initState();
    final initial = ref.read(settingsProvider).defaultTab.clamp(0, 3);
    tabIndex = initial;
    tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: initial,
    );
    tabController.addListener(() {
      if (tabController.index != tabIndex) {
        setState(() => tabIndex = tabController.index);
      }
    });
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  Future<void> _pickSort() async {
    final current = parseSortOption(ref.read(settingsProvider).trackSort);
    final next = await showSortMenu(context: context, current: current);
    if (next == null) return;
    await ref
        .read(settingsProvider.notifier)
        .update(
          (s) => s.copyWith(
            trackSort: encodeSortOption(next),
            albumSort: encodeSortOption(next),
          ),
        );
  }

  List<Widget> _actions() {
    final mode = ref.watch(settingsProvider.select((s) => s.libraryViewMode));
    return [
      if (tabIndex == 0) ...[
        IconButton(
          tooltip: 'sort'.tr,
          icon: const Icon(IconsaxPlusLinear.sort),
          onPressed: () => unawaitedGuarded(_pickSort, tag: 'Home'),
        ),
        ViewModeToggle(
          mode: mode == LibraryViewMode.grid.name
              ? LibraryViewMode.grid
              : LibraryViewMode.list,
          onChanged: (m) => unawaitedGuarded(
            () => ref
                .read(settingsProvider.notifier)
                .update((s) => s.copyWith(libraryViewMode: m.name)),
            tag: 'Home',
          ),
        ),
      ],
      IconButton(
        tooltip: 'history'.tr,
        icon: const Icon(IconsaxPlusLinear.clock),
        onPressed: () => context.push(AppRoutes.history),
      ),
      IconButton(
        tooltip: 'search'.tr,
        icon: const Icon(IconsaxPlusLinear.search_normal_1),
        onPressed: () => context.push(AppRoutes.search),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(playbackControllerProvider.select((s) => s.errorKey), (
      prev,
      next,
    ) {
      if (next == null || next == prev) return;
      showSnackBar(next.tr, isError: true);
      ref.read(playbackControllerProvider.notifier).clearError();
    });
    final useRail = ResponsiveUtils.useNavigationRail(context);

    final destinations = [
      NavigationDestination(
        icon: const Icon(IconsaxPlusLinear.music_library_2),
        selectedIcon: const Icon(IconsaxPlusBold.music_library_2),
        label: 'library'.tr,
      ),
      NavigationDestination(
        icon: const Icon(IconsaxPlusLinear.radio),
        selectedIcon: const Icon(IconsaxPlusBold.radio),
        label: 'radio'.tr,
      ),
      NavigationDestination(
        icon: const Icon(IconsaxPlusLinear.global),
        selectedIcon: const Icon(IconsaxPlusBold.global),
        label: 'online'.tr,
      ),
      NavigationDestination(
        icon: const Icon(IconsaxPlusLinear.category),
        selectedIcon: const Icon(IconsaxPlusBold.category),
        label: 'settingsFull'.tr,
      ),
    ];

    const pages = [
      LibraryScreen(),
      RadioScreen(),
      OnlineScreen(),
      SettingsPage(),
    ];

    void onSelect(int index) {
      setState(() => tabIndex = index);
      tabController.animateTo(index);
    }

    final body = SafeArea(
      child: TabBarView(controller: tabController, children: pages),
    );

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: tabIndex,
              onDestinationSelected: onSelect,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: d.icon,
                    selectedIcon: d.selectedIcon,
                    label: Text(d.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Column(
                children: [
                  AppBar(
                    title: Text(_titles[tabIndex].tr),
                    centerTitle: true,
                    automaticallyImplyLeading: false,
                    actions: _actions(),
                  ),
                  Expanded(child: body),
                  const MiniPlayer(),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[tabIndex].tr),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: _actions(),
      ),
      body: body,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          NavigationBar(
            selectedIndex: tabIndex,
            onDestinationSelected: onSelect,
            destinations: destinations,
          ),
        ],
      ),
    );
  }
}
