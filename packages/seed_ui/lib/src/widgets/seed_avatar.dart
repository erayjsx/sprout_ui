import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_radii.dart';

enum SeedAvatarSize {
  s20(20, 0, 0, 0, 0),
  s24(24, 14, 12, 15, 10),
  s36(36, 20, 18, 22, 14),
  s42(42, 24, 20, 26, 16),
  s48(48, 28, 22, 30, 18),
  s56(56, 34, 24, 36, 20),
  s64(64, 40, 26, 42, 22),
  s80(80, 52, 32, 54, 28),
  s96(96, 62, 38, 65, 32),
  s108(108, 70, 44, 74, 36);

  const SeedAvatarSize(
    this.dimension,
    this.badgeMaskOffset,
    this.badgeMaskSize,
    this.badgeOffset,
    this.badgeSize,
  );

  final double dimension;
  final double badgeMaskOffset;
  final double badgeMaskSize;
  final double badgeOffset;
  final double badgeSize;

  double get stackGap {
    switch (this) {
      case SeedAvatarSize.s20:
        return -5;
      case SeedAvatarSize.s24:
        return -6;
      case SeedAvatarSize.s36:
        return -8;
      case SeedAvatarSize.s42:
        return -10;
      case SeedAvatarSize.s48:
        return -12;
      case SeedAvatarSize.s56:
        return -13;
      case SeedAvatarSize.s64:
        return -16;
      case SeedAvatarSize.s80:
        return -20;
      case SeedAvatarSize.s96:
        return -24;
      case SeedAvatarSize.s108:
        return -27;
    }
  }

  double get stackStrokeWidth {
    switch (this) {
      case SeedAvatarSize.s20:
      case SeedAvatarSize.s24:
        return 1;
      case SeedAvatarSize.s36:
      case SeedAvatarSize.s42:
      case SeedAvatarSize.s48:
        return 2;
      case SeedAvatarSize.s56:
      case SeedAvatarSize.s64:
        return 3;
      case SeedAvatarSize.s80:
        return 4;
      case SeedAvatarSize.s96:
      case SeedAvatarSize.s108:
        return 5;
    }
  }
}

enum SeedAvatarBadgeMask { none, circle, flower, shield }

class SeedAvatar extends StatelessWidget {
  const SeedAvatar({
    super.key,
    this.size,
    this.imageProvider,
    this.image,
    this.fallback,
    this.badge,
    this.badgeMask = SeedAvatarBadgeMask.none,
    this.semanticLabel,
  }) : assert(
          image == null || imageProvider == null,
          'Provide either image or imageProvider, not both.',
        );

  final SeedAvatarSize? size;
  final ImageProvider? imageProvider;
  final Widget? image;
  final Widget? fallback;
  final Widget? badge;
  final SeedAvatarBadgeMask badgeMask;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedAvatarSize resolvedSize = size ??
        _SeedAvatarStackScope.maybeSizeOf(context) ??
        SeedAvatarSize.s48;
    final double dimension = resolvedSize.dimension;
    final bool supportsBadge = resolvedSize != SeedAvatarSize.s20;
    final SeedAvatarBadgeMask effectiveMask =
        supportsBadge ? badgeMask : SeedAvatarBadgeMask.none;
    final _SeedAvatarShapeClipper clipper = _SeedAvatarShapeClipper(
      dimension: dimension,
      badgeMask: effectiveMask,
      badgeMaskOffset: supportsBadge ? resolvedSize.badgeMaskOffset : 0,
      badgeMaskSize: supportsBadge ? resolvedSize.badgeMaskSize : 0,
    );

    final Widget fallbackLayer = Positioned.fill(
      child: Center(
        child: fallback ?? const _SeedIdentityPlaceholder(),
      ),
    );

    Widget? imageLayer;
    if (image != null) {
      imageLayer = Positioned.fill(child: image!);
    } else if (imageProvider != null) {
      imageLayer = Positioned.fill(
        child: Image(
          image: imageProvider!,
          fit: BoxFit.cover,
          width: dimension,
          height: dimension,
          errorBuilder: (
            BuildContext context,
            Object error,
            StackTrace? stackTrace,
          ) {
            return const SizedBox.shrink();
          },
        ),
      );
    }

