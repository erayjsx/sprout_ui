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
    themeAnimationDuration: Duration.zero,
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

Color _borderColor(BoxBorder? border) {
  return (border! as Border).top.color;
}

double _borderWidth(BoxBorder? border) {
  return (border! as Border).top.width;
}

IconThemeData _iconThemeOf(WidgetTester tester, IconData icon) {
  final Finder themeFinder = find
      .ancestor(of: find.byIcon(icon), matching: find.byType(IconTheme))
      .first;
  return tester.widget<IconTheme>(themeFinder).data;
}

void main() {
  group('SeedReactionButton', () {
    testWidgets('renders source defaults with prefix icon, label, and count',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            prefixIcon: const Icon(Icons.face),
            label: '도움돼요',
            count: '1',
            onPressedChanged: (_) {},
          ),
        ),
      );
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.padding,
          const EdgeInsets.symmetric(horizontal: 14, vertical: 8));
      expect(surface.minHeight, 36);
      expect(surface.borderRadius, BorderRadius.circular(9999));
      expect(surface.isButton, isTrue);
      expect(surface.backgroundColor, SeedColors.light.bgTransparent);
      expect(
        surface.pressedBackgroundColor,
        SeedColors.light.bgTransparentPressed,
      );
      expect(_borderColor(surface.border), SeedColors.light.strokeNeutralWeak);
      expect(_borderWidth(surface.border), 1);
      expect(tester.getSize(find.byType(SeedPressSurface)).height, 36);
      expect(tester.getSize(find.byType(SeedPressSurface)).width,
          greaterThanOrEqualTo(48));

      final Text label = tester.widget<Text>(find.text('도움돼요'));
      expect(label.style?.fontSize, 13);
      expect(label.style?.height, closeTo(18 / 13, 0.000001));
      expect(label.style?.fontWeight, FontWeight.w500);
      expect(label.style?.color, SeedColors.light.fgNeutral);
      expect(label.maxLines, 1);
      expect(label.overflow, TextOverflow.ellipsis);

      final Text count = tester.widget<Text>(find.text('1'));
      expect(count.style?.fontSize, 13);
      expect(count.style?.height, closeTo(18 / 13, 0.000001));
      expect(count.style?.fontWeight, FontWeight.w700);
      expect(count.style?.color, SeedColors.light.fgNeutral);

      expect(tester.getSize(find.byIcon(Icons.face)), const Size(18, 18));
      final IconThemeData iconTheme = _iconThemeOf(tester, Icons.face);
      expect(iconTheme.size, 18);
      expect(iconTheme.color, SeedColors.light.fgNeutral);

      final double iconRight = tester.getTopRight(find.byIcon(Icons.face)).dx;
      final double labelLeft = tester.getTopLeft(find.text('도움돼요')).dx;
      final double labelRight = tester.getTopRight(find.text('도움돼요')).dx;
      final double countLeft = tester.getTopLeft(find.text('1')).dx;
      expect(labelLeft - iconRight, closeTo(4, 0.01));
      expect(countLeft - labelRight, closeTo(4, 0.01));
    });

    testWidgets('renders xsmall and small metrics from source', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            size: SeedReactionButtonSize.xsmall,
            prefixIcon: const Icon(Icons.face),
            label: '도움돼요',
            count: '1',
            onPressedChanged: (_) {},
          ),
        ),
      );
      SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.padding,
          const EdgeInsets.symmetric(horizontal: 12, vertical: 6));
      expect(surface.minHeight, 32);
      expect(tester.getSize(find.byType(SeedPressSurface)).height, 32);
      expect(tester.widget<Text>(find.text('도움돼요')).style?.fontSize, 13);
      expect(tester.widget<Text>(find.text('1')).style?.fontSize, 13);
      expect(tester.getSize(find.byIcon(Icons.face)), const Size(18, 18));

      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            key: const ValueKey<String>('small'),
            size: SeedReactionButtonSize.small,
            prefixIcon: const Icon(Icons.face),
            label: '도움돼요',
            count: '1',
            onPressedChanged: (_) {},
          ),
        ),
      );
      surface = _surfaceOf(tester);
      expect(surface.padding,
          const EdgeInsets.symmetric(horizontal: 14, vertical: 8));
      expect(surface.minHeight, 36);
      expect(tester.getSize(find.byType(SeedPressSurface)).height, 36);
    });

    testWidgets('toggles uncontrolled state and exposes selected colors',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            prefixIcon: const Icon(Icons.face),
            label: '도움돼요',
            count: '1',
            onPressedChanged: changes.add,
            onPressed: () => taps++,
          ),
        ),
      );
      expect(_borderColor(_surfaceOf(tester).border),
          SeedColors.light.strokeNeutralWeak);

      await tester.tap(find.text('도움돼요'));
      await tester.pump();
      expect(changes, <bool>[true]);
      expect(taps, 1);
      SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.backgroundColor, SeedColors.light.bgTransparent);
      expect(_borderColor(surface.border), SeedColors.light.strokeBrandWeak);
      expect(_borderWidth(surface.border), 1);
      expect(tester.widget<Text>(find.text('도움돼요')).style?.color,
          SeedColors.light.fgBrand);
      expect(tester.widget<Text>(find.text('1')).style?.color,
          SeedColors.light.fgBrand);
      expect(_iconThemeOf(tester, Icons.face).color, SeedColors.light.fgBrand);

      await tester.tap(find.text('도움돼요'));
      await tester.pump();
      expect(changes, <bool>[true, false]);
      expect(taps, 2);
      surface = _surfaceOf(tester);
      expect(_borderColor(surface.border), SeedColors.light.strokeNeutralWeak);
      expect(tester.widget<Text>(find.text('도움돼요')).style?.color,
          SeedColors.light.fgNeutral);
    });

    testWidgets('supports controlled pressed state and defaultPressed', (
      WidgetTester tester,
    ) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            label: '도움돼요',
            pressed: true,
            onPressedChanged: changes.add,
          ),
        ),
      );
      expect(_borderColor(_surfaceOf(tester).border),
          SeedColors.light.strokeBrandWeak);
      await tester.tap(find.text('도움돼요'));
      await tester.pump();
      expect(changes, <bool>[false]);
      expect(_borderColor(_surfaceOf(tester).border),
          SeedColors.light.strokeBrandWeak);

      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            key: const ValueKey<String>('controlled-false'),
            label: '도움돼요',
            pressed: false,
            onPressedChanged: changes.add,
          ),
        ),
      );
      expect(_borderColor(_surfaceOf(tester).border),
          SeedColors.light.strokeNeutralWeak);

      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            key: const ValueKey<String>('default-pressed'),
            label: '도움돼요',
            defaultPressed: true,
            onPressedChanged: changes.add,
          ),
        ),
      );
      expect(_borderColor(_surfaceOf(tester).border),
          SeedColors.light.strokeBrandWeak);
    });

    testWidgets('renders disabled colors, cursor, and blocks interaction',
        (WidgetTester tester) async {
      int taps = 0;
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            prefixIcon: const Icon(Icons.face),
            label: '비활성',
            count: '1',
            disabled: true,
            onPressed: () => taps++,
            onPressedChanged: changes.add,
          ),
        ),
      );
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.enabled, isFalse);
      expect(surface.onTap, isNull);
      expect(surface.backgroundColor, SeedColors.light.bgDisabled);
      expect(surface.border, isNull);
      expect(surface.cursor, SystemMouseCursors.forbidden);
      expect(tester.widget<Text>(find.text('비활성')).style?.color,
          SeedColors.light.fgDisabled);
      expect(tester.widget<Text>(find.text('1')).style?.color,
          SeedColors.light.fgDisabled);
      expect(
          _iconThemeOf(tester, Icons.face).color, SeedColors.light.fgDisabled);
      await tester.tap(find.text('비활성'), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
      expect(changes, isEmpty);
    });

    testWidgets(
        'renders loading indicator over hidden content and stays toggleable',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            label: '도움돼요',
            loading: true,
            onPressedChanged: changes.add,
          ),
        ),
      );
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.backgroundColor, SeedColors.light.bgNeutralWeakPressed);
      expect(_borderColor(surface.border), SeedColors.light.strokeNeutralWeak);
      expect(
        tester
            .widget<Opacity>(find.descendant(
              of: find.byType(SeedReactionButton),
              matching: find.byType(Opacity),
            ))
            .opacity,
        0,
      );
      expect(tester.getSize(find.byType(CircularProgressIndicator)),
          const Size(14, 14));
      final CircularProgressIndicator indicator =
          tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(indicator.strokeWidth, 2);
      expect(indicator.backgroundColor, SeedColors.light.palette.gray500);
      expect(indicator.valueColor!.value, SeedColors.light.fgNeutral);
      await tester.tap(find.byType(SeedPressSurface));
      await tester.pump();
      expect(changes, <bool>[true]);

      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            key: const ValueKey<String>('selected-loading'),
            label: '도움돼요',
            pressed: true,
            loading: true,
            onPressedChanged: changes.add,
          ),
        ),
      );
      final SeedPressSurface selectedSurface = _surfaceOf(tester);
      expect(selectedSurface.backgroundColor,
          SeedColors.light.bgTransparentPressed);
      expect(_borderColor(selectedSurface.border),
          SeedColors.light.strokeBrandWeak);
      expect(_borderWidth(selectedSurface.border), 1);
      final CircularProgressIndicator selectedIndicator =
          tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(selectedIndicator.backgroundColor,
          SeedColors.light.palette.carrot200);
      expect(selectedIndicator.valueColor!.value, SeedColors.light.fgBrand);
      expect(tester.widget<Text>(find.text('도움돼요')).style?.color,
          SeedColors.light.fgBrand);
    });

    testWidgets('exposes button toggled and label semantics', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            label: '도움돼요',
            semanticLabel: '도움돼요 반응',
            onPressedChanged: (_) {},
          ),
        ),
      );
      expect(find.bySemanticsLabel('도움돼요 반응'), findsOneWidget);
      dynamic node = tester.getSemantics(find.bySemanticsLabel('도움돼요 반응'));
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.flagsCollection.isEnabled.toBoolOrNull(), isTrue);
      expect(node.flagsCollection.isToggled.toBoolOrNull(), isFalse);
      await tester.tap(find.text('도움돼요'));
      await tester.pump();
      node = tester.getSemantics(find.bySemanticsLabel('도움돼요 반응'));
      expect(node.flagsCollection.isToggled.toBoolOrNull(), isTrue);

      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            key: const ValueKey<String>('default-semantics'),
            label: '도움돼요',
            count: '1',
            onPressedChanged: (_) {},
          ),
        ),
      );
      expect(find.bySemanticsLabel(RegExp('도움돼요')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('supports focus node and focus ring', (
      WidgetTester tester,
    ) async {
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
          SeedReactionButton(
            label: '도움돼요',
            focusNode: focusNode,
            onPressedChanged: (_) {},
          ),
        ),
      );
      expect(_surfaceOf(tester).focusNode, same(focusNode));
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);
      final bool hasFocusRing = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.byType(SeedPressSurface),
              matching: find.byType(CustomPaint),
            ),
          )
          .any((CustomPaint paint) =>
              paint.foregroundPainter != null &&
              paint.foregroundPainter.runtimeType
                  .toString()
                  .contains('SeedFocusRingPainter'));
      expect(hasFocusRing, isTrue);
      focusNode.unfocus();
      await tester.pumpAndSettle();
    });

    testWidgets('clips oversized explicit prefix icons to the source slot', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            prefixIcon: const Icon(Icons.face, size: 32),
            label: 'Icon',
            onPressedChanged: (_) {},
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byIcon(Icons.face)), const Size(18, 18));
      final Finder clip = find
          .ancestor(
            of: find.byIcon(Icons.face),
            matching: find.byType(ClipRect),
          )
          .first;
      expect(tester.getSize(clip), const Size(18, 18));
    });

    testWidgets('uses pressed background on hover for toggled states', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            label: '도움돼요',
            onPressedChanged: (_) {},
          ),
        ),
      );
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(SeedPressSurface)));
      await tester.pump();
      expect(_targetColor(tester), SeedColors.light.bgTransparentPressed);
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(_targetColor(tester), SeedColors.light.bgTransparent);

      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            key: const ValueKey<String>('selected-hover'),
            label: '도움돼요',
            pressed: true,
            onPressedChanged: (_) {},
          ),
        ),
      );
      await mouse.moveTo(tester.getCenter(find.byType(SeedPressSurface)));
      await tester.pump();
      expect(_targetColor(tester), SeedColors.light.bgTransparentPressed);
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(_targetColor(tester), SeedColors.light.bgTransparent);
    });

    testWidgets('keeps loading background while pressed', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            label: '도움돼요',
            loading: true,
            onPressedChanged: (_) {},
          ),
        ),
      );
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(SeedPressSurface)),
      );
      await tester.pump();
      expect(_targetColor(tester), SeedColors.light.bgNeutralWeakPressed);
      await gesture.moveTo(const Offset(1, 1));
      await gesture.up();
      await tester.pump();
    });

    testWidgets('uses pressed background while pointer is down', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            label: '도움돼요',
            onPressed: () => taps++,
          ),
        ),
      );
      expect(_targetColor(tester), SeedColors.light.bgTransparent);
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(SeedPressSurface)),
      );
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_targetColor(tester), SeedColors.light.bgTransparentPressed);
      await gesture.up();
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('supports custom child label styling', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            onPressedChanged: (_) {},
            child: const Text('직접 라벨'),
          ),
        ),
      );
      final DefaultTextStyle style = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('직접 라벨'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(style.style.fontSize, 13);
      expect(style.style.fontWeight, FontWeight.w500);
      expect(style.style.color, SeedColors.light.fgNeutral);
    });

    testWidgets('uses dark theme tokens for selected and disabled states', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            label: '도움돼요',
            pressed: true,
            onPressedChanged: (_) {},
          ),
          theme: SeedTheme.dark(),
        ),
      );
      SeedPressSurface surface = _surfaceOf(tester);
      expect(_borderColor(surface.border), SeedColors.dark.strokeBrandWeak);
      expect(tester.widget<Text>(find.text('도움돼요')).style?.color,
          SeedColors.dark.fgBrand);

      await tester.pumpWidget(
        _host(
          SeedReactionButton(
            key: const ValueKey<String>('dark-disabled'),
            label: '도움돼요',
            disabled: true,
            onPressedChanged: (_) {},
          ),
          theme: SeedTheme.dark(),
        ),
      );
      surface = _surfaceOf(tester);
      expect(surface.backgroundColor, SeedColors.dark.bgDisabled);
      expect(tester.widget<Text>(find.text('도움돼요')).style?.color,
          SeedColors.dark.fgDisabled);
    });

    test('rejects label together with child', () {
      expect(
        () => SeedReactionButton(label: 'A', child: const Text('B')),
        throwsAssertionError,
      );
    });
  });
}
