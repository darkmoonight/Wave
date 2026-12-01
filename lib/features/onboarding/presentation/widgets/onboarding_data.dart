import 'package:wave/i18n/tr.dart';

/// Single onboarding slide with image, title, and description.
class OnboardingData {
  const OnboardingData({
    required this.image,
    required this.title,
    required this.description,
  });

  final String image;
  final String title;
  final String description;
}

/// Slide assets and copy for the first-run carousel.
class OnboardingConstants {
  static const String imagesPath = 'assets/images/';

  static List<OnboardingData> getData() => [
    OnboardingData(
      image: '${imagesPath}Music.png',
      title: 'onboardingTitle1'.tr,
      description: 'onboardingSubtitle1'.tr,
    ),
    OnboardingData(
      image: '${imagesPath}Radio.png',
      title: 'onboardingTitle2'.tr,
      description: 'onboardingSubtitle2'.tr,
    ),
    OnboardingData(
      image: '${imagesPath}Online.png',
      title: 'onboardingTitle3'.tr,
      description: 'onboardingSubtitle3'.tr,
    ),
    OnboardingData(
      image: '${imagesPath}Folder.png',
      title: 'onboardingTitle4'.tr,
      description: 'onboardingSubtitle4'.tr,
    ),
  ];
}
