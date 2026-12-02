import 'dart:async';

import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/navigation/app_routes.dart';
import 'package:wave/core/widgets/artwork_image.dart';
import 'package:wave/core/widgets/list_empty.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/features/player/application/player_notifiers.dart';
import 'package:wave/features/player/presentation/widgets/player_action_row.dart';
import 'package:wave/features/player/presentation/widgets/player_controls.dart';
import 'package:wave/features/player/presentation/widgets/player_progress.dart';
import 'package:wave/features/player/presentation/widgets/queue_sheet.dart';
import 'package:wave/i18n/tr.dart';

/// Hero tag shared with the mini player artwork.
const playerArtworkHeroTag = 'player-artwork';

/// Navigates back from the player, falling back to the home route.
void _closeNowPlaying(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.home);
  }
}

/// Full-screen player with artwork, controls, and queue access.
class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = ref.watch(
      playbackControllerProvider.select((s) => s.source),
    );
    final playerVisuals = ref.watch(
      settingsProvider.select(
        (s) => (
          playerArtworkColors: s.playerArtworkColors,
          playerBlurBackground: s.playerBlurBackground,
        ),
      ),
    );
    final base = Theme.of(context);

    final scheme = playerVisuals.playerArtworkColors
        ? ref
              .watch(
                artworkColorSchemeProvider((
                  uri: source?.artworkUri,
                  brightness: base.brightness,
                )),
              )
              .asData
              ?.value
        : null;
    final themed = scheme == null
        ? base
        : base.copyWith(
            colorScheme: scheme,
            scaffoldBackgroundColor: scheme.surface,
          );

    return AnimatedTheme(
      data: themed,
      duration: AppConstants.nowPlayingFade,
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          body: source == null
              ? const _NothingPlaying()
              : _NowPlayingContent(
                  source: source,
                  blurBackground: playerVisuals.playerBlurBackground,
                ),
        ),
      ),
    );
  }
}

class _NothingPlaying extends StatelessWidget {
  const _NothingPlaying();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          ListEmpty(text: 'nothingPlaying'.tr),
          Align(
            alignment: Alignment.topLeft,
            child: IconButton(
              icon: const Icon(IconsaxPlusLinear.arrow_down_1),
              onPressed: () => _closeNowPlaying(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// Swipe gestures plus backdrop and body for an active [source].
class _NowPlayingContent extends ConsumerWidget {
  const _NowPlayingContent({
    required this.source,
    required this.blurBackground,
  });

  static const _flingVelocity = 300.0;

  final PlayableSource source;
  final bool blurBackground;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        final controller = ref.read(playbackControllerProvider.notifier);
        if (v < -_flingVelocity) {
          unawaitedGuarded(controller.skipNext, tag: 'NowPlaying');
        }
        if (v > _flingVelocity) {
          unawaitedGuarded(controller.skipPrevious, tag: 'NowPlaying');
        }
      },
      onVerticalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v > _flingVelocity) _closeNowPlaying(context);
        if (v < -_flingVelocity) {
          unawaited(showQueueSheet(context));
        }
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (blurBackground)
            _BlurBackdrop(uri: source.artworkUri, id: source.displayTitle),
          SafeArea(
            child: _Body(
              source: source,
              onClose: () => _closeNowPlaying(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlurBackdrop extends StatelessWidget {
  const _BlurBackdrop({required this.uri, required this.id});

  final Uri? uri;
  final String id;

  @override
  Widget build(BuildContext context) {
    if (uri == null) return const SizedBox.shrink();
    final colorScheme = Theme.of(context).colorScheme;
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(
              sigmaX: AppConstants.blurSigma,
              sigmaY: AppConstants.blurSigma,
            ),
            child: ArtworkImage(
              uri: uri,
              id: id,
              size: double.infinity,
              borderRadius: 0,
            ),
          ),
        ),
        ColoredBox(color: colorScheme.surface.withValues(alpha: 0.78)),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.source, required this.onClose});

  final PlayableSource source;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final landscape = size.width > size.height * 1.1;

    final header = _Header(source: source, onClose: onClose);
    final artwork = _NowPlayingArtwork(source: source);
    const controls = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PlayerProgress(),
        SizedBox(height: AppConstants.spacingM),
        PlayerControls(),
        SizedBox(height: AppConstants.spacingS),
        PlayerActionRow(),
      ],
    );

    if (landscape) {
      return Padding(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        child: Row(
          children: [
            Expanded(child: artwork),
            const SizedBox(width: AppConstants.spacingXXL),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  header,
                  const SizedBox(height: AppConstants.spacingL),
                  _TitleBlock(source: source),
                  const SizedBox(height: AppConstants.spacingL),
                  controls,
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingXL),
      child: Column(
        children: [
          header,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: AppConstants.spacingL,
              ),
              child: artwork,
            ),
          ),
          _TitleBlock(source: source),
          const SizedBox(height: AppConstants.spacingM),
          controls,
          const SizedBox(height: AppConstants.spacingM),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.source, required this.onClose});

  final PlayableSource source;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        IconButton(
          tooltip: 'navigateBack'.tr,
          icon: const Icon(IconsaxPlusLinear.arrow_down_1),
          onPressed: onClose,
        ),
        Expanded(
          child: Text(
            switch (source) {
              InternetRadioSource() => 'radio'.tr,
              FmSource() => 'fm'.tr,
              _ => 'nowPlaying'.tr,
            },
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: AppConstants.artworkSizeS),
      ],
    );
  }
}

class _TitleBlock extends ConsumerWidget {
  const _TitleBlock({required this.source});

  final PlayableSource source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icy = ref.watch(
      playbackControllerProvider.select((s) => s.engine.icyTitle),
    );
    final isLive = ref.watch(
      playbackControllerProvider.select((s) => s.isLive),
    );
    final colorScheme = Theme.of(context).colorScheme;
    final subtitle = isLive && icy != null && icy.isNotEmpty
        ? icy
        : source.displaySubtitle;

    return Column(
      children: [
        Text(
          source.displayTitle.isEmpty ? 'unknownTitle'.tr : source.displayTitle,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppConstants.spacingXS),
        Text(
          subtitle.isEmpty ? 'unknownArtist'.tr : subtitle,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _NowPlayingArtwork extends StatelessWidget {
  const _NowPlayingArtwork({required this.source});

  final PlayableSource source;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = [
            constraints.maxWidth,
            constraints.maxHeight,
            AppConstants.nowPlayingArtworkMax,
          ].reduce((a, b) => a < b ? a : b);
          return ArtworkImage(
            uri: source.artworkUri,
            id: source.displayTitle,
            size: side,
            borderRadius: AppConstants.borderRadiusXXLarge,
            heroTag: playerArtworkHeroTag,
            icon: source is InternetRadioSource || source is FmSource
                ? IconsaxPlusLinear.radio
                : IconsaxPlusLinear.music,
          );
        },
      ),
    );
  }
}