    final List<Widget> rootChildren = <Widget>[
      Positioned.fill(
        child: ClipPath(
          clipper: clipper,
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: <Widget>[
              fallbackLayer,
              if (imageLayer != null) imageLayer,
            ],
          ),
        ),
      ),
      Positioned.fill(
        child: IgnorePointer(
          child: ClipPath(
            clipper: clipper,
            child: CustomPaint(
              painter: _SeedAvatarBorderPainter(
                color: colors.strokeNeutralSubtle,
                strokeWidth: 1,
              ),
            ),
          ),
        ),
      ),
    ];

    if (badge != null && supportsBadge) {
      Widget badgeChild = badge!;
      if (effectiveMask == SeedAvatarBadgeMask.circle) {
        badgeChild = ClipRRect(
          borderRadius: BorderRadius.circular(radii.full),
          child: badgeChild,
        );
      }
      rootChildren.add(
        Positioned(
          left: resolvedSize.badgeOffset,
          top: resolvedSize.badgeOffset,
          width: resolvedSize.badgeSize,
          height: resolvedSize.badgeSize,
          child: badgeChild,
        ),
      );
    }

    return Semantics(
      container: true,
      image: semanticLabel != null,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SizedBox(
        width: dimension,
        height: dimension,
        child: Stack(
          clipBehavior: Clip.none,
          children: rootChildren,
        ),
      ),
    );
  }
}

class SeedAvatarStack extends StatelessWidget {
  const SeedAvatarStack({
    super.key,
    this.size = SeedAvatarSize.s48,
    required this.children,
    this.semanticLabel,
  });

  final SeedAvatarSize size;
  final List<Widget> children;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final double fallbackDimension = size.dimension;
    final double gap = size.stackGap;
    final double strokeWidth = size.stackStrokeWidth;
    final List<double> itemDimensions = <double>[
      for (final Widget child in children)
        child is SeedAvatar && child.size != null
            ? child.size!.dimension
            : fallbackDimension,
    ];
    double totalWidth = 0;
    double rowHeight = 0;
    for (int index = 0; index < itemDimensions.length; index++) {
      final double itemDimension = itemDimensions[index];
      totalWidth += itemDimension;
      if (index > 0) {
        totalWidth += gap;
      }
      if (itemDimension > rowHeight) {
        rowHeight = itemDimension;
      }
    }
    final List<Widget> items = <Widget>[];
    double left = 0;
    for (int index = 0; index < children.length; index++) {
      final double itemDimension = itemDimensions[index];
      items.add(
        Positioned(
          left: left,
          top: (rowHeight - itemDimension) / 2,
          width: itemDimension,
          height: itemDimension,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radii.full),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: colors.bgLayerDefault,
                  spreadRadius: strokeWidth,
                ),
              ],
            ),
            child: _SeedAvatarStackScope(
              size: size,
              child: children[index],
            ),
          ),
        ),
      );
      left += itemDimension + gap;
    }
    final Widget root = SizedBox(
      width: totalWidth,
      height: rowHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: items,
      ),
    );
    if (semanticLabel == null) {
      return root;
    }
    return Semantics(
      container: true,
      label: semanticLabel,
      child: root,
    );
  }
}

class _SeedAvatarStackScope extends InheritedWidget {
  const _SeedAvatarStackScope({
    required this.size,
    required super.child,
  });

  final SeedAvatarSize size;

  static SeedAvatarSize? maybeSizeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_SeedAvatarStackScope>()
        ?.size;
  }

  @override
  bool updateShouldNotify(_SeedAvatarStackScope oldWidget) {
    return oldWidget.size != size;
  }
}

class _SeedAvatarShapeClipper extends CustomClipper<Path> {
  const _SeedAvatarShapeClipper({
    required this.dimension,
    required this.badgeMask,
    required this.badgeMaskOffset,
    required this.badgeMaskSize,
  });

