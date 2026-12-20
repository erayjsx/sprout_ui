import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
}) {
  return MaterialApp(
    key: UniqueKey(),
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        final MediaQueryData media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(disableAnimations: disableAnimations),
          child: Scaffold(body: Center(child: child)),
        );
      },
    ),
  );
}

ClipRRect _clipOf(WidgetTester tester) {
  return tester.widget<ClipRRect>(
    find.descendant(
      of: find.byType(SeedSkeleton),
      matching: find.byType(ClipRRect),
    ),
  );
}

ColoredBox _backgroundOf(WidgetTester tester) {
  return tester.widget<ColoredBox>(
    find
        .descendant(
          of: find.byType(SeedSkeleton),
          matching: find.byType(ColoredBox),
        )
        .first,
  );
}

LinearGradient _gradientOf(WidgetTester tester) {
  final DecoratedBox box = tester.widget<DecoratedBox>(
    find.descendant(
      of: find.byType(SeedSkeleton),
      matching: find.byWidgetPredicate(
        (Widget widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).gradient is LinearGradient,
      ),
    ),
  );
  return (box.decoration as BoxDecoration).gradient! as LinearGradient;
}

double _translationX(WidgetTester tester) {
  return tester
      .widget<FractionalTranslation>(
        find.descendant(
          of: find.byType(SeedSkeleton),
          matching: find.byType(FractionalTranslation),
        ),
      )
      .translation
      .dx;
}

void main() {
  group('SeedSkeleton', () {
    testWidgets('renders source defaults size radius and colors',
        (WidgetTester tester) async {
      expect(
        SeedSkeleton.shimmerDuration,
        const Duration(milliseconds: 1500),
      );
      await tester.pumpWidget(
        _host(const SeedSkeleton(width: 120, height: 20)),
      );
      expect(find.byType(SeedSkeleton), findsOneWidget);
      expect(
        tester.getSize(find.byType(SeedSkeleton)),
        const Size(120, 20),
      );
      expect(_backgroundOf(tester).color, SeedColors.light.palette.gray200);
      expect(_clipOf(tester).borderRadius, BorderRadius.circular(8));
      final LinearGradient gradient = _gradientOf(tester);
      expect(
        gradient.colors,
        const <Color>[
          Color(0x00FFFFFF),
          Color(0xABFFFFFF),
          Color(0xABFFFFFF),
          Color(0x00FFFFFF),
        ],
      );
      expect(gradient.stops, const <double>[0, 0.46, 0.54, 1]);
      expect(gradient.begin, Alignment.centerLeft);
      expect(gradient.end, Alignment.centerRight);
    });

    testWidgets('renders every radius using theme radii tokens',
        (WidgetTester tester) async {
      const SeedRadii custom = SeedRadii(r2: 10, r4: 20, full: 500);
      const Map<SeedSkeletonRadius, double> expected =
          <SeedSkeletonRadius, double>{
        SeedSkeletonRadius.r0: 0,
        SeedSkeletonRadius.r8: 10,
        SeedSkeletonRadius.r16: 20,
        SeedSkeletonRadius.full: 500,
      };
      for (final SeedSkeletonRadius radius in SeedSkeletonRadius.values) {
        await tester.pumpWidget(
          _host(
            SeedSkeleton(
              key: ValueKey<SeedSkeletonRadius>(radius),
              width: 40,
              height: 40,
              radius: radius,
            ),
            theme: SeedTheme.light(radii: custom),
          ),
        );
        expect(
          _clipOf(tester).borderRadius,
          BorderRadius.circular(expected[radius]!),
          reason: radius.name,
        );
      }
    });

    testWidgets('renders neutral and magic tones in light and dark themes',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSkeleton(
            width: 80,
            height: 16,
            tone: SeedSkeletonTone.neutral,
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(
        _backgroundOf(tester).color,
        SeedColors.dark.palette.gray200,
      );
      expect(
        _gradientOf(tester).colors,
        const <Color>[
          Color(0x00FFFFFF),
          Color(0x1AFFFFFF),
          Color(0x1AFFFFFF),
          Color(0x00FFFFFF),
        ],
      );

      await tester.pumpWidget(
        _host(
          const SeedSkeleton(
            key: ValueKey<String>('magic-light'),
            width: 80,
            height: 16,
            tone: SeedSkeletonTone.magic,
          ),
        ),
      );
      expect(_backgroundOf(tester).color, SeedColors.light.bgMagicWeak);
      expect(
        _gradientOf(tester).colors,
        const <Color>[
          Color(0x00FFF9F5),
          Color(0xCCFFF9F5),
          Color(0xCCFFF9F5),
          Color(0x00FFF9F5),
        ],
      );

      await tester.pumpWidget(
        _host(
          const SeedSkeleton(
            key: ValueKey<String>('magic-dark'),
            width: 80,
            height: 16,
            tone: SeedSkeletonTone.magic,
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(_backgroundOf(tester).color, SeedColors.dark.bgMagicWeak);
      expect(
        _gradientOf(tester).colors,
        const <Color>[
          Color(0x00FFF9F5),
          Color(0x1AFFF9F5),
          Color(0x1AFFF9F5),
          Color(0x00FFF9F5),
        ],
      );
    });

    testWidgets('animates shimmer across the skeleton with easing',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedSkeleton(width: 100, height: 20)),
      );
      expect(_translationX(tester), closeTo(-1, 0.000001));
      await tester.pump(const Duration(milliseconds: 375));
      final double expected = -1 + 2 * SeedMotion.easing.transform(0.25);
      expect(_translationX(tester), closeTo(expected, 0.0001));
      await tester.pump(const Duration(milliseconds: 375));
      final double expectedHalf = -1 + 2 * SeedMotion.easing.transform(0.5);
      expect(_translationX(tester), closeTo(expectedHalf, 0.0001));
      await tester.pump(const Duration(milliseconds: 1500));
      expect(_translationX(tester), lessThanOrEqualTo(1));
      expect(_translationX(tester), greaterThanOrEqualTo(-1));
    });

    testWidgets('disables shimmer when animations are disabled',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSkeleton(width: 100, height: 20),
          disableAnimations: true,
        ),
      );
      expect(
        find.descendant(
          of: find.byType(SeedSkeleton),
          matching: find.byType(FractionalTranslation),
        ),
        findsNothing,
      );
      expect(_backgroundOf(tester).color, SeedColors.light.palette.gray200);
      await tester.pump(const Duration(milliseconds: 750));
      expect(
        find.descendant(
          of: find.byType(SeedSkeleton),
          matching: find.byType(FractionalTranslation),
        ),
        findsNothing,
      );
    });

    testWidgets('excludes decorative semantics and supports a label',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const SeedSkeleton(width: 100, height: 20)),
      );
      expect(find.byType(ExcludeSemantics), findsWidgets);
      expect(find.bySemanticsLabel('Loading'), findsNothing);
      await tester.pumpWidget(
        _host(
          const SeedSkeleton(
            key: ValueKey<String>('labeled'),
            width: 100,
            height: 20,
            semanticLabel: 'Loading',
          ),
        ),
      );
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      handle.dispose();
    });
  });
}
