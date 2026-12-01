import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/audio/metered_guard.dart';
import 'package:wave/app/bootstrap/app_bootstrap.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/theme/theme_mode_notifier.dart';
import 'package:wave/app/navigation/app_router.dart';
import 'package:wave/core/theme/material_ui_dynamic_color_builder.dart';
import 'package:wave/core/theme/theme.dart';
import 'package:wave/core/utils/device_info.dart';
import 'package:wave/core/utils/snackbar_overlay.dart';
import 'package:wave/core/widgets/confirmation_dialog.dart';
import 'package:wave/features/shell/application/reconnect_listener.dart';
import 'package:wave/i18n/tr.dart';

/// Root widget: routing, theming, localization, and global overlays.
class WaveApp extends ConsumerStatefulWidget {
  const WaveApp({super.key, required this.bootstrap});

  final AppBootstrap bootstrap;

  @override
  ConsumerState<WaveApp> createState() => _WaveAppState();
}

class _WaveAppState extends ConsumerState<WaveApp> {
  @override
  void initState() {
    super.initState();
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    // Build the controller eagerly so audio settings (speed, equalizer,
    // headset/focus handling, ...) are live from startup.
    ref.read(playbackControllerProvider);
    ref.read(meteredGuardProvider).confirm = _confirmMeteredPlayback;
  }

  Future<bool> _confirmMeteredPlayback() async {
    final context = rootNavigatorKey.currentContext;
    if (context == null || !context.mounted) return true;
    return showConfirmationDialog(
      context,
      title: 'meteredWarningTitle'.tr,
      message: 'meteredWarningBody'.tr,
      confirmLabel: 'play'.tr,
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeSettings = ref.watch(
      settingsProvider.select(
        (s) => (
          materialColor: s.materialColor,
          amoledTheme: s.amoledTheme,
          language: s.language,
          appFont: s.appFont,
          colorPalette: s.colorPalette,
          theme: s.theme,
        ),
      ),
    );
    ref.watch(reconnectListenerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(appRouterProvider);
    final edgeToEdgeAvailable = ref
        .watch(deviceFeatureProvider)
        .isEdgeToEdgeAvailable();

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: MaterialUiDynamicColorBuilder(
        builder: (lightColorScheme, darkColorScheme) {
          final themes = resolveAppThemes(
            materialColor: themeSettings.materialColor,
            amoledTheme: themeSettings.amoledTheme,
            colorPalette: themeSettings.colorPalette,
            lightDynamic: lightColorScheme,
            darkDynamic: darkColorScheme,
            edgeToEdgeAvailable: edgeToEdgeAvailable,
            appFont: themeSettings.appFont,
          );

          return TranslationProvider(
            child: MaterialApp.router(
              routerConfig: router,
              themeMode: themeMode,
              theme: themes.light,
              darkTheme: themes.dark,
              locale: themeSettings.language != null
                  ? LocaleSettings.currentLocale.flutterLocale
                  : null,
              supportedLocales: AppLocaleUtils.supportedLocales,
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              debugShowCheckedModeBanner: false,
              title: 'appName'.tr,
              builder: (context, child) {
                final content = Stack(
                  children: [?child, const SnackBarOverlayWidget()],
                );
                // ignore: deprecated_member_use
                return MaterialUiCompatibilityBridge(child: content);
              },
            ),
          );
        },
      ),
    );
  }
}
