import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';

enum SeedSkeletonTone { neutral, magic }

enum SeedSkeletonRadius { r0, r8, r16, full }

const Duration _seedSkeletonShimmerDuration = Duration(milliseconds: 1500);
const Color _shimmerNeutralLight = Color(0xABFFFFFF);
const Color _shimmerNeutralDark = Color(0x1AFFFFFF);
const Color _shimmerMagicLight = Color(0xCCFFF9F5);
const Color _shimmerMagicDark = Color(0x1AFFF9F5);
const Color _shimmerNeutralStart = Color(0x00FFFFFF);
const Color _shimmerMagicStart = Color(0x00FFF9F5);
const List<double> _shimmerStops = <double>[0, 0.46, 0.54, 1];

class SeedSkeleton extends StatefulWidget {
  const SeedSkeleton({
    super.key,
    this.width,
    this.height,
    this.tone = SeedSkeletonTone.neutral,
    this.radius = SeedSkeletonRadius.r8,
    this.semanticLabel,
  });

  static const Duration shimmerDuration = _seedSkeletonShimmerDuration;

  final double? width;
  final double? height;
  final SeedSkeletonTone tone;
  final SeedSkeletonRadius radius;
  final String? semanticLabel;

  @override
  State<SeedSkeleton> createState() => _SeedSkeletonState();
}

class _SeedSkeletonState extends State<SeedSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool? _reduceMotion;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: SeedSkeleton.shimmerDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion == reduceMotion) {
      return;
    }
    _reduceMotion = reduceMotion;
    if (reduceMotion) {
      _controller.stop();
      _controller.value = 0;
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _resolveRadius(SeedRadii radii) {
    switch (widget.radius) {
      case SeedSkeletonRadius.r0:
        return SeedRadii.none;
      case SeedSkeletonRadius.r8:
        return radii.r2;
      case SeedSkeletonRadius.r16:
        return radii.r4;
      case SeedSkeletonRadius.full:
        return radii.full;
    }
  }

  Color _resolveBackground(SeedColors colors) {
    switch (widget.tone) {
      case SeedSkeletonTone.neutral:
        return colors.palette.gray200;
      case SeedSkeletonTone.magic:
        return colors.bgMagicWeak;
    }
  }

  LinearGradient _resolveShimmerGradient(Brightness brightness) {
    final Color start;
    final Color highlight;
    switch (widget.tone) {
      case SeedSkeletonTone.neutral:
        start = _shimmerNeutralStart;
        highlight = brightness == Brightness.dark
            ? _shimmerNeutralDark
            : _shimmerNeutralLight;
      case SeedSkeletonTone.magic:
        start = _shimmerMagicStart;
        highlight = brightness == Brightness.dark
            ? _shimmerMagicDark
            : _shimmerMagicLight;
    }
    return LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: <Color>[start, highlight, highlight, start],
      stops: _shimmerStops,
    );
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final Brightness brightness = Theme.of(context).brightness;
    final double radius = _resolveRadius(radii);
    final Color background = _resolveBackground(colors);
    final bool reduceMotion = _reduceMotion ?? false;
    final Widget shimmer = DecoratedBox(
      decoration: BoxDecoration(
        gradient: _resolveShimmerGradient(brightness),
      ),
      child: const SizedBox.expand(),
    );
    final Widget root = SizedBox(
      width: widget.width,
      height: widget.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            ColoredBox(color: background),
            if (!reduceMotion)
              AnimatedBuilder(
                animation: _controller,
                child: shimmer,
                builder: (BuildContext context, Widget? child) {
                  final double progress =
                      SeedMotion.easing.transform(_controller.value);
                  return FractionalTranslation(
                    translation: Offset(-1 + 2 * progress, 0),
                    child: child,
                  );
                },
              ),
          ],
        ),
      ),
    );
    if (widget.semanticLabel != null) {
      return Semantics(
        container: true,
        label: widget.semanticLabel,
        child: ExcludeSemantics(child: root),
      );
    }
    return ExcludeSemantics(child: root);
  }
}
