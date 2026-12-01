import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/network/network_providers.dart';
import 'package:wave/core/network/validating_image_cache.dart';

/// Artwork that supports file, network, and gradient placeholders.
class ArtworkImage extends ConsumerWidget {
  const ArtworkImage({
    super.key,
    this.uri,
    this.id,
    this.size = 48,
    this.borderRadius,
    this.heroTag,
    this.icon = IconsaxPlusLinear.music,
    this.fit = BoxFit.cover,
  });

  final Uri? uri;
  final String? id;
  final double size;
  final double? borderRadius;
  final Object? heroTag;
  final IconData icon;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final radius = borderRadius ?? AppConstants.artworkRadius;
    final child = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: size.isFinite
          ? SizedBox(
              width: size,
              height: size,
              child: _buildImage(context, ref, size),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final side = constraints.biggest.shortestSide;
                final resolved = side.isFinite && side > 0 ? side : 48.0;
                return SizedBox.expand(
                  child: _buildImage(context, ref, resolved),
                );
              },
            ),
    );
    if (heroTag == null) return child;
    return Hero(tag: heroTag!, child: child);
  }

  Widget _buildImage(BuildContext context, WidgetRef ref, double resolvedSize) {
    final u = uri;
    if (u == null) return _placeholder(context, resolvedSize);

    if (u.isScheme('file') || u.scheme.isEmpty) {
      final file = File(u.toFilePath());
      return Image.file(
        file,
        fit: fit,
        gaplessPlayback: true,
        cacheWidth: _cachePx(resolvedSize),
        errorBuilder: (_, _, _) => _placeholder(context, resolvedSize),
      );
    }

    if (isDecodableNetworkImageUri(u)) {
      final px = _cachePx(resolvedSize);
      return CachedNetworkImage(
        imageUrl: u.toString(),
        fit: fit,
        useOldImageOnUrlChange: true,
        cacheManager: ref.watch(artworkCacheProvider),
        memCacheWidth: px,
        httpHeaders: const {
          'User-Agent': AppConstants.userAgent,
          'Accept': 'image/avif,image/webp,image/apng,image/*,*/*;q=0.8',
        },
        errorWidget: (_, _, _) => _placeholder(context, resolvedSize),
        placeholder: (_, _) => _placeholder(context, resolvedSize),
      );
    }

    return _placeholder(context, resolvedSize);
  }

  static int _cachePx(double logical) {
    // Decode near display size to avoid giant radio favicons (500KB–1MB).
    final dpr = WidgetsBinding.instance.platformDispatcher.views.isEmpty
        ? 2.0
        : WidgetsBinding
              .instance
              .platformDispatcher
              .views
              .first
              .devicePixelRatio;
    return (logical * dpr).round().clamp(48, 512);
  }

  Widget _placeholder(BuildContext context, double resolvedSize) {
    final colors = _gradientFor(id ?? uri?.toString() ?? 'wave');
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Center(
        child: Icon(
          icon,
          color: Theme.of(context).colorScheme.onPrimary
              .withValues(alpha: 0.85),
          size: resolvedSize * 0.4,
        ),
      ),
    );
  }

  static List<Color> _gradientFor(String seed) {
    var hash = 0;
    for (final c in seed.codeUnits) {
      hash = 0x1fffffff & (hash + c);
      hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
      hash ^= hash >> 6;
    }
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    hash ^= hash >> 11;
    final hue = (hash % 360).toDouble();
    return [
      HSLColor.fromAHSL(1, hue, 0.45, 0.42).toColor(),
      HSLColor.fromAHSL(1, (hue + 40) % 360, 0.5, 0.28).toColor(),
    ];
  }
}
