import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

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
          child: Scaffold(body: Center(child: child)),
        );
      },
    ),
  );
}

SeedPressSurface _surfaceOf(WidgetTester tester) {
  return tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
}

Color? _targetColor(WidgetTester tester) {
  final AnimatedContainer container = tester.widget<AnimatedContainer>(
    find.descendant(
      of: find.byType(SeedPressSurface),
      matching: find.byType(AnimatedContainer),
    ),
  );
  return (container.decoration! as BoxDecoration).color;
}

double _scaleOf(WidgetTester tester) {
  final Transform transform = tester.widget<Transform>(
    find
        .descendant(
          of: find.byType(SeedPressSurface),
          matching: find.byType(Transform),
        )
        .first,
  );
  return transform.transform.storage[0];
}

IconThemeData _iconThemeOf(WidgetTester tester, IconData icon) {
  final Finder themeFinder = find
      .ancestor(of: find.byIcon(icon), matching: find.byType(IconTheme))
      .first;
  return tester.widget<IconTheme>(themeFinder).data;
}

List<CustomPaint> _focusRingPaints(WidgetTester tester) {
  return tester
      .widgetList<CustomPaint>(
    find.descendant(
      of: find.byType(SeedPressSurface),
      matching: find.byType(CustomPaint),
    ),
  )
      .where((CustomPaint paint) {
    final CustomPainter? painter = paint.foregroundPainter;
    return painter != null &&
        painter.runtimeType.toString().contains('SeedFocusRingPainter');
  }).toList();
}

BoxShadow _shadowOf(WidgetTester tester) {
  final Iterable<DecoratedBox> boxes = tester.widgetList<DecoratedBox>(
    find.ancestor(
      of: find.byType(SeedPressSurface),
      matching: find.byType(DecoratedBox),
    ),
  );
  for (final DecoratedBox box in boxes) {
    final Decoration decoration = box.decoration;
    if (decoration is BoxDecoration &&
        decoration.boxShadow != null &&
        decoration.boxShadow!.isNotEmpty) {
      return decoration.boxShadow!.first;
    }
  }
  throw StateError('Shadow decoration not found');
}

