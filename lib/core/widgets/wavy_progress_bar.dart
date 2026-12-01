import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';

/// Material 3 Expressive-inspired wavy linear progress / seek bar.
class WavyProgressBar extends StatefulWidget {
  const WavyProgressBar({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeEnd,
    this.isPlaying = true,
    this.height = 28,
  });

  /// Progress 0..1.
  final double value;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;
  final bool isPlaying;
  final double height;

  @override
  State<WavyProgressBar> createState() => _WavyProgressBarState();
}

class _WavyProgressBarState extends State<WavyProgressBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _wave;
  bool _dragging = false;
  double? _dragValue;

  @override
  void initState() {
    super.initState();
    _wave = AnimationController(
      vsync: this,
      duration: AppConstants.wavyProgressCycle,
    );
    if (widget.isPlaying) _wave.repeat();
  }

  @override
  void didUpdateWidget(covariant WavyProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_wave.isAnimating) {
      _wave.repeat();
    } else if (!widget.isPlaying && _wave.isAnimating) {
      _wave.stop();
    }
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  double _clamp(double v) => v.clamp(0.0, 1.0);

  void _handleDrag(Offset local, double width) {
    final next = _clamp(local.dx / width);
    setState(() {
      _dragging = true;
      _dragValue = next;
    });
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final value = _dragValue ?? widget.value;
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);

    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (d) =>
                _handleDrag(d.localPosition, constraints.maxWidth),
            onHorizontalDragUpdate: (d) =>
                _handleDrag(d.localPosition, constraints.maxWidth),
            onHorizontalDragEnd: (_) {
              final v = _dragValue ?? widget.value;
              setState(() {
                _dragging = false;
                _dragValue = null;
              });
              widget.onChangeEnd?.call(v);
            },
            onTapDown: (d) =>
                _handleDrag(d.localPosition, constraints.maxWidth),
            onTapUp: (_) {
              final v = _dragValue ?? widget.value;
              setState(() {
                _dragging = false;
                _dragValue = null;
              });
              widget.onChangeEnd?.call(v);
            },
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size(constraints.maxWidth, widget.height),
                painter: _WavyPainter(
                  wave: _wave,
                  progress: value,
                  // Paused: flat line, no phase dependency.
                  amplitude: widget.isPlaying ? (_dragging ? 4.5 : 3.0) : 0.0,
                  active: colorScheme.primary,
                  inactive: colorScheme.surfaceContainerHighest,
                  thumb: colorScheme.primary,
                  dragging: _dragging,
                  pixelRatio: pixelRatio,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WavyPainter extends CustomPainter {
  _WavyPainter({
    required this.wave,
    required this.progress,
    required this.amplitude,
    required this.active,
    required this.inactive,
    required this.thumb,
    required this.dragging,
    required this.pixelRatio,
  }) : super(repaint: amplitude > 0 ? wave : null);

  /// Drives the phase; only listened to while the wave is visible.
  final Animation<double> wave;
  final double progress;
  final double amplitude;
  final Color active;
  final Color inactive;
  final Color thumb;
  final bool dragging;
  final double pixelRatio;

  /// Halo only helps (and is only affordable) on low-DPI screens.
  static const _haloMaxPixelRatio = 2.5;

  // Painting is synchronous, so shared Paints are safe; only color changes.
  static final Paint _haloPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.75);
  static final Paint _linePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  static final Paint _thumbHaloPaint = Paint()
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.75);
  static final Paint _thumbPaint = Paint();

  bool get _flat => amplitude <= 0;

  Path _wavePath(
    double from,
    double to,
    Size size,
    double midY,
    double step,
    double phase,
  ) {
    final path = Path();
    final start = from * size.width;
    final end = to * size.width;
    if (_flat) {
      return path
        ..moveTo(start, midY)
        ..lineTo(end, midY);
    }
    double yAt(double x) {
      final t = size.width == 0 ? 0.0 : x / size.width;
      return midY + math.sin(t * math.pi * 8 + phase) * amplitude;
    }

    path.moveTo(start, yAt(start));
    for (var x = start + step; x < end; x += step) {
      path.lineTo(x, yAt(x));
    }
    path.lineTo(end, yAt(end));
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;
    final stroke = dragging ? 4.0 : 3.0;
    final phase = _flat ? 0.0 : wave.value * math.pi * 2;
    final halo = pixelRatio < _haloMaxPixelRatio;
    // One sample per physical pixel keeps the curve dense on high-DPI screens.
    final step = math.max(0.5, 1.0 / pixelRatio.clamp(1.0, 4.0));

    void drawWave(Color color, double from, double to) {
      if (to <= from) return;
      final path = _wavePath(from, to, size, midY, step, phase);
      if (halo) {
        // Soft halo fakes anti-aliasing on Impeller (ignores isAntiAlias).
        canvas.drawPath(
          path,
          _haloPaint
            ..color = color.withValues(alpha: 0.35)
            ..strokeWidth = stroke + 1.5,
        );
      }
      canvas.drawPath(
        path,
        _linePaint
          ..color = color
          ..strokeWidth = stroke,
      );
    }

    drawWave(inactive, 0, 1);
    drawWave(active, 0, progress.clamp(0.0, 1.0));

    final thumbX = progress.clamp(0.0, 1.0) * size.width;
    final thumbCenter = Offset(thumbX, midY);
    final thumbRadius = dragging ? 8.0 : 6.0;
    if (halo) {
      canvas.drawCircle(
        thumbCenter,
        thumbRadius + 1,
        _thumbHaloPaint..color = thumb.withValues(alpha: 0.35),
      );
    }
    canvas.drawCircle(thumbCenter, thumbRadius, _thumbPaint..color = thumb);
  }

  @override
  bool shouldRepaint(covariant _WavyPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.amplitude != amplitude ||
      oldDelegate.active != active ||
      oldDelegate.inactive != inactive ||
      oldDelegate.thumb != thumb ||
      oldDelegate.dragging != dragging ||
      oldDelegate.pixelRatio != pixelRatio;
}
