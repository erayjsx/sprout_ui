import 'package:material_ui/material_ui.dart';

enum SeedScrollFogPlacement { top, bottom, left, right }

const double _defaultFogSize = 20;
const List<double> _fadeMaskPositions = <double>[
  0,
  0.08,
  0.16,
  0.22,
  0.29,
  0.35,
  0.41,
  0.47,
  0.53,
  0.59,
  0.65,
  0.71,
  0.78,
  0.84,
  0.92,
  1,
];
const List<int> _fadeMaskAlphas = <int>[
  0x00,
  0x03,
  0x05,
  0x0d,
  0x14,
  0x21,
  0x2e,
  0x40,
  0x52,
  0x66,
  0x7a,
  0x94,
  0xab,
  0xc7,
  0xe3,
  0xff,
];

@immutable
class SeedScrollFogSizes {
  const SeedScrollFogSizes({
    this.top,
    this.bottom,
    this.left,
    this.right,
  })  : assert(top == null || top >= 0),
        assert(bottom == null || bottom >= 0),
        assert(left == null || left >= 0),
        assert(right == null || right >= 0);

  final double? top;
  final double? bottom;
  final double? left;
  final double? right;

  double sizeFor(SeedScrollFogPlacement placement, double fallback) {
    switch (placement) {
      case SeedScrollFogPlacement.top:
        return top ?? fallback;
      case SeedScrollFogPlacement.bottom:
        return bottom ?? fallback;
      case SeedScrollFogPlacement.left:
        return left ?? fallback;
      case SeedScrollFogPlacement.right:
        return right ?? fallback;
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is SeedScrollFogSizes &&
        other.top == top &&
        other.bottom == bottom &&
        other.left == left &&
        other.right == right;
  }

  @override
  int get hashCode => Object.hash(top, bottom, left, right);
}

class SeedScrollFog extends StatelessWidget {
  const SeedScrollFog({
    super.key,
    required this.child,
    this.placement = const <SeedScrollFogPlacement>[
      SeedScrollFogPlacement.top,
      SeedScrollFogPlacement.bottom,
    ],
    this.size = _defaultFogSize,
    this.sizes,
    this.hideScrollBar = false,
    this.scrollDirection = Axis.vertical,
    this.controller,
    this.physics,
    this.padding,
    this.clipBehavior = Clip.hardEdge,
    this.semanticLabel,
  }) : assert(size >= 0);

  static const double defaultSize = _defaultFogSize;

  final Widget child;
  final List<SeedScrollFogPlacement> placement;
  final double size;
  final SeedScrollFogSizes? sizes;
  final bool hideScrollBar;
  final Axis scrollDirection;
  final ScrollController? controller;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;
  final Clip clipBehavior;
  final String? semanticLabel;

  Shader _buildMaskShader(
    Rect bounds,
    SeedScrollFogPlacement direction,
    double fogSize,
  ) {
    final bool vertical = direction == SeedScrollFogPlacement.top ||
        direction == SeedScrollFogPlacement.bottom;
    final double length = vertical ? bounds.height : bounds.width;
    if (length <= 0) {
      return const LinearGradient(
        colors: <Color>[Color(0xFF000000), Color(0xFF000000)],
      ).createShader(bounds);
    }
    final double fraction = (fogSize / length).clamp(0.0, 1.0);
    final List<Color> colors = <Color>[];
    final List<double> stops = <double>[];
    for (int index = 0; index < _fadeMaskPositions.length; index++) {
      final double stop = _fadeMaskPositions[index] * fraction;
      if (stops.isNotEmpty && stop <= stops.last) {
        continue;
      }
      stops.add(stop);
      colors.add(Color.fromARGB(_fadeMaskAlphas[index], 0, 0, 0));
    }
    if (fraction < 1.0 || stops.length < 2) {
      stops.add(1.0);
      colors.add(const Color(0xFF000000));
    }
    final Alignment begin;
    final Alignment end;
    switch (direction) {
      case SeedScrollFogPlacement.top:
        begin = Alignment.topCenter;
        end = Alignment.bottomCenter;
      case SeedScrollFogPlacement.bottom:
        begin = Alignment.bottomCenter;
        end = Alignment.topCenter;
      case SeedScrollFogPlacement.left:
        begin = Alignment.centerLeft;
        end = Alignment.centerRight;
      case SeedScrollFogPlacement.right:
        begin = Alignment.centerRight;
        end = Alignment.centerLeft;
    }
    return LinearGradient(
      begin: begin,
      end: end,
      colors: colors,
      stops: stops,
    ).createShader(bounds);
  }

  @override
  Widget build(BuildContext context) {
    Widget content = SingleChildScrollView(
      scrollDirection: scrollDirection,
      controller: controller,
      physics: physics,
      padding: padding,
      clipBehavior: clipBehavior,
      child: child,
    );
    if (hideScrollBar) {
      content = ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: content,
      );
    }
    final Set<SeedScrollFogPlacement> directions = placement.toSet();
    for (final SeedScrollFogPlacement direction in directions) {
      final double fogSize = sizes?.sizeFor(direction, size) ?? size;
      if (fogSize <= 0) {
        continue;
      }
      content = ShaderMask(
        key: ValueKey<String>('seed_scroll_fog_mask_${direction.name}'),
        blendMode: BlendMode.dstIn,
        shaderCallback: (Rect bounds) =>
            _buildMaskShader(bounds, direction, fogSize),
        child: content,
      );
    }
    if (semanticLabel != null) {
      content = Semantics(
        container: true,
        label: semanticLabel,
        child: content,
      );
    }
    return content;
  }
}