void main() {
  group('SeedFloatingActionButton', () {
    testWidgets('renders extended source defaults and shadow',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedFloatingActionButton(
            icon: const Icon(Icons.add),
            label: 'Compose',
            onPressed: () => taps++,
          ),
        ),
      );
      expect(find.text('Compose'), findsOneWidget);
      final Text label = tester.widget<Text>(find.text('Compose'));
      expect(label.style?.fontSize, 16);
      expect(label.style?.height, closeTo(22 / 16, 0.000001));
      expect(label.style?.fontWeight, FontWeight.w700);
      expect(label.style?.color, SeedColors.light.fgOnBrandSolid);
      expect(label.maxLines, 1);
      expect(label.softWrap, isFalse);
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.backgroundColor, SeedColors.light.bgBrandSolid);
      expect(
        surface.pressedBackgroundColor,
        SeedColors.light.bgBrandSolidPressed,
      );
      expect(surface.borderRadius, BorderRadius.circular(9999));
      expect(
        surface.padding,
        const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      );
      expect(surface.minHeight, 48);
      expect(surface.isButton, isTrue);
      expect(surface.enabled, isTrue);
      expect(find.byType(Icon), findsOneWidget);
      expect(tester.getSize(find.byType(Icon)), const Size(16, 16));
      expect(
        _iconThemeOf(tester, Icons.add).color,
        SeedColors.light.fgOnBrandSolid,
      );
      expect(tester.getSize(find.byType(SeedPressSurface)).height, 48);
      final double iconRight = tester.getTopRight(find.byType(Icon)).dx;
      final double labelLeft = tester.getTopLeft(find.text('Compose')).dx;
      expect(labelLeft - iconRight, closeTo(4, 0.01));
      final BoxShadow shadow = _shadowOf(tester);
      expect(shadow.color, const Color(0x1F000000));
      expect(shadow.offset, const Offset(0, 4));
      expect(shadow.blurRadius, 16);
      expect(shadow.spreadRadius, 0);
      await tester.tap(find.byType(SeedPressSurface));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('collapsed mode uses 56 size, 24 icon, and hidden label',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedFloatingActionButton(
            icon: const Icon(Icons.edit),
            label: 'Write',
            extended: false,
            onPressed: () {},
          ),
        ),
      );
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.backgroundColor, SeedColors.light.bgBrandSolid);
      expect(
          surface.pressedBackgroundColor, SeedColors.light.bgBrandSolidPressed);
      expect(surface.padding, EdgeInsets.zero);
      expect(surface.minWidth, 56);
      expect(surface.minHeight, 56);
      expect(surface.semanticLabel, 'Write');
      expect(
        tester.getSize(find.byType(SeedPressSurface)),
        const Size(56, 56),
      );
      expect(find.byIcon(Icons.edit), findsOneWidget);
      expect(tester.getSize(find.byIcon(Icons.edit)), const Size(24, 24));
      expect(
        _iconThemeOf(tester, Icons.edit).color,
        SeedColors.light.fgOnBrandSolid,
      );
      expect(find.text('Write'), findsOneWidget);
      final Opacity opacity = tester.widget<Opacity>(
        find
            .ancestor(of: find.text('Write'), matching: find.byType(Opacity))
            .first,
      );
      expect(opacity.opacity, 0);
      expect(
        find.ancestor(
          of: find.text('Write'),
          matching: find.byType(ExcludeSemantics),
        ),
        findsWidgets,
      );
      await tester.pumpWidget(
        _host(
          SeedFloatingActionButton(
            key: const ValueKey<String>('custom-label'),
            icon: const Icon(Icons.edit),
            label: 'Write',
            semanticLabel: 'Create a post',
            extended: false,
            onPressed: () {},
          ),
        ),
      );
      expect(_surfaceOf(tester).semanticLabel, 'Create a post');
    });

    testWidgets('animates extended size with d4 and respects reduced motion',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedFloatingActionButton(
            icon: const Icon(Icons.edit),
            label: 'Write',
            onPressed: () {},
          ),
        ),
      );
      final Finder tweenFinder = find
          .descendant(
            of: find.byType(SeedFloatingActionButton),
            matching: find.byType(TweenAnimationBuilder<double>),
          )
          .first;
      final TweenAnimationBuilder<double> animated =
          tester.widget<TweenAnimationBuilder<double>>(tweenFinder);
      expect(animated.duration, SeedMotion.d4);
      await tester.pumpWidget(
        _host(
          SeedFloatingActionButton(
            icon: const Icon(Icons.edit),
            label: 'Write',
            extended: false,
            onPressed: () {},
          ),
          disableAnimations: true,
        ),
      );
      await tester.pumpAndSettle();
      final TweenAnimationBuilder<double> reduced =
          tester.widget<TweenAnimationBuilder<double>>(tweenFinder);
      expect(reduced.duration, Duration.zero);
      expect(
        tester.getSize(find.byType(SeedPressSurface)),
        const Size(56, 56),
      );
    });

    testWidgets('disabled button blocks interaction and keeps source colors',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedFloatingActionButton(
            icon: const Icon(Icons.add),
            label: 'Disabled',
            enabled: false,
            onPressed: () => taps++,
          ),
        ),
      );
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.enabled, isFalse);
      expect(surface.onTap, isNull);
      expect(surface.backgroundColor, SeedColors.light.bgBrandSolid);
      expect(
          surface.pressedBackgroundColor, SeedColors.light.bgBrandSolidPressed);
      expect(surface.cursor, SystemMouseCursors.forbidden);
      await tester.tap(find.byType(SeedPressSurface), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
      await tester.pumpWidget(
        _host(
          SeedFloatingActionButton(
            key: const ValueKey<String>('no-callback'),
            icon: const Icon(Icons.add),
            label: 'No callback',
          ),
        ),
      );
      expect(_surfaceOf(tester).enabled, isFalse);
    });

    testWidgets('press feedback, reduced motion, and focus ring',
        (WidgetTester tester) async {
      final FocusHighlightStrategy previousFocusHighlightStrategy =
          FocusManager.instance.highlightStrategy;
      addTearDown(() {
        FocusManager.instance.highlightStrategy =
            previousFocusHighlightStrategy;
      });
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          SeedFloatingActionButton(
            icon: const Icon(Icons.add),
            label: 'Press',
            focusNode: focusNode,
            onPressed: () {},
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      final List<CustomPaint> paints = _focusRingPaints(tester);
      expect(paints, hasLength(1));
      final dynamic painter = paints.single.foregroundPainter;
      expect(painter.color, SeedColors.light.strokeFocusRing);
      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(_focusRingPaints(tester), isEmpty);
      expect(_targetColor(tester), SeedColors.light.bgBrandSolid);
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(SeedPressSurface)),
      );
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pumpAndSettle();
      expect(_targetColor(tester), SeedColors.light.bgBrandSolidPressed);
      expect(_scaleOf(tester), lessThan(1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_targetColor(tester), SeedColors.light.bgBrandSolid);
      expect(_scaleOf(tester), closeTo(1, 0.0001));
      await tester.pumpWidget(
        _host(
          SeedFloatingActionButton(
            key: const ValueKey<String>('reduced'),
            icon: const Icon(Icons.add),
            label: 'Reduced',
            onPressed: () {},
          ),
          disableAnimations: true,
        ),
      );
      final TestGesture reducedGesture = await tester.startGesture(
        tester.getCenter(find.byType(SeedPressSurface)),
      );
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_scaleOf(tester), closeTo(1, 0.0001));
      await reducedGesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('uses dark theme tokens and shadow',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedFloatingActionButton(
            icon: const Icon(Icons.add),
            label: 'Dark',
            onPressed: () {},
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.backgroundColor, SeedColors.dark.bgBrandSolid);
      expect(
        surface.pressedBackgroundColor,
        SeedColors.dark.bgBrandSolidPressed,
      );
      expect(
        tester.widget<Text>(find.text('Dark')).style?.color,
        SeedColors.dark.fgOnBrandSolid,
      );
      final BoxShadow shadow = _shadowOf(tester);
      expect(shadow.color, const Color(0xCC000000));
      expect(shadow.offset, const Offset(0, 4));
      expect(shadow.blurRadius, 16);
    });

    testWidgets('hover uses the pressed background and caps extended width',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedFloatingActionButton(
            icon: const Icon(Icons.add),
            label: 'Hover',
            onPressed: () {},
          ),
        ),
      );
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(SeedPressSurface)));
      await tester.pumpAndSettle();
      expect(_surfaceOf(tester).backgroundColor,
          SeedColors.light.bgBrandSolidPressed);
      expect(_targetColor(tester), SeedColors.light.bgBrandSolidPressed);
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_surfaceOf(tester).backgroundColor, SeedColors.light.bgBrandSolid);
      expect(_targetColor(tester), SeedColors.light.bgBrandSolid);
      await tester.pumpWidget(
        _host(
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SeedFloatingActionButton(
              key: const ValueKey<String>('long-label'),
              icon: const Icon(Icons.add),
              label: List<String>.filled(120, 'A').join(),
              onPressed: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(SeedPressSurface)).width,
        closeTo(999, 0.001),
      );
    });
  });

  group('SeedFab', () {
    testWidgets('renders legacy source size, colors, shadow, and tap',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedFab(
            icon: const Icon(Icons.add),
            onPressed: () => taps++,
          ),
        ),
      );
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.backgroundColor, SeedColors.light.bgLayerFloating);
      expect(
        surface.pressedBackgroundColor,
        SeedColors.light.bgLayerFloatingPressed,
      );
      expect(surface.borderRadius, BorderRadius.circular(9999));
      expect(surface.padding, EdgeInsets.zero);
      expect(surface.minWidth, 44);
      expect(surface.minHeight, 44);
      expect(surface.isButton, isTrue);
      expect(
        tester.getSize(find.byType(SeedPressSurface)),
        const Size(44, 44),
      );
      expect(tester.getSize(find.byIcon(Icons.add)), const Size(22, 22));
      expect(
        _iconThemeOf(tester, Icons.add).color,
        SeedColors.light.fgNeutral,
      );
      final BoxShadow shadow = _shadowOf(tester);
      expect(shadow.color, const Color(0x26000000));
      expect(shadow.offset, const Offset(0, 2));
      expect(shadow.blurRadius, 6);
      expect(shadow.spreadRadius, 0);
      await tester.tap(find.byType(SeedPressSurface));
      await tester.pump();
      expect(taps, 1);
      await tester.pumpWidget(
        _host(
          SeedFab(
            key: const ValueKey<String>('disabled-fab'),
            icon: const Icon(Icons.add),
            enabled: false,
            onPressed: () => taps++,
          ),
        ),
      );
      final SeedPressSurface disabledSurface = _surfaceOf(tester);
      expect(disabledSurface.enabled, isFalse);
      expect(disabledSurface.onTap, isNull);
      expect(disabledSurface.cursor, SystemMouseCursors.forbidden);
      await tester.tap(find.byType(SeedPressSurface), warnIfMissed: false);
      await tester.pump();
      expect(taps, 1);
    });
  });

  group('SeedExtendedFab', () {
    testWidgets('renders small neutralSolid source defaults',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedExtendedFab(
            prefixIcon: const Icon(Icons.add),
            label: 'Create',
            onPressed: () {},
          ),
        ),
      );
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.backgroundColor, SeedColors.light.bgNeutralSolid);
      expect(
        surface.pressedBackgroundColor,
        SeedColors.light.bgNeutralSolidPressed,
      );
      expect(surface.borderRadius, BorderRadius.circular(9999));
      expect(
        surface.padding,
        const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      );
      expect(surface.minHeight, 40);
      expect(tester.getSize(find.byType(SeedPressSurface)).height, 40);
      final Text label = tester.widget<Text>(find.text('Create'));
      expect(label.style?.fontSize, 14);
      expect(label.style?.height, closeTo(19 / 14, 0.000001));
      expect(label.style?.fontWeight, FontWeight.w500);
      expect(label.style?.color, SeedColors.light.fgOnNeutralSolid);
      expect(tester.getSize(find.byIcon(Icons.add)), const Size(16, 16));
      expect(
        _iconThemeOf(tester, Icons.add).color,
        SeedColors.light.fgOnNeutralSolid,
      );
      final double iconRight = tester.getTopRight(find.byIcon(Icons.add)).dx;
      final double labelLeft = tester.getTopLeft(find.text('Create')).dx;
      expect(labelLeft - iconRight, closeTo(4, 0.01));
      final BoxShadow shadow = _shadowOf(tester);
      expect(shadow.color, const Color(0x26000000));
      expect(shadow.offset, const Offset(0, 2));
      expect(shadow.blurRadius, 6);
      expect(shadow.spreadRadius, 0);
    });

    testWidgets('renders medium layerFloating metrics and colors',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedExtendedFab(
            prefixIcon: const Icon(Icons.add),
            label: 'Create',
            variant: SeedExtendedFabVariant.layerFloating,
            size: SeedExtendedFabSize.medium,
            onPressed: () => taps++,
          ),
        ),
      );
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.backgroundColor, SeedColors.light.bgLayerFloating);
      expect(
        surface.pressedBackgroundColor,
        SeedColors.light.bgLayerFloatingPressed,
      );
      expect(
        surface.padding,
        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      );
      expect(surface.minHeight, 48);
      expect(tester.getSize(find.byType(SeedPressSurface)).height, 48);
      final Text label = tester.widget<Text>(find.text('Create'));
      expect(label.style?.fontSize, 16);
      expect(label.style?.height, closeTo(22 / 16, 0.000001));
      expect(label.style?.fontWeight, FontWeight.w700);
      expect(label.style?.color, SeedColors.light.fgNeutral);
      expect(
        _iconThemeOf(tester, Icons.add).color,
        SeedColors.light.fgNeutral,
      );
      await tester.tap(find.byType(SeedPressSurface));
      await tester.pump();
      expect(taps, 1);
      await tester.pumpWidget(
        _host(
          SeedExtendedFab(
            key: const ValueKey<String>('disabled-extended'),
            label: 'Disabled',
            enabled: false,
            onPressed: () => taps++,
          ),
        ),
      );
      final SeedPressSurface disabledSurface = _surfaceOf(tester);
      expect(disabledSurface.enabled, isFalse);
      expect(disabledSurface.onTap, isNull);
      expect(disabledSurface.cursor, SystemMouseCursors.forbidden);
      await tester.tap(find.byType(SeedPressSurface), warnIfMissed: false);
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('uses dark theme tokens', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedExtendedFab(
            prefixIcon: const Icon(Icons.add),
            label: 'Dark',
            variant: SeedExtendedFabVariant.layerFloating,
            onPressed: () {},
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.backgroundColor, SeedColors.dark.bgLayerFloating);
      expect(
        surface.pressedBackgroundColor,
        SeedColors.dark.bgLayerFloatingPressed,
      );
      expect(
        tester.widget<Text>(find.text('Dark')).style?.color,
        SeedColors.dark.fgNeutral,
      );
    });
  });
}