  final double dimension;
  final SeedAvatarBadgeMask badgeMask;
  final double badgeMaskOffset;
  final double badgeMaskSize;

  @override
  Path getClip(Size size) {
    final Path outer = Path()
      ..addOval(Rect.fromLTWH(0, 0, dimension, dimension));
    if (badgeMask == SeedAvatarBadgeMask.none || badgeMaskSize <= 0) {
      return outer;
    }
    final double offset = badgeMaskOffset;
    final double maskSize = badgeMaskSize;
    Path cutout;
    switch (badgeMask) {
      case SeedAvatarBadgeMask.none:
        return outer;
      case SeedAvatarBadgeMask.circle:
        cutout = Path()
          ..addOval(Rect.fromLTWH(offset, offset, maskSize, maskSize));
      case SeedAvatarBadgeMask.flower:
        cutout = _parseMaskPath(_flowerMaskPath, offset, maskSize / 32);
      case SeedAvatarBadgeMask.shield:
        cutout = _parseMaskPath(_shieldMaskPath, offset, maskSize / 32);
    }
    return Path.combine(PathOperation.difference, outer, cutout);
  }

  @override
  bool shouldReclip(covariant _SeedAvatarShapeClipper oldClipper) {
    return oldClipper.dimension != dimension ||
        oldClipper.badgeMask != badgeMask ||
        oldClipper.badgeMaskOffset != badgeMaskOffset ||
        oldClipper.badgeMaskSize != badgeMaskSize;
  }
}

const String _flowerMaskPath =
    'M29.9115 8C28.4089 5.42609 25.682 4.02087 22.8994 4.10435C21.5637 1.68348 19.0037 0 15.9985 0C12.9933 0 10.4333 1.65565 9.09762 4.10435C6.32893 4.03478 3.60197 5.42609 2.09936 8C0.596754 10.5739 0.76371 13.6348 2.19675 16C0.749797 18.3652 0.596754 21.4261 2.09936 24C3.60197 26.5739 6.32893 27.9791 9.11154 27.8957C10.4472 30.3165 13.0072 32 16.0124 32C19.0176 32 21.5776 30.3443 22.9133 27.8957C25.682 27.9652 28.4089 26.5739 29.9115 24C31.4141 21.4261 31.2472 18.3652 29.8141 16C31.2611 13.6348 31.4141 10.5739 29.9115 8Z';

const String _shieldMaskPath =
    'M18.137 31.4527C18.1171 31.4616 18.0943 31.4721 18.0531 31.491C18.046 31.4943 18.0356 31.4994 18.0221 31.5059C17.8282 31.5996 16.9959 32.0019 16.0001 32C15.0096 32.002 14.1895 31.6075 13.986 31.5096L13.8629 31.4527C13.5452 31.3105 13.1039 31.1059 12.5795 30.8436C11.541 30.3242 10.1273 29.554 8.68691 28.5676C7.2706 27.5976 5.67543 26.3154 4.39746 24.7323C3.12739 23.159 1.92743 20.9794 1.92743 18.3179V7.77468C1.92743 6.02645 3.02031 4.4647 4.66276 3.86583L14.5747 0.25173C15.4953 -0.0839101 16.5047 -0.0839101 17.4252 0.25173L27.3372 3.86583C28.9796 4.4647 30.0725 6.02646 30.0725 7.77468V18.3179C30.0725 20.9794 28.8726 23.159 27.6025 24.7323C26.3245 26.3154 24.7294 27.5976 23.313 28.5676C21.8727 29.554 20.4589 30.3242 19.4205 30.8436C18.8961 31.1059 18.4547 31.3106 18.137 31.4527Z';

