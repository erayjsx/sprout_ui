import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';

enum SeedProgressCircleSize { size24, size40 }

enum SeedProgressCircleTone { neutral, brand, staticWhite }

const Duration _seedProgressCircleIndeterminateDuration = Duration(
  milliseconds: 1200,
);
const Cubic _seedProgressCircleHeadCurve = Cubic(0.35, 0, 0.65, 1);
const Cubic _seedProgressCircleTailCurve = Cubic(0.35, 0, 0.65, 0.6);
const Cubic _seedProgressCircleRotateCurve = Cubic(0.35, 0.25, 0.65, 0.75);

class SeedProgressCircle extends StatefulWidget {
  const SeedProgressCircle({
    super.key,
    this.size = SeedProgressCircleSize.size40,
    this.tone = SeedProgressCircleTone.neutral,
    this.value,
    this.minValue = 0,
    this.maxValue = 100,
    this.trackColor,
    this.rangeColor,
    this.semanticLabel,
  });

  final SeedProgressCircleSize size;
  final SeedProgressCircleTone tone;
  final double? value;
  final double minValue;
  final double maxValue;
  final Color? trackColor;
  final Color? rangeColor;
  final String? semanticLabel;

  bool get indeterminate => value == null;

  @override
  State<SeedProgressCircle> createState() => _SeedProgressCircleState();
}

class _SeedProgressCircleState extends State<SeedProgressCircle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _seedProgressCircleIndeterminateDuration,
    );
    if (widget.indeterminate) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant SeedProgressCircle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.indeterminate) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else if (_controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double get _size {
    switch (widget.size) {
      case SeedProgressCircleSize.size24:
        return 24;
      case SeedProgressCircleSize.size40:
        return 40;
    }
  }

  double get _thickness {
    switch (widget.size) {
      case SeedProgressCircleSize.size24:
        return 3;
      case SeedProgressCircleSize.size40:
        return 5;
    }
  }

  double _resolvePercent() {
    final double? value = widget.value;
    if (value == null) {
      return 0;
    }
    final double span = widget.maxValue - widget.minValue;
    if (span <= 0) {
      return 0;
    }
    return (((value - widget.minValue) / span) * 100).clamp(0.0, 100.0);
  }

  _SeedProgressCircleColors _resolveColors(SeedColors colors) {
    final Color sourceTrack;
    final Color sourceRange;
    switch (widget.tone) {
      case SeedProgressCircleTone.neutral:
        sourceTrack = colors.bgNeutralWeakAlpha;
        sourceRange = colors.palette.gray500;
        break;
      case SeedProgressCircleTone.brand:
        sourceTrack = colors.palette.carrot200;
        sourceRange = colors.bgBrandSolid;
        break;
      case SeedProgressCircleTone.staticWhite:
        sourceTrack = colors.palette.staticWhiteAlpha300;
        sourceRange = colors.palette.staticWhite;
        break;
    }
    return _SeedProgressCircleColors(
      track: widget.trackColor ?? sourceTrack,
      range: widget.rangeColor ?? sourceRange,
    );
  }

  String _formatPercent(double percent) {
    if (percent == percent.roundToDouble()) {
      return '${percent.round()} percent';
    }
    return '$percent percent';
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final _SeedProgressCircleColors resolved = _resolveColors(colors);
    final double dimension = _size;
    final double thickness = _thickness;
    final String semanticsValue =
        widget.value == null ? 'loading...' : _formatPercent(_resolvePercent());

    final Widget determinate = TweenAnimationBuilder<double>(
      tween: Tween<double>(end: _resolvePercent()),
      duration: SeedMotion.d6,
      curve: SeedMotion.enter,
      builder: (BuildContext context, double percent, Widget? child) {
        return CustomPaint(
          key: const ValueKey<String>('seed_progress_circle_paint'),
          size: Size.square(dimension),
          painter: _SeedProgressCirclePainter(
            trackColor: resolved.track,
            rangeColor: resolved.range,
            thickness: thickness,
            percent: percent,
            rangeOpacity: widget.value == 0 ? 0 : 1,
            indeterminate: false,
          ),
        );
      },
    );

    final Widget indeterminate = AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double t = _controller.value;
        final double rotation = _seedProgressCircleRotateCurve.transform(t);
        return Transform.rotate(
          angle: rotation * 2 * math.pi,
          child: CustomPaint(
            key: const ValueKey<String>('seed_progress_circle_paint'),
            size: Size.square(dimension),
            painter: _SeedProgressCirclePainter(
              trackColor: resolved.track,
              rangeColor: resolved.range,
              thickness: thickness,
              percent: 0,
              rangeOpacity: 1,
              indeterminate: true,
              indeterminateT: t,
            ),
          ),
        );
      },
    );

    final Widget circle = SizedBox.square(
      dimension: dimension,
      child: widget.indeterminate ? indeterminate : determinate,
    );

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      value: semanticsValue,
      child: ExcludeSemantics(child: circle),
    );
  }
}

class _SeedProgressCircleColors {
  const _SeedProgressCircleColors({
    required this.track,
    required this.range,
  });

  final Color track;
  final Color range;
}

class _SeedProgressCirclePainter extends CustomPainter {
  const _SeedProgressCirclePainter({
    required this.trackColor,
    required this.rangeColor,
    required this.thickness,
    required this.percent,
    required this.rangeOpacity,
    required this.indeterminate,
    this.indeterminateT = 0,
  });

  final Color trackColor;
  final Color rangeColor;
  final double thickness;
  final double percent;
  final double rangeOpacity;
  final bool indeterminate;
  final double indeterminateT;

  @override
  void paint(Canvas canvas, Size size) {
    final double side = math.min(size.width, size.height);
    final double radius = side / 2 - thickness / 2;
    final Offset center = Offset(size.width / 2, size.height / 2);
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness;
    canvas.drawCircle(center, radius, trackPaint);
    if (rangeOpacity <= 0) {
      return;
    }
    final Paint rangePaint = Paint()
      ..color = rangeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;
    if (!indeterminate) {
      final double fraction = (percent / 100).clamp(0.0, 1.0);
      final double sweep = 2 * math.pi * fraction;
      if (sweep <= 0) {
        return;
      }
      canvas.drawArc(
        rect,
        -math.pi / 2,
        sweep,
        false,
        rangePaint,
      );
      return;
    }
    final double headLocal = (indeterminateT / 0.75).clamp(0.0, 1.0);
    final double head = _seedProgressCircleHeadCurve.transform(headLocal);
    double tail = 0;
    if (indeterminateT > 1 / 3) {
      final double tailLocal =
          ((indeterminateT - 1 / 3) / (2 / 3)).clamp(0.0, 1.0);
      tail = _seedProgressCircleTailCurve.transform(tailLocal);
    }
    final double sweep = 2 * math.pi * head;
    if (sweep <= 0) {
      return;
    }
    canvas.drawArc(
      rect,
      -math.pi / 2 + 2 * math.pi * tail,
      sweep,
      false,
      rangePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SeedProgressCirclePainter oldDelegate) {
    return oldDelegate.trackColor != trackColor ||
        oldDelegate.rangeColor != rangeColor ||
        oldDelegate.thickness != thickness ||
        oldDelegate.percent != percent ||
        oldDelegate.rangeOpacity != rangeOpacity ||
        oldDelegate.indeterminate != indeterminate ||
        oldDelegate.indeterminateT != indeterminateT;
  }
}
