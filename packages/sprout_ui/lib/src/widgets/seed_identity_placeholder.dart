import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';

enum SeedIdentityPlaceholderIdentity { person, business }

const String _personPathData =
    'M496 460q4 5 0 11c-42 52-97 81-176 81s-134-29-176-81q-3-5-1-10c33-50 104-74 177-74s144 23 176 73M222 251a98 98 0 0 1 196 0c0 54-44 97-98 97s-98-43-98-97';
const String _businessPathData =
    'm512 250-29-73c-7-17-24-29-42-29H200c-18 0-35 12-42 29l-29 73q-3 7 2 14c17 23 42 41 71 41q35-2 59-26 25 24 59 26 35-2 59-26 25 24 59 26c28 0 56-18 72-41 2-3 3-11 2-14M439 340c-28 0-47-12-59-23a86 86 0 0 1-59 23c-28 0-48-12-59-23a86 86 0 0 1-60 23q-33-2-53-17v119c0 27 22 49 49 49h138l107 1c27 0 49-22 49-50V323q-20 15-53 17m-143 72q-1 11-12 12h-18q-11-2-12-12v-19q1-10 12-11h18q11 1 12 11zm91 0q-1 11-11 12h-19q-11-2-12-12v-19q1-10 12-11h19q10 1 11 11z';

class SeedIdentityPlaceholder extends StatelessWidget {
  const SeedIdentityPlaceholder({
    super.key,
    this.identity = SeedIdentityPlaceholderIdentity.person,
    this.width,
    this.height,
    this.semanticLabel = 'Identity placeholder',
    this.decorative = false,
    this.backgroundColor,
    this.imageColor,
  });

  final SeedIdentityPlaceholderIdentity identity;
  final double? width;
  final double? height;
  final String? semanticLabel;
  final bool decorative;
  final Color? backgroundColor;
  final Color? imageColor;

