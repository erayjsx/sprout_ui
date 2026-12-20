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
  group('SeedContextualFloatingButton', () {
    testWidgets('renders solid withText source defaults and shadow',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedContextualFloatingButton(
            prefixIcon: const Icon(Icons.notifications),
            label: 'Notifications',
            onPressed: () {},
          ),
        ),
      );
      expect(find.text('Notifications'), findsOneWidget);
      final Text label = tester.widget<Text>(find.text('Notifications'));
      expect(label.style?.fontSize, 14);
      expect(label.style?.height, closeTo(19 / 14, 0.000001));
      expect(label.style?.fontWeight, FontWeight.w500);
      expect(label.style?.color, SeedColors.light.fgOnNeutralSolid);
      expect(label.maxLines, isNull);
      expect(label.softWrap, isNull);
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.backgroundColor, SeedColors.light.bgNeutralSolid);
      expect(
        surface.pressedBackgroundColor,
        SeedColors.light.bgNeutralSolidPressed,
      );
      expect(surface.borderRadius, BorderRadius.circular(9999));
      expect(surface.border, isNull);
      expect(
        surface.padding,
        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      );
      expect(surface.minHeight, 36);
      expect(surface.minWidth, isNull);
      expect(surface.isButton, isTrue);
      expect(surface.enabled, isTrue);
      expect(find.byType(Icon), findsOneWidget);
      expect(tester.getSize(find.byType(Icon)), const Size(16, 16));
      expect(
        _iconThemeOf(tester, Icons.notifications).color,
        SeedColors.light.fgOnNeutralSolid,
      );
      expect(
        tester.getSize(find.byType(SeedPressSurface)).height,
        36,
      );
      final double iconRight = tester.getTopRight(find.byType(Icon)).dx;
      final double labelLeft = tester.getTopLeft(find.text('Notifications')).dx;
      expect(labelLeft - iconRight, closeTo(4, 0.01));
      final BoxShadow shadow = _shadowOf(tester);
      expect(shadow.color, const Color(0x1F000000));
      expect(shadow.offset, const Offset(0, 4));
      expect(shadow.blurRadius, 16);
      expect(shadow.spreadRadius, 0);
    });

    testWidgets('rejects invalid content combinations',
        (WidgetTester tester) async {
      expect(
        () => SeedContextualFloatingButton(
          label: 'A',
          child: const Text('B'),
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedContextualFloatingButton(),
        throwsAssertionError,
      );
      expect(
        () => SeedContextualFloatingButton(
          layout: SeedContextualFloatingButtonLayout.iconOnly,
          label: 'A',
        ),
        throwsAssertionError,
      );
    });

    testWidgets('renders layer iconOnly layout with source metrics and label',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedContextualFloatingButton(
            icon: const Icon(Icons.add),
            variant: SeedContextualFloatingButtonVariant.layer,
            layout: SeedContextualFloatingButtonLayout.iconOnly,
            semanticLabel: 'Add item',
            onPressed: () {},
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
      expect(surface.semanticLabel, 'Add item');
      expect(surface.isButton, isTrue);
      expect(find.byType(Text), findsNothing);
      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(tester.getSize(find.byIcon(Icons.add)), const Size(22, 22));
      expect(
        _iconThemeOf(tester, Icons.add).color,
        SeedColors.light.fgNeutral,
      );
      expect(
        tester.getSize(find.byType(SeedPressSurface)),
        const Size(44, 44),
      );
    });

    testWidgets('supports custom child and default text style',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedContextualFloatingButton(
            variant: SeedContextualFloatingButtonVariant.layer,
            prefixIcon: const Icon(Icons.star),
            onPressed: () {},
            child: const Text('Custom'),
          ),
        ),
      );
      expect(find.text('Custom'), findsOneWidget);
      final DefaultTextStyle defaultStyle = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('Custom'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(defaultStyle.style.fontSize, 14);
      expect(defaultStyle.style.height, closeTo(19 / 14, 0.000001));
      expect(defaultStyle.style.fontWeight, FontWeight.w500);
      expect(defaultStyle.style.color, SeedColors.light.fgNeutral);
    });

    testWidgets('disabled button uses disabled colors and blocks interaction',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedContextualFloatingButton(
            prefixIcon: const Icon(Icons.add),
            label: 'Disabled',
            enabled: false,
            onPressed: () => taps++,
          ),
        ),
      );
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.enabled, isFalse);
      expect(surface.onTap, isNull);
      expect(surface.backgroundColor, SeedColors.light.bgDisabled);
      expect(surface.pressedBackgroundColor, SeedColors.light.bgDisabled);
      expect(surface.cursor, SystemMouseCursors.forbidden);
      expect(
        tester.widget<Text>(find.text('Disabled')).style?.color,
        SeedColors.light.fgDisabled,
      );
      expect(
        _iconThemeOf(tester, Icons.add).color,
        SeedColors.light.fgDisabled,
      );
      await tester.tap(find.text('Disabled'), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
      await tester.pumpWidget(
        _host(
          SeedContextualFloatingButton(
            key: const ValueKey<String>('null-callback'),
            label: 'No callback',
            onPressed: null,
          ),
        ),
      );
      final SeedPressSurface nullCallbackSurface = _surfaceOf(tester);
      expect(nullCallbackSurface.enabled, isFalse);
      expect(nullCallbackSurface.backgroundColor, SeedColors.light.bgDisabled);
    });

    testWidgets('loading shows progress circle and keeps source styling',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedContextualFloatingButton(
            variant: SeedContextualFloatingButtonVariant.solid,
            prefixIcon: const Icon(Icons.add),
            label: 'Saving',
            loading: true,
            onPressed: () => taps++,
          ),
        ),
      );
      expect(find.text('Saving'), findsOneWidget);
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(
        surface.backgroundColor,
        SeedColors.light.bgNeutralSolidPressed,
      );
      expect(surface.enabled, isTrue);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final CircularProgressIndicator progress =
          tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(progress.value, isNull);
      expect(progress.strokeWidth, 2);
      expect(progress.strokeCap, StrokeCap.round);
      expect(progress.backgroundColor, SeedColors.light.palette.gray700);
      expect(progress.valueColor?.value, SeedColors.light.fgOnNeutralSolid);
      expect(tester.getSize(find.byType(CircularProgressIndicator)).width, 16);
      expect(tester.getSize(find.byType(CircularProgressIndicator)).height, 16);
      final Opacity opacity = tester.widget<Opacity>(
        find
            .ancestor(of: find.text('Saving'), matching: find.byType(Opacity))
            .first,
      );
      expect(opacity.opacity, 0);
      expect(tester.getSize(find.byType(SeedPressSurface)).height, 36);
      await tester.tap(find.byType(SeedPressSurface));
      await tester.pump();
      expect(taps, 1);
      await tester.pumpWidget(
        _host(
          SeedContextualFloatingButton(
            key: const ValueKey<String>('layer-loading'),
            variant: SeedContextualFloatingButtonVariant.layer,
            layout: SeedContextualFloatingButtonLayout.iconOnly,
            icon: const Icon(Icons.add),
            semanticLabel: 'Adding',
            loading: true,
            onPressed: () {},
          ),
        ),
      );
      final SeedPressSurface layerSurface = _surfaceOf(tester);
      expect(layerSurface.backgroundColor,
          SeedColors.light.bgLayerFloatingPressed);
      final CircularProgressIndicator layerProgress =
          tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(layerProgress.backgroundColor, SeedColors.light.palette.gray500);
      expect(layerProgress.valueColor?.value, SeedColors.light.fgNeutral);
      expect(
        tester.getSize(find.byType(SeedPressSurface)),
        const Size(44, 44),
      );
    });

    testWidgets(
        'loading takes precedence over disabled while preserving disabled interaction state',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedContextualFloatingButton(
            prefixIcon: const Icon(Icons.add),
            label: 'Both',
            loading: true,
            enabled: false,
            onPressed: () => taps++,
          ),
        ),
      );
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.backgroundColor, SeedColors.light.bgNeutralSolidPressed);
      expect(surface.pressedBackgroundColor,
          SeedColors.light.bgNeutralSolidPressed);
      expect(surface.enabled, isFalse);
      expect(surface.onTap, isNull);
      expect(
        tester.widget<Text>(find.text('Both')).style?.color,
        SeedColors.light.fgDisabled,
      );
      await tester.tap(find.byType(SeedPressSurface), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('press feedback changes background and scale then restores',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedContextualFloatingButton(
            variant: SeedContextualFloatingButtonVariant.layer,
            prefixIcon: const Icon(Icons.add),
            label: 'Press',
            onPressed: () => taps++,
          ),
        ),
      );
      expect(_targetColor(tester), SeedColors.light.bgLayerFloating);
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(SeedPressSurface)),
      );
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pumpAndSettle();
      expect(_targetColor(tester), SeedColors.light.bgLayerFloatingPressed);
      expect(_scaleOf(tester), lessThan(1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(_targetColor(tester), SeedColors.light.bgLayerFloating);
      expect(_scaleOf(tester), closeTo(1, 0.0001));
    });

    testWidgets('skips press scale when animations are disabled',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedContextualFloatingButton(
            prefixIcon: const Icon(Icons.add),
            label: 'Reduced',
            onPressed: () {},
          ),
          disableAnimations: true,
        ),
      );
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(SeedPressSurface)),
      );
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_targetColor(tester), SeedColors.light.bgNeutralSolidPressed);
      expect(_scaleOf(tester), closeTo(1, 0.0001));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('supports focus node and renders focus ring',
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
          SeedContextualFloatingButton(
            prefixIcon: const Icon(Icons.add),
            label: 'Focus',
            focusNode: focusNode,
            onPressed: () {},
          ),
        ),
      );
      expect(_surfaceOf(tester).focusNode, same(focusNode));
      focusNode.requestFocus();
      await tester.pump();
      final List<CustomPaint> paints = _focusRingPaints(tester);
      expect(paints, hasLength(1));
      final dynamic painter = paints.single.foregroundPainter;
      expect(painter.color, SeedColors.light.strokeFocusRing);
      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(_focusRingPaints(tester), isEmpty);
    });

    testWidgets('uses dark theme tokens and shadow',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedContextualFloatingButton(
            prefixIcon: const Icon(Icons.add),
            label: 'Dark',
            onPressed: () {},
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.backgroundColor, SeedColors.dark.bgNeutralSolid);
      expect(
        surface.pressedBackgroundColor,
        SeedColors.dark.bgNeutralSolidPressed,
      );
      expect(
        tester.widget<Text>(find.text('Dark')).style?.color,
        SeedColors.dark.fgOnNeutralSolid,
      );
      final BoxShadow shadow = _shadowOf(tester);
      expect(shadow.color, const Color(0xCC000000));
      expect(shadow.offset, const Offset(0, 4));
      expect(shadow.blurRadius, 16);
      await tester.pumpWidget(
        _host(
          SeedContextualFloatingButton(
            key: const ValueKey<String>('dark-layer'),
            variant: SeedContextualFloatingButtonVariant.layer,
            prefixIcon: const Icon(Icons.add),
            label: 'Dark layer',
            onPressed: () {},
          ),
          theme: SeedTheme.dark(),
        ),
      );
      await tester.pumpAndSettle();
      final SeedPressSurface layerSurface = _surfaceOf(tester);
      expect(layerSurface.backgroundColor, SeedColors.dark.bgLayerFloating);
      expect(
        layerSurface.pressedBackgroundColor,
        SeedColors.dark.bgLayerFloatingPressed,
      );
      expect(
        tester.widget<Text>(find.text('Dark layer')).style?.color,
        SeedColors.dark.fgNeutral,
      );
    });

    testWidgets('hover applies pressed background unless disabled',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedContextualFloatingButton(
            variant: SeedContextualFloatingButtonVariant.layer,
            prefixIcon: const Icon(Icons.add),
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
          SeedColors.light.bgLayerFloatingPressed);
      expect(_targetColor(tester), SeedColors.light.bgLayerFloatingPressed);
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(
          _surfaceOf(tester).backgroundColor, SeedColors.light.bgLayerFloating);
      expect(_targetColor(tester), SeedColors.light.bgLayerFloating);
      await tester.pumpWidget(
        _host(
          SeedContextualFloatingButton(
            key: const ValueKey<String>('disabled-hover'),
            prefixIcon: const Icon(Icons.add),
            label: 'Disabled',
            enabled: false,
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await mouse.moveTo(tester.getCenter(find.byType(SeedPressSurface)));
      await tester.pumpAndSettle();
      expect(_surfaceOf(tester).backgroundColor, SeedColors.light.bgDisabled);
      expect(_targetColor(tester), SeedColors.light.bgDisabled);
    });
  });
}
