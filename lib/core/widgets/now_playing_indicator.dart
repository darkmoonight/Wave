import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/constants/app_constants.dart';

/// [NowPlayingIndicator] that follows play/pause on its own.
///
/// Only mount it for the current item so that play/pause toggles rebuild this
/// small widget instead of whole lists.
class LiveNowPlayingIndicator extends ConsumerWidget {
  const LiveNowPlayingIndicator({super.key, this.color, this.size = 16});

  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) => NowPlayingIndicator(
    playing: ref.watch(isPlayingProvider),
    color: color,
    size: size,
  );
}

/// Animated equalizer bars shown next to the currently playing item.
class NowPlayingIndicator extends StatefulWidget {
  const NowPlayingIndicator({
    super.key,
    this.playing = true,
    this.color,
    this.size = 16,
  });

  final bool playing;
  final Color? color;
  final double size;

  @override
  State<NowPlayingIndicator> createState() => _NowPlayingIndicatorState();
}

class _NowPlayingIndicatorState extends State<NowPlayingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppConstants.equalizerAnimation,
    );
    if (widget.playing) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant NowPlayingIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playing && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.playing && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(3, (i) {
              final t = (_controller.value + i * 0.2) % 1.0;
              final h = widget.playing
                  ? (0.3 + 0.7 * (0.5 + 0.5 * math.sin(t * math.pi * 2))) *
                        widget.size
                  : widget.size * 0.25;
              return Container(
                width: AppConstants.equalizerBarWidth,
                height: h,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(AppConstants.radiusTiny),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