  @override
  Widget build(BuildContext context) {
    final SeedPalette palette = SeedColors.of(context).palette;
    final Color background = backgroundColor ?? palette.gray500;
    final Color foreground = imageColor ?? palette.staticWhiteAlpha800;
    final Widget content = SizedBox(
      width: width,
      height: height,
      child: ClipRect(
        child: ColoredBox(
          color: background,
          child: CustomPaint(
            painter: _SeedIdentityPlaceholderPainter(
              identity: identity,
              imageColor: foreground,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
    if (decorative) {
      return ExcludeSemantics(child: content);
    }
    return Semantics(
      container: true,
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(child: content),
    );
  }
}

class _SeedIdentityPlaceholderPainter extends CustomPainter {
  const _SeedIdentityPlaceholderPainter({
    required this.identity,
    required this.imageColor,
  });

  final SeedIdentityPlaceholderIdentity identity;
  final Color imageColor;

  static final Path _personPath = _SeedSvgPathParser.parse(_personPathData);
  static final Path _businessPath = _SeedSvgPathParser.parse(_businessPathData);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final double scale = math.min(size.width, size.height) / 640;
    final double dx = (size.width - 640 * scale) / 2;
    final double dy = (size.height - 640 * scale) / 2;
    final Path path = identity == SeedIdentityPlaceholderIdentity.business
        ? _businessPath
        : _personPath;
    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale);
    canvas.drawPath(
      path,
      Paint()
        ..color = imageColor
        ..style = PaintingStyle.fill,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SeedIdentityPlaceholderPainter oldDelegate) {
    return oldDelegate.identity != identity ||
        oldDelegate.imageColor != imageColor;
  }
}

class _SeedSvgPathParser {
  _SeedSvgPathParser(this.source);

  final String source;
  final Path path = Path();
  int index = 0;
  double cx = 0;
  double cy = 0;
  double sx = 0;
  double sy = 0;
  double? cubicCtrlX;
  double? cubicCtrlY;
  double? quadCtrlX;
  double? quadCtrlY;
  String previousCommand = '';

  static Path parse(String source) {
    return _SeedSvgPathParser(source)._parse();
  }

  Path _parse() {
    String currentCommand = '';
    parseLoop:
    while (true) {
      _skipSeparators();
      if (index >= source.length) {
        break;
      }
      final int code = source.codeUnitAt(index);
      if (_isCommand(code)) {
        currentCommand = source[index];
        index++;
      } else if (currentCommand.isEmpty) {
        index++;
        continue;
      }
      final bool relative = currentCommand == currentCommand.toLowerCase();
      switch (currentCommand.toUpperCase()) {
        case 'M':
          final double? x = _readNumber();
          final double? y = _readNumber();
          if (x == null || y == null) {
            break parseLoop;
          }
          final double px = relative ? cx + x : x;
          final double py = relative ? cy + y : y;
          path.moveTo(px, py);
          cx = px;
          cy = py;
          sx = px;
          sy = py;
          cubicCtrlX = null;
          cubicCtrlY = null;
          quadCtrlX = null;
          quadCtrlY = null;
          previousCommand = 'M';
          currentCommand = relative ? 'l' : 'L';
        case 'L':
          final double? x = _readNumber();
          final double? y = _readNumber();
          if (x == null || y == null) {
            break parseLoop;
          }
          final double px = relative ? cx + x : x;
          final double py = relative ? cy + y : y;
          path.lineTo(px, py);
          cx = px;
          cy = py;
          previousCommand = 'L';
        case 'H':
          final double? x = _readNumber();
          if (x == null) {
            break parseLoop;
          }
          final double px = relative ? cx + x : x;
          path.lineTo(px, cy);
          cx = px;
          previousCommand = 'H';
        case 'V':
          final double? y = _readNumber();
          if (y == null) {
            break parseLoop;
          }
          final double py = relative ? cy + y : y;
          path.lineTo(cx, py);
          cy = py;
          previousCommand = 'V';
        case 'C':
          final double? x1 = _readNumber();
          final double? y1 = _readNumber();
          final double? x2 = _readNumber();
          final double? y2 = _readNumber();
          final double? x = _readNumber();
          final double? y = _readNumber();
          if (x1 == null ||
              y1 == null ||
              x2 == null ||
              y2 == null ||
              x == null ||
              y == null) {
            break parseLoop;
          }
          final double c1x = relative ? cx + x1 : x1;
          final double c1y = relative ? cy + y1 : y1;
          final double c2x = relative ? cx + x2 : x2;
          final double c2y = relative ? cy + y2 : y2;
          final double px = relative ? cx + x : x;
          final double py = relative ? cy + y : y;
          path.cubicTo(c1x, c1y, c2x, c2y, px, py);
          cubicCtrlX = c2x;
          cubicCtrlY = c2y;
          cx = px;
          cy = py;
          previousCommand = 'C';
        case 'S':
          final double? x2 = _readNumber();
          final double? y2 = _readNumber();
          final double? x = _readNumber();
          final double? y = _readNumber();
          if (x2 == null || y2 == null || x == null || y == null) {
            break parseLoop;
          }
          final bool reflectCubic = previousCommand == 'C' ||
              previousCommand == 'c' ||
              previousCommand == 'S' ||
              previousCommand == 's';
          final double c1x =
              reflectCubic && cubicCtrlX != null ? 2 * cx - cubicCtrlX! : cx;
          final double c1y =
              reflectCubic && cubicCtrlY != null ? 2 * cy - cubicCtrlY! : cy;
          final double c2x = relative ? cx + x2 : x2;
          final double c2y = relative ? cy + y2 : y2;
          final double px = relative ? cx + x : x;
          final double py = relative ? cy + y : y;
          path.cubicTo(c1x, c1y, c2x, c2y, px, py);
          cubicCtrlX = c2x;
          cubicCtrlY = c2y;
          cx = px;
          cy = py;
          previousCommand = 'S';
        case 'Q':
          final double? x1 = _readNumber();
          final double? y1 = _readNumber();
          final double? x = _readNumber();
          final double? y = _readNumber();
          if (x1 == null || y1 == null || x == null || y == null) {
            break parseLoop;
          }
          final double c1x = relative ? cx + x1 : x1;
          final double c1y = relative ? cy + y1 : y1;
          final double px = relative ? cx + x : x;
          final double py = relative ? cy + y : y;
          path.quadraticBezierTo(c1x, c1y, px, py);
          quadCtrlX = c1x;
          quadCtrlY = c1y;
          cx = px;
          cy = py;
          previousCommand = 'Q';
        case 'T':
          final double? x = _readNumber();
          final double? y = _readNumber();
          if (x == null || y == null) {
            break parseLoop;
          }
          final bool reflectQuad = previousCommand == 'Q' ||
              previousCommand == 'q' ||
              previousCommand == 'T' ||
              previousCommand == 't';
          final double c1x =
              reflectQuad && quadCtrlX != null ? 2 * cx - quadCtrlX! : cx;
          final double c1y =
              reflectQuad && quadCtrlY != null ? 2 * cy - quadCtrlY! : cy;
          final double px = relative ? cx + x : x;
          final double py = relative ? cy + y : y;
          path.quadraticBezierTo(c1x, c1y, px, py);
          quadCtrlX = c1x;
          quadCtrlY = c1y;
          cx = px;
          cy = py;
          previousCommand = 'T';
        case 'A':
          final double? rx = _readNumber();
          final double? ry = _readNumber();
          final double? rotation = _readNumber();
          final double? largeArc = _readNumber();
          final double? sweep = _readNumber();
          final double? x = _readNumber();
          final double? y = _readNumber();
          if (rx == null ||
              ry == null ||
              rotation == null ||
              largeArc == null ||
              sweep == null ||
              x == null ||
              y == null) {
            break parseLoop;
          }
          final double px = relative ? cx + x : x;
          final double py = relative ? cy + y : y;
          _appendArc(
            rx,
            ry,
            rotation,
            largeArc != 0,
            sweep != 0,
            px,
            py,
          );
          cx = px;
          cy = py;
          previousCommand = 'A';
        case 'Z':
          path.close();
          cx = sx;
          cy = sy;
          cubicCtrlX = null;
          cubicCtrlY = null;
          quadCtrlX = null;
          quadCtrlY = null;
          previousCommand = 'Z';
          currentCommand = '';
        default:
          index++;
      }
    }
    return path;
  }

  void _appendArc(
    double rx,
    double ry,
    double rotation,
    bool largeArc,
    bool sweep,
    double x,
    double y,
  ) {
    if (cx == x && cy == y) {
      return;
    }
    rx = rx.abs();
    ry = ry.abs();
    if (rx == 0 || ry == 0) {
      path.lineTo(x, y);
      return;
    }
    final double phi = rotation * math.pi / 180;
    final double sinPhi = math.sin(phi);
    final double cosPhi = math.cos(phi);
    final double dx = (cx - x) / 2;
    final double dy = (cy - y) / 2;
    final double x1p = cosPhi * dx + sinPhi * dy;
    final double y1p = -sinPhi * dx + cosPhi * dy;
    final double x1p2 = x1p * x1p;
    final double y1p2 = y1p * y1p;
    final double lambda = x1p2 / (rx * rx) + y1p2 / (ry * ry);
    if (lambda > 1) {
      final double scale = math.sqrt(lambda);
      rx *= scale;
      ry *= scale;
    }
    final double rx2 = rx * rx;
    final double ry2 = ry * ry;
    double numerator = rx2 * ry2 - rx2 * y1p2 - ry2 * x1p2;
    if (numerator < 0) {
      numerator = 0;
    }
    final double denominator = rx2 * y1p2 + ry2 * x1p2;
    final double sign = largeArc != sweep ? 1 : -1;
    final double coefficient =
        denominator == 0 ? 0 : sign * math.sqrt(numerator / denominator);
    final double cxp = coefficient * (rx * y1p / ry);
    final double cyp = -coefficient * (ry * x1p / rx);
    final double centerX = cosPhi * cxp - sinPhi * cyp + (cx + x) / 2;
    final double centerY = sinPhi * cxp + cosPhi * cyp + (cy + y) / 2;
    final double ux = (x1p - cxp) / rx;
    final double uy = (y1p - cyp) / ry;
    final double vx = (-x1p - cxp) / rx;
    final double vy = (-y1p - cyp) / ry;
    final double startAngle = math.atan2(uy, ux);
    double delta = math.atan2(ux * vy - uy * vx, ux * vx + uy * vy);
    if (!sweep && delta > 0) {
      delta -= 2 * math.pi;
    } else if (sweep && delta < 0) {
      delta += 2 * math.pi;
    }
    final int segments = math.max(1, (delta.abs() / (math.pi / 2)).ceil());
    final double segmentDelta = delta / segments;
    double angle = startAngle;
    for (int i = 0; i < segments; i++) {
      final double nextAngle = angle + segmentDelta;
      final double alpha = 4 / 3 * math.tan(segmentDelta / 4);
      final double cosA = math.cos(angle);
      final double sinA = math.sin(angle);
      final double cosB = math.cos(nextAngle);
      final double sinB = math.sin(nextAngle);
      final double c1x = cosA - alpha * sinA;
      final double c1y = sinA + alpha * cosA;
      final double c2x = cosB + alpha * sinB;
      final double c2y = sinB - alpha * cosB;
      path.cubicTo(
        _mapArcX(c1x, c1y, rx, ry, cosPhi, sinPhi, centerX),
        _mapArcY(c1x, c1y, rx, ry, cosPhi, sinPhi, centerY),
        _mapArcX(c2x, c2y, rx, ry, cosPhi, sinPhi, centerX),
        _mapArcY(c2x, c2y, rx, ry, cosPhi, sinPhi, centerY),
        _mapArcX(cosB, sinB, rx, ry, cosPhi, sinPhi, centerX),
        _mapArcY(cosB, sinB, rx, ry, cosPhi, sinPhi, centerY),
      );
      angle = nextAngle;
    }
  }

  double _mapArcX(
    double ux,
    double uy,
    double rx,
    double ry,
    double cosPhi,
    double sinPhi,
    double centerX,
  ) {
    final double px = ux * rx;
    final double py = uy * ry;
    return cosPhi * px - sinPhi * py + centerX;
  }

  double _mapArcY(
    double ux,
    double uy,
    double rx,
    double ry,
    double cosPhi,
    double sinPhi,
    double centerY,
  ) {
    final double px = ux * rx;
    final double py = uy * ry;
    return sinPhi * px + cosPhi * py + centerY;
  }

  bool _isCommand(int code) {
    return (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
  }

  void _skipSeparators() {
    while (index < source.length) {
      final int code = source.codeUnitAt(index);
      if (code == 0x20 ||
          code == 0x2C ||
          code == 0x0A ||
          code == 0x0D ||
          code == 0x09) {
        index++;
      } else {
        break;
      }
    }
  }

  double? _readNumber() {
    _skipSeparators();
    if (index >= source.length) {
      return null;
    }
    final int start = index;
    int code = source.codeUnitAt(index);
    if (code == 0x2B || code == 0x2D) {
      index++;
    }
    bool hasDigits = false;
    while (index < source.length) {
      code = source.codeUnitAt(index);
      if (code >= 0x30 && code <= 0x39) {
        hasDigits = true;
        index++;
      } else {
        break;
      }
    }
    if (index < source.length && source.codeUnitAt(index) == 0x2E) {
      index++;
      while (index < source.length) {
        code = source.codeUnitAt(index);
        if (code >= 0x30 && code <= 0x39) {
          hasDigits = true;
          index++;
        } else {
          break;
        }
      }
    }
    if (!hasDigits) {
      index = start;
      return null;
    }
    if (index < source.length) {
      code = source.codeUnitAt(index);
      if (code == 0x65 || code == 0x45) {
        final int exponentStart = index;
        index++;
        if (index < source.length) {
          code = source.codeUnitAt(index);
          if (code == 0x2B || code == 0x2D) {
            index++;
          }
        }
        bool hasExponentDigits = false;
        while (index < source.length) {
          code = source.codeUnitAt(index);
          if (code >= 0x30 && code <= 0x39) {
            hasExponentDigits = true;
            index++;
          } else {
            break;
          }
        }
        if (!hasExponentDigits) {
          index = exponentStart;
        }
      }
    }
    return double.parse(source.substring(start, index));
  }
}
