import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
}) {
  return MaterialApp(
    key: UniqueKey(),
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );
}

const ValueKey<String> _assetKey =
    ValueKey<String>('seed_content_placeholder_asset');

ColoredBox _backgroundOf(WidgetTester tester) {
  return tester.widget<ColoredBox>(
    find.descendant(
      of: find.byType(SeedContentPlaceholder),
      matching: find.byType(ColoredBox),
    ),
  );
}

CustomPaint _paintOf(WidgetTester tester) {
  return tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(SeedContentPlaceholder),
      matching: find.byType(CustomPaint),
    ),
  );
}

IconTheme _iconThemeOf(WidgetTester tester) {
  return tester.widget<IconTheme>(
    find
        .descendant(
          of: find.byType(SeedContentPlaceholder),
          matching: find.byType(IconTheme),
        )
        .first,
  );
}

void main() {
  group('SeedContentPlaceholder', () {
    testWidgets('renders source slot colors and default asset sizing',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 200,
            height: 200,
            child: SeedContentPlaceholder(),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(SeedContentPlaceholder)),
        const Size(200, 200),
      );
      expect(_backgroundOf(tester).color, SeedColors.light.palette.gray200);
      expect(
        tester.getSize(find.byKey(_assetKey)),
        const Size(100, 100),
      );
      expect(SeedContentPlaceholder.minAssetWidth, 16);
      expect(SeedContentPlaceholder.maxAssetWidth, 160);
      expect(SeedContentPlaceholder.assetHeightFraction, 0.5);
      final CustomPaint paint = _paintOf(tester);
      expect(paint.painter, isNotNull);
      expect(paint.painter!.shouldRepaint(paint.painter!), isFalse);
    });

    testWidgets('sizes the asset by half height clamped 16 to 160',
        (WidgetTester tester) async {
      const List<(double, double, double)> cases = <(double, double, double)>[
        (48, 48, 24),
        (200, 80, 40),
        (200, 120, 60),
        (200, 50, 25),
        (300, 300, 150),
        (320, 200, 100),
        (40, 120, 60),
        (40, 40, 20),
        (20, 20, 16),
        (400, 400, 160),
      ];
      for (final (double width, double height, double expected) in cases) {
        await tester.pumpWidget(
          _host(
            SizedBox(
              width: width,
              height: height,
              child: const SeedContentPlaceholder(),
            ),
          ),
        );
        expect(
          tester.getSize(find.byKey(_assetKey)),
          Size(expected, expected),
          reason: '${width}x$height',
        );
      }
    });

    testWidgets('supports explicit widget width and height overrides',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedContentPlaceholder(
            width: 120,
            height: 80,
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(SeedContentPlaceholder)),
        const Size(120, 80),
      );
      expect(tester.getSize(find.byKey(_assetKey)), const Size(40, 40));
    });

    testWidgets('renders every source preset and repaints on type change',
        (WidgetTester tester) async {
      expect(
        SeedContentPlaceholderType.values,
        <SeedContentPlaceholderType>[
          SeedContentPlaceholderType.defaultType,
          SeedContentPlaceholderType.buySell,
          SeedContentPlaceholderType.car,
          SeedContentPlaceholderType.commerce,
          SeedContentPlaceholderType.coupon,
          SeedContentPlaceholderType.food,
          SeedContentPlaceholderType.group,
          SeedContentPlaceholderType.image,
          SeedContentPlaceholderType.jobs,
          SeedContentPlaceholderType.business,
          SeedContentPlaceholderType.post,
          SeedContentPlaceholderType.realty,
        ],
      );
      CustomPainter? previous;
      for (final SeedContentPlaceholderType type
          in SeedContentPlaceholderType.values) {
        await tester.pumpWidget(
          _host(
            SizedBox(
              width: 120,
              height: 120,
              child: SeedContentPlaceholder(type: type),
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: type.name);
        final CustomPainter current = _paintOf(tester).painter!;
        expect(current.shouldRepaint(current), isFalse, reason: type.name);
        if (previous != null) {
          expect(
            previous.shouldRepaint(current),
            isTrue,
            reason: type.name,
          );
        }
        previous = current;
      }
    });

    testWidgets('uses light and dark palette tokens and custom colors',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 120,
            height: 120,
            child: SeedContentPlaceholder(),
          ),
        ),
      );
      final CustomPainter lightPainter = _paintOf(tester).painter!;
      expect(_backgroundOf(tester).color, SeedColors.light.palette.gray200);

      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 120,
            height: 120,
            child: SeedContentPlaceholder(),
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(_backgroundOf(tester).color, SeedColors.dark.palette.gray200);
      final CustomPainter darkPainter = _paintOf(tester).painter!;
      expect(lightPainter.shouldRepaint(darkPainter), isTrue);

      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 120,
            height: 120,
            child: SeedContentPlaceholder(
              backgroundColor: Color(0xFF112233),
              assetColor: Color(0xFF445566),
              child: Icon(Icons.image),
            ),
          ),
        ),
      );
      expect(_backgroundOf(tester).color, const Color(0xFF112233));
      expect(_iconThemeOf(tester).data.color, const Color(0xFF445566));
    });

    testWidgets('renders custom child assets with source asset color',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 150,
            height: 150,
            child: SeedContentPlaceholder(
              child: Icon(Icons.apple),
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.apple), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SeedContentPlaceholder),
          matching: find.byType(CustomPaint),
        ),
        findsNothing,
      );
      expect(
        _iconThemeOf(tester).data.color,
        SeedColors.light.palette.gray400,
      );
      expect(_iconThemeOf(tester).data.size, 75);
      expect(tester.getSize(find.byKey(_assetKey)), const Size(75, 75));
      expect(tester.getSize(find.byIcon(Icons.apple)), const Size(75, 75));

      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 150,
            height: 150,
            child: SeedContentPlaceholder(
              child: Icon(Icons.apple),
            ),
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(
        _iconThemeOf(tester).data.color,
        SeedColors.dark.palette.gray400,
      );
    });

    testWidgets('exposes optional image semantics only when labeled',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 100,
            height: 100,
            child: SeedContentPlaceholder(),
          ),
        ),
      );
      expect(find.bySemanticsLabel('No image'), findsNothing);
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 100,
            height: 100,
            child: SeedContentPlaceholder(semanticLabel: 'No image'),
          ),
        ),
      );
      expect(find.bySemanticsLabel('No image'), findsOneWidget);
      handle.dispose();
    });
  });
}
