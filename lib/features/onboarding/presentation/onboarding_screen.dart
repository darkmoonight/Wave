import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/utils/responsive_utils.dart';
import 'package:wave/features/library/application/library_actions.dart';
import 'package:wave/features/onboarding/application/onboarding_controller.dart';
import 'package:wave/features/onboarding/presentation/widgets/dot_indicator.dart';
import 'package:wave/features/onboarding/presentation/widgets/onboarding_content.dart';
import 'package:wave/features/onboarding/presentation/widgets/onboarding_data.dart';
import 'package:wave/features/onboarding/presentation/widgets/onboarding_setup_slide.dart';
import 'package:wave/i18n/tr.dart';

/// First-run flow: intro slides, then permissions and library folders.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _pageController;
  late final List<OnboardingData> _data;
  int _pageIndex = 0;

  bool get _isLastPage => _pageIndex == _data.length - 1;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _data = OnboardingConstants.getData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToNextPage() {
    _pageController.nextPage(
      duration: AppConstants.longAnimation,
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _onPrimaryPressed() async {
    if (!_isLastPage) {
      _goToNextPage();
      return;
    }
    await ref.read(onboardingControllerProvider.notifier).finish();
  }

  @override
  Widget build(BuildContext context) {
    final padding = ResponsiveUtils.getResponsivePadding(context);
    final colorScheme = Theme.of(context).colorScheme;
    final folders = ref.watch(settingsProvider.select((s) => s.libraryFolders));
    final onboarding = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(padding, colorScheme),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: padding),
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _data.length,
                  onPageChanged: (index) => setState(() => _pageIndex = index),
                  itemBuilder: (context, index) {
                    if (index == _data.length - 1) {
                      return OnboardingSetupSlide(
                        data: _data[index],
                        folders: folders,
                        audioGranted: onboarding.audioGranted,
                        notificationGranted: onboarding.notificationGranted,
                        onAddFolder: ref.read(libraryActionsProvider).addFolder,
                        onRemoveFolder: ref
                            .read(libraryActionsProvider)
                            .removeFolder,
                        onGrantPermissions: controller.requestPermissions,
                      );
                    }
                    return OnboardingContent(data: _data[index]);
                  },
                ),
              ),
              SizedBox(height: padding * 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _data.length,
                  (index) => Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spacingXS,
                    ),
                    child: DotIndicator(
                      isActive: index == _pageIndex,
                      isCompleted: index < _pageIndex,
                    ),
                  ),
                ),
              ),
              SizedBox(height: padding * 3),
              SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: padding),
                  child: FilledButton(
                    onPressed: () =>
                        unawaitedGuarded(_onPrimaryPressed, tag: 'Onboarding'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.borderRadiusLarge,
                        ),
                      ),
                    ),
                    child: Text(
                      _isLastPage ? 'getStarted'.tr : 'next'.tr,
                      style: TextStyle(
                        fontSize: ResponsiveUtils.getResponsiveFontSize(
                          context,
                          16,
                        ),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: padding),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(double padding, ColorScheme colorScheme) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      scrolledUnderElevation: 0,
      actions: [
        if (!_isLastPage)
          TextButton.icon(
            onPressed: () => unawaitedGuarded(
              ref.read(onboardingControllerProvider.notifier).complete,
              tag: 'Onboarding',
            ),
            icon: Icon(
              IconsaxPlusLinear.arrow_right_3,
              size: AppConstants.iconSizeSmall,
              color: colorScheme.primary,
            ),
            label: Text(
              'skip'.tr,
              style: TextStyle(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
                fontSize: ResponsiveUtils.getResponsiveFontSize(context, 14),
              ),
            ),
          ),
        SizedBox(width: padding),
      ],
    );
  }
}