Path _parseMaskPath(String source, double offset, double scale) {
  final RegExp tokenPattern = RegExp(r'[a-zA-Z]|-?(?:\d+\.?\d*|\.\d+)');
  final List<String> tokens = tokenPattern
      .allMatches(source)
      .map((RegExpMatch match) => match.group(0)!)
      .toList();
  final Path path = Path();
  int index = 0;
  String? command;
  double currentX = 0;
  double currentY = 0;
  double startX = 0;
  double startY = 0;
  double nextNumber() {
    final double value = double.parse(tokens[index]);
    index++;
    return value;
  }

  while (index < tokens.length) {
    final String token = tokens[index];
    if (_isPathCommand(token)) {
      command = token;
      index++;
      if (command == 'Z' || command == 'z') {
        path.close();
        currentX = startX;
        currentY = startY;
        command = null;
        continue;
      }
    }
    if (command == null) {
      index++;
      continue;
    }
    switch (command) {
      case 'M':
        currentX = nextNumber();
        currentY = nextNumber();
        startX = currentX;
        startY = currentY;
        path.moveTo(offset + currentX * scale, offset + currentY * scale);
        command = 'L';
      case 'L':
        currentX = nextNumber();
        currentY = nextNumber();
        path.lineTo(offset + currentX * scale, offset + currentY * scale);
      case 'H':
        currentX = nextNumber();
        path.lineTo(offset + currentX * scale, offset + currentY * scale);
      case 'V':
        currentY = nextNumber();
        path.lineTo(offset + currentX * scale, offset + currentY * scale);
      case 'C':
        final double control1X = nextNumber();
        final double control1Y = nextNumber();
        final double control2X = nextNumber();
        final double control2Y = nextNumber();
        currentX = nextNumber();
        currentY = nextNumber();
        path.cubicTo(
          offset + control1X * scale,
          offset + control1Y * scale,
          offset + control2X * scale,
          offset + control2Y * scale,
          offset + currentX * scale,
          offset + currentY * scale,
        );
      default:
        index++;
    }
  }
  return path;
}

bool _isPathCommand(String token) {
  if (token.length != 1) {
    return false;
  }
  final int codeUnit = token.codeUnitAt(0);
  return (codeUnit >= 65 && codeUnit <= 90) ||
      (codeUnit >= 97 && codeUnit <= 122);
}

class _SeedAvatarBorderPainter extends CustomPainter {
  const _SeedAvatarBorderPainter({
    required this.color,
    required this.strokeWidth,
  });

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final double inset = strokeWidth / 2;
    final Rect rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    canvas.drawOval(rect, paint);
  }

  @override
  bool shouldRepaint(covariant _SeedAvatarBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
  }
}

class _SeedIdentityPlaceholder extends StatelessWidget {
  const _SeedIdentityPlaceholder();

  @override
  Widget build(BuildContext context) {
    final SeedPalette palette = SeedColors.of(context).palette;
    return SizedBox.expand(
      child: CustomPaint(
        painter: _SeedIdentityPlaceholderPainter(
          backgroundColor: palette.gray500,
          foregroundColor: palette.staticWhiteAlpha800,
        ),
      ),
    );
  }
}

class _SeedIdentityPlaceholderPainter extends CustomPainter {
  const _SeedIdentityPlaceholderPainter({
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final Color backgroundColor;
  final Color foregroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = backgroundColor,
    );
    canvas.save();
    canvas.scale(size.width / 640, size.height / 640);
    final Path person = Path()
      ..moveTo(496, 460)
      ..quadraticBezierTo(500, 465.5, 496, 471)
      ..cubicTo(454, 523, 399, 552, 320, 552)
      ..cubicTo(241, 552, 186, 523, 144, 471)
      ..quadraticBezierTo(141, 466, 143, 461)
      ..cubicTo(176, 411, 247, 387, 320, 387)
      ..cubicTo(393, 387, 464, 410, 496, 460)
      ..close()
      ..addOval(Rect.fromCircle(center: const Offset(320, 251), radius: 98));
    canvas.drawPath(
      person,
      Paint()
        ..color = foregroundColor
        ..style = PaintingStyle.fill,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(
    covariant _SeedIdentityPlaceholderPainter oldDelegate,
  ) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.foregroundColor != foregroundColor;
  }
}
