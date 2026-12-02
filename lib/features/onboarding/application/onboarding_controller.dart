import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/platform/permission_service.dart';
import 'package:wave/core/settings/settings_persistence.dart';
import 'package:wave/features/library/application/library_notifiers.dart';

/// Permission grants shown on the setup slide.
class OnboardingState {
  const OnboardingState({
    this.audioGranted = false,
    this.notificationGranted = false,
  });

  final bool audioGranted;
  final bool notificationGranted;
}

/// Drives the first-run flow: permission requests and completion.
class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  /// Asks for runtime permissions and records which were granted.
  Future<void> requestPermissions() async {
    final result = await ref
        .read(permissionServiceProvider)
        .requestAppPermissions();
    if (result == null || !ref.mounted) return;
    state = OnboardingState(
      audioGranted: result.audio,
      notificationGranted: result.notification,
    );
  }

  /// Marks onboarding as done and scans the chosen folders, if any.
  Future<void> complete() async {
    await persistSettings(ref, (s) => s.copyWith(onboard: true));
    if (ref.read(settingsProvider).libraryFolders.isNotEmpty) {
      await ref.read(scanProgressProvider.notifier).scan();
    }
  }

  /// Final-page action: request permissions, then finish.
  Future<void> finish() async {
    await requestPermissions();
    await complete();
  }
}

/// Provider for [OnboardingController]; disposed with the onboarding flow.
final onboardingControllerProvider =
    NotifierProvider.autoDispose<OnboardingController, OnboardingState>(
      OnboardingController.new,
    );
