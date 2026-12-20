import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

const ValueKey<String> _boundaryKey =
    ValueKey<String>('seed_progress_circle_test_boundary');
const ValueKey<String> _paintKey =
    ValueKey<String>('seed_progress_circle_paint');

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        final MediaQueryData media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(disableAnimations: disableAnimations),
          child: Scaffold(
            body: Center(
              child: RepaintBoundary(
                key: _boundaryKey,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: ColoredBox(
                    color: const Color(0xFF000000),
                    child: Center(child: child),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

Future<Color> _pixelOnCircle(
  WidgetTester tester,
  double angleRadians,
) async {
  final RenderRepaintBoundary boundary = tester.renderObject(
    find.byKey(_boundaryKey),
  );
  final ByteData? data = await tester.runAsync<ByteData?>(() async {
    final ui.Image image = await boundary.toImage();
    final ByteData? bytes = await image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );
    image.dispose();
    return bytes;
  });
  final Size size = tester.getSize(find.byType(SeedProgressCircle));
  final Offset topLeft = tester.getTopLeft(find.byType(SeedProgressCircle));
  final Offset boundaryTopLeft = tester.getTopLeft(find.byKey(_boundaryKey));
  final double thickness = size.width == 24 ? 3 : 5;
  final double radius = size.width / 2 - thickness / 2;
  final Offset center = Offset(
    topLeft.dx - boundaryTopLeft.dx + size.width / 2,
    topLeft.dy - boundaryTopLeft.dy + size.height / 2,
  );
  final double x = center.dx + math.cos(angleRadians) * radius;
  final double y = center.dy + math.sin(angleRadians) * radius;
  final int px = x.floor().clamp(0, 47);
  final int py = y.floor().clamp(0, 47);
  final int offset = (py * 48 + px) * 4;
  final Color result = Color.fromARGB(
    data!.getUint8(offset + 3),
    data.getUint8(offset),
    data.getUint8(offset + 1),
    data.getUint8(offset + 2),
  );
  return result;
}

void _expectColorClose(Color actual, Color expected, {double tolerance = 2}) {
  expect(actual.a * 255, closeTo(expected.a * 255, tolerance));
  expect(actual.r * 255, closeTo(expected.r * 255, tolerance));
  expect(actual.g * 255, closeTo(expected.g * 255, tolerance));
  expect(actual.b * 255, closeTo(expected.b * 255, tolerance));
}

void main() {
  group('SeedProgressCircle', () {
    testWidgets('matches source size defaults and thickness render extent',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedProgressCircle(value: 40)));
      expect(
        tester.getSize(find.byType(SeedProgressCircle)),
        const Size(40, 40),
      );
      expect(tester.getSize(find.byKey(_paintKey)), const Size(40, 40));

      await tester.pumpWidget(
        _host(
          const SeedProgressCircle(
            size: SeedProgressCircleSize.size24,
            value: 40,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(SeedProgressCircle)),
        const Size(24, 24),
      );
      expect(tester.getSize(find.byKey(_paintKey)), const Size(24, 24));
    });

    testWidgets('renders source tone track and range colors',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const SeedProgressCircle(
            tone: SeedProgressCircleTone.neutral,
            value: 50,
          ),
        ),
      );
      await tester.pumpAndSettle();
      _expectColorClose(
        await _pixelOnCircle(tester, -math.pi / 2),
        colors.palette.gray500,
      );
      _expectColorClose(
        await _pixelOnCircle(tester, math.pi),
        Color.alphaBlend(
          colors.bgNeutralWeakAlpha,
          const Color(0xFF000000),
        ),
      );

      await tester.pumpWidget(
        _host(
          const SeedProgressCircle(
            tone: SeedProgressCircleTone.brand,
            value: 50,
          ),
        ),
      );
      await tester.pumpAndSettle();
      _expectColorClose(
        await _pixelOnCircle(tester, -math.pi / 2),
        colors.bgBrandSolid,
      );
      _expectColorClose(
        await _pixelOnCircle(tester, math.pi),
        colors.palette.carrot200,
      );

      await tester.pumpWidget(
        _host(
          const SeedProgressCircle(
            tone: SeedProgressCircleTone.staticWhite,
            value: 50,
          ),
        ),
      );
      await tester.pumpAndSettle();
      _expectColorClose(
        await _pixelOnCircle(tester, -math.pi / 2),
        colors.palette.staticWhite,
      );
      _expectColorClose(
        await _pixelOnCircle(tester, math.pi),
        Color.alphaBlend(
          colors.palette.staticWhiteAlpha300,
          const Color(0xFF000000),
        ),
      );

      await tester.pumpWidget(
        _host(
          const SeedProgressCircle(
            value: 50,
            trackColor: Color(0xFF112233),
            rangeColor: Color(0xFF445566),
          ),
        ),
      );
      await tester.pumpAndSettle();
      _expectColorClose(
        await _pixelOnCircle(tester, -math.pi / 2),
        const Color(0xFF445566),
      );
      _expectColorClose(
        await _pixelOnCircle(tester, math.pi),
        const Color(0xFF112233),
      );
    });

    testWidgets('starts range at top, rotates clockwise, and clamps values',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedProgressCircle(
            tone: SeedProgressCircleTone.brand,
            value: 25,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final Color range = SeedColors.light.bgBrandSolid;
      final Color track = SeedColors.light.palette.carrot200;
      _expectColorClose(await _pixelOnCircle(tester, -math.pi / 2), range);
      _expectColorClose(await _pixelOnCircle(tester, 0), range);
      _expectColorClose(await _pixelOnCircle(tester, math.pi / 2), track);
      _expectColorClose(await _pixelOnCircle(tester, math.pi), track);

      await tester.pumpWidget(
        _host(
          const SeedProgressCircle(
            tone: SeedProgressCircleTone.brand,
            value: 150,
          ),
        ),
      );
      await tester.pumpAndSettle();
      _expectColorClose(await _pixelOnCircle(tester, -math.pi / 2), range);
      _expectColorClose(await _pixelOnCircle(tester, math.pi / 2), range);
      _expectColorClose(await _pixelOnCircle(tester, math.pi), range);

      await tester.pumpWidget(
        _host(
          const SeedProgressCircle(
            tone: SeedProgressCircleTone.brand,
            value: -10,
          ),
        ),
      );
      await tester.pumpAndSettle();
      _expectColorClose(await _pixelOnCircle(tester, -math.pi / 2), track);
      _expectColorClose(await _pixelOnCircle(tester, math.pi / 2), track);
    });

    testWidgets('hides range at zero and supports custom value ranges',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedProgressCircle(
            tone: SeedProgressCircleTone.brand,
            value: 0,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final Color track = SeedColors.light.palette.carrot200;
      _expectColorClose(await _pixelOnCircle(tester, -math.pi / 2), track);
      _expectColorClose(await _pixelOnCircle(tester, math.pi / 2), track);

      await tester.pumpWidget(
        _host(
          const SeedProgressCircle(
            tone: SeedProgressCircleTone.brand,
            value: 25,
            minValue: 0,
            maxValue: 50,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final Color range = SeedColors.light.bgBrandSolid;
      _expectColorClose(await _pixelOnCircle(tester, -math.pi / 2), range);
      _expectColorClose(await _pixelOnCircle(tester, 0), range);
      _expectColorClose(await _pixelOnCircle(tester, math.pi), track);

      await tester.pumpWidget(
        _host(
          const SeedProgressCircle(
            tone: SeedProgressCircleTone.brand,
            value: 10,
            minValue: 10,
            maxValue: 10,
          ),
        ),
      );
      await tester.pumpAndSettle();
      _expectColorClose(await _pixelOnCircle(tester, -math.pi / 2), track);
    });

    testWidgets('animates determinate length over source duration and curve',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedProgressCircle(
            tone: SeedProgressCircleTone.brand,
            value: 0,
          ),
        ),
      );
      await tester.pumpWidget(
        _host(
          const SeedProgressCircle(
            tone: SeedProgressCircleTone.brand,
            value: 100,
          ),
        ),
      );
      await tester.pump();
      final Color range = SeedColors.light.bgBrandSolid;
      final Color track = SeedColors.light.palette.carrot200;
      final double latePoint = -math.pi / 2 + math.pi * 2 * 0.9;
      _expectColorClose(await _pixelOnCircle(tester, latePoint), track);
      await tester.pump(const Duration(milliseconds: 150));
      _expectColorClose(await _pixelOnCircle(tester, latePoint), track);
      _expectColorClose(await _pixelOnCircle(tester, math.pi / 2), range);
      await tester.pump(const Duration(milliseconds: 150));
      _expectColorClose(await _pixelOnCircle(tester, latePoint), range);
      _expectColorClose(await _pixelOnCircle(tester, math.pi / 2), range);
    });

    testWidgets('animates indeterminate rotation and arc without settling',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedProgressCircle(tone: SeedProgressCircleTone.brand)),
      );
      Transform transform = tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(SeedProgressCircle),
              matching: find.byType(Transform),
            )
            .first,
      );
      double angleOf(Transform value) {
        final Matrix4 matrix = value.transform;
        return math.atan2(matrix.storage[1], matrix.storage[0]);
      }

      expect(angleOf(transform), closeTo(0, 0.0001));
      final Color track = SeedColors.light.palette.carrot200;
      final Color range = SeedColors.light.bgBrandSolid;
      _expectColorClose(await _pixelOnCircle(tester, -math.pi / 2), track);
      await tester.pump(const Duration(milliseconds: 600));
      transform = tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(SeedProgressCircle),
              matching: find.byType(Transform),
            )
            .first,
      );
      final double expectedRotation =
          const Cubic(0.35, 0.25, 0.65, 0.75).transform(0.5) * 2 * math.pi;
      expect(
        angleOf(transform),
        closeTo(
          math.atan2(math.sin(expectedRotation), math.cos(expectedRotation)),
          0.0001,
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      bool foundRange = false;
      for (int i = 0; i < 72; i++) {
        final Color pixel =
            await _pixelOnCircle(tester, -math.pi / 2 + i * math.pi * 2 / 72);
        if ((pixel.r - range.r).abs() < 0.02 &&
            (pixel.g - range.g).abs() < 0.02 &&
            (pixel.b - range.b).abs() < 0.02) {
          foundRange = true;
          break;
        }
      }
      expect(foundRange, isTrue);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.binding.hasScheduledFrame, isTrue);
    });

    testWidgets('stops indeterminate ticker when switching to determinate',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedProgressCircle()));
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpWidget(_host(const SeedProgressCircle(value: 40)));
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('exposes source semantics for determinate and indeterminate',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(const SeedProgressCircle(value: 40)));
      SemanticsNode node = tester.getSemantics(
        find.byType(SeedProgressCircle),
      );
      expect(node.label, isEmpty);
      expect(node.value, '40 percent');

      await tester.pumpWidget(
        _host(
          const SeedProgressCircle(
            value: 100,
            minValue: 0,
            maxValue: 200,
            semanticLabel: 'Upload progress',
          ),
        ),
      );
      await tester.pumpAndSettle();
      node = tester.getSemantics(find.byType(SeedProgressCircle));
      expect(node.label, 'Upload progress');
      expect(node.value, '50 percent');

      await tester.pumpWidget(
        _host(
          const SeedProgressCircle(
            value: 250,
            minValue: 0,
            maxValue: 200,
          ),
        ),
      );
      await tester.pumpAndSettle();
      node = tester.getSemantics(find.byType(SeedProgressCircle));
      expect(node.value, '100 percent');

      await tester.pumpWidget(
        _host(const SeedProgressCircle(semanticLabel: 'Loading')),
      );
      node = tester.getSemantics(find.byType(SeedProgressCircle));
      expect(node.label, 'Loading');
      expect(node.value, 'loading...');
      handle.dispose();
    });
  });
}
