/// Shared layout, timing, and audio constants for the app.
class AppConstants {
  AppConstants._();

  // --- Animation ---

  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration shortAnimation = Duration(milliseconds: 150);
  static const Duration longAnimation = Duration(milliseconds: 250);
  static const Duration emptyStateAnimation = Duration(milliseconds: 600);
  static const Duration equalizerAnimation = Duration(milliseconds: 700);
  static const Duration wavyProgressCycle = Duration(milliseconds: 1200);
  static const Duration nowPlayingFade = Duration(milliseconds: 500);
  static const Duration snackbarDisplayDuration = Duration(milliseconds: 2500);

  // --- Size & shape ---

  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  static const double borderRadiusXLarge = 20.0;
  static const double borderRadiusXXLarge = 24.0;

  // --- Spacing ---

  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 12.0;
  static const double spacingL = 16.0;
  static const double spacingXL = 20.0;
  static const double spacingXXL = 24.0;

  // --- Icon sizes ---

  static const double iconSizeSmall = 18.0;
  static const double iconSizeMedium = 20.0;
  static const double iconSizeLarge = 24.0;
  static const double iconBoxSize = 44.0;
  static const double iconSizeXS = 10;
  static const double iconSizeXXL = 48;
  static const double iconSizeHero = 64;
  static const double sheetMinHeight = 200;
  static const double liveBadgeHeight = 52;
  static const double fmDialKnob = 72;
  static const double fmDialKnobIconSize = 34;
  static const double fmDialKnobRadiusPlaying = 22;
  static const double fmDialSeekIconSize = 28;
  static const double fmDialRdsLetterSpacing = 2;
  static const double fontSizeEmojiFlag = 24;

  // --- Elevation ---

  static const double elevationLow = 1.0;
  static const double elevationMedium = 6.0;

  // --- Layout constraints ---

  static const double maxDialogWidth = 400.0;
  static const double maxModalWidth = 500.0;
  static const double navigationRailBreakpoint = 840.0;
  static const double cardTapScale = 0.97;
  static const double chipBorderAlpha = 0.3;
  static const double borderRadiusCompact = 10.0;

  // --- Opacity ---

  static const double opacityMedium = 0.5;

  // --- Border width ---

  static const double borderWidthThin = 1.0;
  static const double borderWidthThick = 2.0;

  // --- Drag handle ---

  static const double dragHandleWidth = 32;
  static const double dragHandleHeight = 4;
  static const double radiusTiny = 2;

  // --- Typography & misc sizes ---

  static const double fontSizeCaption = 12;
  static const double fontSizeBody = 14;
  static const double fontSizeSnackbarMessage = 15;
  static const double listTileExtent = 72;
  static const double playerControlIcon = 36;
  static const double borderRadiusChip = 15;
  static const double snackbarShadowBlur = 16;
  static const double listEmptyMaxWidthMobile = 300;
  static const double listEmptyMaxWidthWide = 360;
  static const double equalizerBarWidth = 2.5;

  // --- Input debounce ---

  static const debounceDelay = Duration(milliseconds: 150);

  // --- Player UI ---

  static const double miniPlayerHeight = 64.0;
  static const double artworkRadius = 8.0;
  static const double nowPlayingArtworkMax = 360.0;

  // Artwork sizes (logical px)
  static const double artworkSizeXS = 44.0;
  static const double artworkSizeS = 48.0;
  static const double artworkSizeM = 52.0;

  static const double progressHeight = 14.0;
  static const double blurSigma = 40.0;
  static const int icyHistoryLimit = 25;
  static const int restartThresholdSeconds = 3;

  // --- FM band (kHz) ---

  static const int fmBandMinKhz = 87500;
  static const int fmBandMaxKhz = 108000;

  // --- Radio-browser ---

  static const String radioBrowserServersUrl =
      'https://all.api.radio-browser.info/json/servers';

  // --- User-Agent ---

  static const String userAgentPackageName = 'com.yoshi.wave';
  static const String userAgent = 'Wave/1.0 ($userAgentPackageName)';

  // --- Project links ---

  /// Public GitHub repo URL. Null until the repo is published.
  static const String? githubUrl = null;
}
