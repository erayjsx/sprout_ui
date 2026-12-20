import 'dart:ui' show PointerDeviceKind, SemanticsValidationResult;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
  double? width,
  double textScale = 1,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        final MediaQueryData media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            disableAnimations: disableAnimations,
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(
            body: Center(
              child:
                  width == null ? child : SizedBox(width: width, child: child),
            ),
          ),
        );
      },
    ),
  );
}

SeedRadiomark _mark(WidgetTester tester, {int index = 0}) {
  return tester
      .widgetList<SeedRadiomark>(find.byType(SeedRadiomark))
      .elementAt(index);
}

AnimatedContainer _markSurface(WidgetTester tester, {int index = 0}) {
  return tester.widget<AnimatedContainer>(
    find
        .descendant(
          of: find.byType(SeedRadiomark).at(index),
          matching: find.byType(AnimatedContainer),
        )
        .first,
  );
}

BoxDecoration _markDecoration(WidgetTester tester, {int index = 0}) {
  return _markSurface(tester, index: index).decoration! as BoxDecoration;
}

Color? _markBackground(WidgetTester tester, {int index = 0}) {
  return _markDecoration(tester, index: index).color;
}

Border? _markBorder(WidgetTester tester, {int index = 0}) {
  return _markDecoration(tester, index: index).border as Border?;
}

double? _markBorderWidth(WidgetTester tester, {int index = 0}) {
  return _markBorder(tester, index: index)?.top.width;
}

Color? _markBorderColor(WidgetTester tester, {int index = 0}) {
  return _markBorder(tester, index: index)?.top.color;
}

Finder _markIconFinder({int index = 0}) {
  return find.descendant(
    of: find.byType(SeedRadiomark).at(index),
    matching: find.byWidgetPredicate((Widget widget) {
      if (widget is! Container) {
        return false;
      }
      final Decoration? decoration = widget.decoration;
      return decoration is BoxDecoration && decoration.shape == BoxShape.circle;
    }),
  );
}

Color? _iconColor(WidgetTester tester, {int index = 0}) {
  final Container icon =
      tester.widget<Container>(_markIconFinder(index: index).first);
  return (icon.decoration! as BoxDecoration).color;
}

Size _iconSize(WidgetTester tester, {int index = 0}) {
  return tester.getSize(_markIconFinder(index: index).first);
}

AnimatedScale _markScale(WidgetTester tester, {int index = 0}) {
  return tester.widget<AnimatedScale>(
    find
        .descendant(
          of: find.byType(SeedRadiomark).at(index),
          matching: find.byType(AnimatedScale),
        )
        .first,
  );
}

double _pressScaleFor(double dimension) {
  return SeedMotion.scaleForSize(Size.square(dimension));
}

CustomPaint? _focusRingPaint(WidgetTester tester, {int index = 0}) {
  final Iterable<CustomPaint> paints = tester.widgetList<CustomPaint>(
    find.descendant(
      of: find.byType(SeedRadiomark).at(index),
      matching: find.byWidgetPredicate(
        (Widget widget) =>
            widget is CustomPaint &&
            widget.foregroundPainter != null &&
            widget.foregroundPainter!.runtimeType
                .toString()
                .contains('RadioFocusRingPainter'),
      ),
    ),
  );
  return paints.isEmpty ? null : paints.first;
}

Semantics _radioSemantics(WidgetTester tester, {int index = 0}) {
  final List<Semantics> items = tester
      .widgetList<Semantics>(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics && widget.properties.checked != null,
        ),
      )
      .toList();
  return items[index];
}

Semantics _groupSemantics(WidgetTester tester, String label) {
  return tester
      .widgetList<Semantics>(find.byType(Semantics))
      .firstWhere((Semantics semantics) => semantics.properties.label == label);
}

void main() {
  group('SeedRadio layout, labels and sizes', () {
    testWidgets('medium defaults use source metrics and tokens',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedRadio(label: 'Apple')));
      final SeedRadiomark mark = _mark(tester);
      expect(mark.checked, isFalse);
      expect(mark.tone, SeedRadioTone.brand);
      expect(mark.size, SeedRadioSize.medium);
      expect(mark.disabled, isFalse);
      expect(tester.getSize(find.byType(SeedRadiomark)), const Size(20, 20));
      final double labelWidth = tester.getSize(find.text('Apple')).width;
      expect(tester.getSize(find.byType(SeedRadio)).width,
          closeTo(20 + 8 + labelWidth, 0.000001));
      expect(tester.getSize(find.byType(SeedRadio)).height, 32);
      final Offset rootTopLeft = tester.getTopLeft(find.byType(SeedRadio));
      final Offset markTopLeft = tester.getTopLeft(find.byType(SeedRadiomark));
      final Offset labelTopLeft = tester.getTopLeft(find.text('Apple'));
      expect(markTopLeft.dy - rootTopLeft.dy, closeTo(6, 0.000001));
      expect(labelTopLeft.dy - rootTopLeft.dy, closeTo(6.5, 0.000001));
      expect(
        labelTopLeft.dx - (markTopLeft.dx + 20),
        closeTo(8, 0.000001),
      );
      final Text label = tester.widget<Text>(find.text('Apple'));
      expect(label.style?.fontSize, 14);
      expect(label.style?.height, closeTo(19 / 14, 0.000001));
      expect(label.style?.fontWeight, FontWeight.w400);
      expect(label.style?.color, SeedColors.light.fgNeutral);
    });

    testWidgets('large size, bold weight and custom child label',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedRadio(
            size: SeedRadioSize.large,
            weight: SeedRadioWeight.bold,
            child: Text('Custom'),
          ),
        ),
      );
      expect(tester.getSize(find.byType(SeedRadiomark)), const Size(24, 24));
      final double labelWidth = tester.getSize(find.text('Custom')).width;
      expect(tester.getSize(find.byType(SeedRadio)).width,
          closeTo(24 + 8 + labelWidth, 0.000001));
      expect(tester.getSize(find.byType(SeedRadio)).height, 36);
      final Offset rootTopLeft = tester.getTopLeft(find.byType(SeedRadio));
      expect(
        tester.getTopLeft(find.byType(SeedRadiomark)).dy - rootTopLeft.dy,
        closeTo(6, 0.000001),
      );
      expect(
        tester.getTopLeft(find.text('Custom')).dy - rootTopLeft.dy,
        closeTo(7, 0.000001),
      );
      final DefaultTextStyle style = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('Custom'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(style.style.fontSize, 16);
      expect(style.style.height, closeTo(22 / 16, 0.000001));
      expect(style.style.fontWeight, FontWeight.w700);
      expect(style.style.color, SeedColors.light.fgNeutral);
    });

    testWidgets('scales label top margin with the ambient text scaler',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedRadio(label: 'Scaled'),
          textScale: 1.5,
        ),
      );
      final Offset rootTopLeft = tester.getTopLeft(find.byType(SeedRadio));
      final Offset labelTopLeft = tester.getTopLeft(find.text('Scaled'));
      final double scaledLineHeight =
          TextScaler.linear(1.5).scale(14) * 19 / 14;
      expect(
        labelTopLeft.dy - rootTopLeft.dy,
        closeTo((32 - scaledLineHeight) / 2, 0.001),
      );
      expect(labelTopLeft.dx - rootTopLeft.dx, closeTo(28, 0.001));
    });

    testWidgets('falls back to defaultChecked when becoming uncontrolled',
        (WidgetTester tester) async {
      const ValueKey<String> radioKey = ValueKey<String>('fallback');
      await tester.pumpWidget(
        _host(
          const SeedRadio(
            key: radioKey,
            label: 'Fallback',
            checked: false,
            defaultChecked: false,
          ),
        ),
      );
      await tester.pumpWidget(
        _host(
          const SeedRadio(
            key: radioKey,
            label: 'Fallback',
            checked: true,
            defaultChecked: false,
          ),
        ),
      );
      await tester.pump();
      expect(_mark(tester).checked, isTrue);
      await tester.pumpWidget(
        _host(
          const SeedRadio(
            key: radioKey,
            label: 'Fallback',
            defaultChecked: false,
          ),
        ),
      );
      await tester.pump();
      expect(_mark(tester).checked, isFalse);
    });

    testWidgets('rejects both label and child', (WidgetTester tester) async {
      expect(
        () => SeedRadio(label: 'A', child: const Text('B')),
        throwsAssertionError,
      );
    });

    testWidgets('wraps long labels while keeping mark aligned',
        (WidgetTester tester) async {
      const String longLabel =
          'Consequat ut veniam aliqua deserunt occaecat enim occaecat veniam et et cillum nulla officia incididunt incididunt. Sint laboris labore occaecat fugiat culpa voluptate ullamco in elit dolore exercitation nulla.';
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 180,
            child: SeedRadio(label: longLabel),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final Offset rootTopLeft = tester.getTopLeft(find.byType(SeedRadio));
      expect(
        tester.getTopLeft(find.byType(SeedRadiomark)).dy - rootTopLeft.dy,
        closeTo(6, 0.000001),
      );
      expect(tester.getSize(find.text(longLabel)).height, greaterThan(19));
      expect(tester.getSize(find.byType(SeedRadio)).height, greaterThan(32));
    });
  });

  group('SeedRadio standalone states', () {
    testWidgets('unselected mark uses transparent fill and weak stroke',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedRadio(label: 'Apple')));
      expect(_markBackground(tester), Colors.transparent);
      expect(_markBorderWidth(tester), 1);
      expect(_markBorderColor(tester), SeedColors.light.strokeNeutralWeak);
      expect(_markIconFinder(), findsNothing);
    });

    testWidgets('selecting checks and stays checked without toggling off',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(SeedRadio(label: 'Apple', onChanged: changes.add)),
      );
      await tester.tap(find.text('Apple'));
      await tester.pumpAndSettle();
      expect(changes, <bool>[true]);
      expect(_mark(tester).checked, isTrue);
      expect(_markBackground(tester), SeedColors.light.bgBrandSolid);
      expect(_markBorder(tester), isNull);
      expect(_iconColor(tester), SeedColors.light.fgOnBrandSolid);
      expect(_iconSize(tester), const Size(8, 8));
      await tester.tap(find.text('Apple'));
      await tester.pumpAndSettle();
      expect(changes, <bool>[true]);
      expect(_mark(tester).checked, isTrue);
    });

    testWidgets('controlled checked follows parent updates',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedRadio(
            label: 'Controlled',
            checked: false,
            onChanged: changes.add,
          ),
        ),
      );
      await tester.tap(find.text('Controlled'));
      await tester.pumpAndSettle();
      expect(changes, <bool>[true]);
      expect(_mark(tester).checked, isFalse);
      expect(_markBackground(tester), Colors.transparent);
      await tester.pumpWidget(
        _host(
          SeedRadio(
            label: 'Controlled',
            checked: true,
            onChanged: changes.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_mark(tester).checked, isTrue);
      expect(_markBackground(tester), SeedColors.light.bgBrandSolid);
    });

    testWidgets('defaultChecked starts selected', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedRadio(label: 'Default', defaultChecked: true)),
      );
      expect(_mark(tester).checked, isTrue);
      expect(_markBackground(tester), SeedColors.light.bgBrandSolid);
    });

    testWidgets('neutral large selected colors and icon size',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedRadio(
            label: 'Neutral',
            tone: SeedRadioTone.neutral,
            size: SeedRadioSize.large,
            checked: true,
          ),
        ),
      );
      expect(_markBackground(tester), SeedColors.light.bgNeutralSolid);
      expect(_iconColor(tester), SeedColors.light.fgOnNeutralSolid);
      expect(_iconSize(tester), const Size(10, 10));
      expect(_markBorder(tester), isNull);
    });

    testWidgets('brand large selected icon size', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedRadio(
            label: 'Brand',
            size: SeedRadioSize.large,
            checked: true,
          ),
        ),
      );
      expect(_markBackground(tester), SeedColors.light.bgBrandSolid);
      expect(_iconColor(tester), SeedColors.light.fgOnBrandSolid);
      expect(_iconSize(tester), const Size(10, 10));
    });

    testWidgets('dark theme uses dark semantic tokens',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedRadio(label: 'Dark', checked: true),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedColors dark = SeedColors.dark;
      expect(_markBackground(tester), dark.bgBrandSolid);
      expect(_iconColor(tester), dark.fgOnBrandSolid);
      expect(
        tester.widget<Text>(find.text('Dark')).style?.color,
        dark.fgNeutral,
      );
      await tester.pumpWidget(
        _host(
          const SeedRadio(label: 'Dark', checked: false),
          theme: SeedTheme.dark(),
        ),
      );
      await tester.pumpAndSettle();
      expect(_markBackground(tester), Colors.transparent);
      expect(_markBorderColor(tester), dark.strokeNeutralWeak);
    });
  });

  group('SeedRadio hover, press and motion', () {
    testWidgets('hover uses pressed background without scaling',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedRadio(label: 'Hover')));
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('Hover')));
      await tester.pumpAndSettle();
      expect(_markBackground(tester), SeedColors.light.bgTransparentPressed);
      expect(_markScale(tester).scale, 1);
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_markBackground(tester), Colors.transparent);
    });

    testWidgets('hover on selected brand and neutral uses pressed colors',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SeedRadio(label: 'Brand', checked: true),
              SeedRadio(
                label: 'Neutral',
                checked: true,
                tone: SeedRadioTone.neutral,
              ),
            ],
          ),
        ),
      );
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('Brand')));
      await tester.pumpAndSettle();
      expect(_markBackground(tester, index: 0),
          SeedColors.light.bgBrandSolidPressed);
      expect(_markScale(tester, index: 0).scale, 1);
      await mouse.moveTo(tester.getCenter(find.text('Neutral')));
      await tester.pumpAndSettle();
      expect(_markBackground(tester, index: 1),
          SeedColors.light.bgNeutralSolidPressed);
      expect(_markBackground(tester, index: 0), SeedColors.light.bgBrandSolid);
    });

    testWidgets('pressing whole root shrinks radiomark with source motion',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(SeedRadio(label: 'Press', onChanged: (bool value) {})),
      );
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('Press')),
      );
      await tester.pump();
      await tester.pumpAndSettle();
      expect(_markScale(tester).scale, closeTo(_pressScaleFor(20), 0.000001));
      expect(_markScale(tester).scale, closeTo(22 / 24, 0.000001));
      expect(_markScale(tester).duration, SeedMotion.pressDown);
      expect(_markScale(tester).curve, SeedMotion.pressCurve);
      expect(_markBackground(tester), SeedColors.light.bgTransparentPressed);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_markScale(tester).scale, 1);
      expect(_markBackground(tester), SeedColors.light.bgBrandSolid);
    });

    testWidgets('pressed selected brand and neutral colors',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SeedRadio(label: 'Brand', checked: true),
              SeedRadio(
                label: 'Neutral',
                checked: true,
                tone: SeedRadioTone.neutral,
              ),
            ],
          ),
        ),
      );
      TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('Brand')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(_markBackground(tester, index: 0),
          SeedColors.light.bgBrandSolidPressed);
      expect(_markScale(tester, index: 0).scale,
          closeTo(_pressScaleFor(20), 0.000001));
      await gesture.up();
      await tester.pumpAndSettle();
      gesture = await tester.startGesture(
        tester.getCenter(find.text('Neutral')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(_markBackground(tester, index: 1),
          SeedColors.light.bgNeutralSolidPressed);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('large mark uses size-derived press scale',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedRadio(
            label: 'Large',
            size: SeedRadioSize.large,
            onChanged: _noop,
          ),
        ),
      );
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('Large')),
      );
      await tester.pump();
      await tester.pumpAndSettle();
      expect(_markScale(tester).scale, closeTo(_pressScaleFor(24), 0.000001));
      expect(_markScale(tester).scale, closeTo(22 / 24, 0.000001));
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(_markScale(tester).scale, 1);
    });

    testWidgets('reduced motion disables pressed scale',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedRadio(label: 'Reduced', onChanged: _noop),
          disableAnimations: true,
        ),
      );
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('Reduced')),
      );
      await tester.pump();
      await tester.pumpAndSettle();
      expect(_markScale(tester).scale, 1);
      expect(_markBackground(tester), SeedColors.light.bgTransparentPressed);
      await gesture.cancel();
      await tester.pumpAndSettle();
    });

    testWidgets('color transition uses d3 easing', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedRadio(label: 'Animated', checked: true)),
      );
      final AnimatedContainer surface = _markSurface(tester);
      expect(surface.duration, SeedMotion.colorTransition);
      expect(surface.curve, SeedMotion.easing);
      expect(SeedMotion.colorTransition, SeedMotion.d3);
    });
  });

  group('SeedRadio disabled states', () {
    testWidgets('disabled unchecked uses gray300 fill and disabled label',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedRadio(
            label: 'Disabled',
            disabled: true,
            onChanged: changes.add,
          ),
        ),
      );
      expect(_markBackground(tester), SeedColors.light.palette.gray300);
      expect(_markBorderWidth(tester), 1);
      expect(_markBorderColor(tester), SeedColors.light.strokeNeutralWeak);
      expect(_markIconFinder(), findsNothing);
      expect(
        tester.widget<Text>(find.text('Disabled')).style?.color,
        SeedColors.light.fgDisabled,
      );
      await tester.tap(find.text('Disabled'));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      expect(_markBackground(tester), SeedColors.light.palette.gray300);
    });

    testWidgets('disabled checked uses transparent fill, gray border and icon',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedRadio(
            label: 'Disabled checked',
            disabled: true,
            checked: true,
          ),
        ),
      );
      expect(_markBackground(tester), SeedColors.light.bgTransparent);
      expect(_markBorderWidth(tester), 1);
      expect(_markBorderColor(tester), SeedColors.light.palette.gray300);
      expect(_iconColor(tester), SeedColors.light.palette.gray300);
      expect(_iconSize(tester), const Size(10, 10));
      expect(
        tester.widget<Text>(find.text('Disabled checked')).style?.color,
        SeedColors.light.fgDisabled,
      );
    });

    testWidgets('disabled checked large uses expanded icon size',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedRadio(
            label: 'Large disabled',
            size: SeedRadioSize.large,
            disabled: true,
            checked: true,
          ),
        ),
      );
      expect(_iconSize(tester), const Size(12, 12));
      expect(_iconColor(tester), SeedColors.light.palette.gray300);
      expect(tester.getSize(find.byType(SeedRadiomark)), const Size(24, 24));
    });

    testWidgets('disabled dark checked uses dark palette and transparent bg',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedRadio(
            label: 'Dark disabled',
            disabled: true,
            checked: true,
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedColors dark = SeedColors.dark;
      expect(_markBackground(tester), dark.bgTransparent);
      expect(_markBorderColor(tester), dark.palette.gray300);
      expect(_iconColor(tester), dark.palette.gray300);
      expect(
        tester.widget<Text>(find.text('Dark disabled')).style?.color,
        dark.fgDisabled,
      );
    });

    testWidgets('disabled ignores hover and press feedback',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedRadio(
            label: 'Disabled hover',
            disabled: true,
            onChanged: _noop,
          ),
        ),
      );
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('Disabled hover')));
      await tester.pumpAndSettle();
      expect(_markBackground(tester), SeedColors.light.palette.gray300);
      expect(_markScale(tester).scale, 1);
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('Disabled hover')),
      );
      await tester.pump();
      await tester.pumpAndSettle();
      expect(_markScale(tester).scale, 1);
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  group('SeedRadio focus, keyboard and semantics', () {
    testWidgets(
        'shows focus ring with source color and offset on focus-visible',
        (WidgetTester tester) async {
      final FocusHighlightStrategy previous =
          FocusManager.instance.highlightStrategy;
      addTearDown(() {
        FocusManager.instance.highlightStrategy = previous;
      });
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(SeedRadio(label: 'Focus', focusNode: focusNode)),
      );
      await tester.pump();
      expect(_focusRingPaint(tester), isNull);
      focusNode.requestFocus();
      await tester.pump();
      await tester.pump();
      final CustomPaint? ring = _focusRingPaint(tester);
      expect(ring, isNotNull);
      final dynamic painter = ring!.foregroundPainter;
      expect(painter.color, SeedColors.light.strokeFocusRing);
      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(_focusRingPaint(tester), isNull);
    });

    testWidgets('focus ring painter draws offset outline around circle',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedRadiomark(checked: true, focused: true),
        ),
      );
      final CustomPaint paint = _focusRingPaint(tester)!;
      expect(paint.foregroundPainter!.runtimeType.toString(),
          contains('RadioFocusRingPainter'));
      final dynamic painter = paint.foregroundPainter;
      expect(painter.color, SeedColors.light.strokeFocusRing);
    });

    testWidgets('keyboard space and enter select the radio',
        (WidgetTester tester) async {
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedRadio(
            label: 'Keyboard',
            focusNode: focusNode,
            onChanged: changes.add,
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(changes, <bool>[true]);
      expect(_mark(tester).checked, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(changes, <bool>[true]);
    });

    testWidgets('exposes checked, exclusive group, disabled and hint semantics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedRadio(
            label: 'Option',
            checked: true,
            semanticLabel: 'Choose option',
            semanticHint: 'One choice',
          ),
        ),
      );
      Semantics semantics = _radioSemantics(tester);
      expect(semantics.properties.checked, isTrue);
      expect(semantics.properties.inMutuallyExclusiveGroup, isTrue);
      expect(semantics.properties.enabled, isTrue);
      expect(semantics.properties.label, 'Choose option');
      expect(semantics.properties.hint, 'One choice');
      expect(semantics.properties.onTap, isNotNull);
      await tester.pumpWidget(
        _host(
          const SeedRadio(
            label: 'Disabled option',
            disabled: true,
          ),
        ),
      );
      semantics = _radioSemantics(tester);
      expect(semantics.properties.checked, isFalse);
      expect(semantics.properties.inMutuallyExclusiveGroup, isTrue);
      expect(semantics.properties.enabled, isFalse);
      expect(semantics.properties.onTap, isNull);
    });

    testWidgets('semantics onTap selects the radio',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(SeedRadio(label: 'Semantics', onChanged: changes.add)),
      );
      final Semantics semantics = _radioSemantics(tester);
      semantics.properties.onTap!();
      await tester.pumpAndSettle();
      expect(changes, <bool>[true]);
      expect(_mark(tester).checked, isTrue);
    });
  });

  group('SeedRadiomark standalone', () {
    testWidgets('renders medium and large sizes without touch area',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedRadiomark()));
      expect(tester.getSize(find.byType(SeedRadiomark)), const Size(20, 20));
      await tester.pumpWidget(
        _host(const SeedRadiomark(size: SeedRadioSize.large)),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(SeedRadiomark)), const Size(24, 24));
    });

    testWidgets('resolves all enabled states and tones',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedRadiomark(hovered: true, pressed: true)),
      );
      expect(_markBackground(tester), SeedColors.light.bgTransparentPressed);
      expect(_markScale(tester).scale, closeTo(_pressScaleFor(20), 0.000001));
      await tester.pumpWidget(
        _host(
          const SeedRadiomark(
            checked: true,
            pressed: true,
            tone: SeedRadioTone.neutral,
            size: SeedRadioSize.large,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_markBackground(tester), SeedColors.light.bgNeutralSolidPressed);
      expect(_iconColor(tester), SeedColors.light.fgOnNeutralSolid);
      expect(_iconSize(tester), const Size(10, 10));
    });

    testWidgets('disabled states ignore hover and press props',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedRadiomark(disabled: true, hovered: true, pressed: true),
        ),
      );
      expect(_markBackground(tester), SeedColors.light.palette.gray300);
      expect(_markScale(tester).scale, 1);
      await tester.pumpWidget(
        _host(
          const SeedRadiomark(
            disabled: true,
            checked: true,
            pressed: true,
            size: SeedRadioSize.large,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_markBackground(tester), SeedColors.light.bgTransparent);
      expect(_markBorderColor(tester), SeedColors.light.palette.gray300);
      expect(_iconColor(tester), SeedColors.light.palette.gray300);
      expect(_iconSize(tester), const Size(12, 12));
      expect(_markScale(tester).scale, 1);
    });

    testWidgets('reduced motion disables mark scale',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedRadiomark(pressed: true), disableAnimations: true),
      );
      expect(_markScale(tester).scale, 1);
    });
  });

  group('SeedRadioGroup', () {
    testWidgets('stacks children vertically with x1 gap',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedRadioGroup(
            defaultValue: 'apple',
            children: <Widget>[
              SeedRadio(value: 'apple', label: 'Apple'),
              SeedRadio(value: 'banana', label: 'Banana'),
              SeedRadio(value: 'orange', label: 'Orange'),
            ],
          ),
        ),
      );
      final List<Offset> tops = find
          .byType(SeedRadio)
          .evaluate()
          .map((Element element) =>
              tester.getTopLeft(find.byWidget(element.widget)))
          .toList();
      expect(tops.length, 3);
      expect(tops[1].dy - tops[0].dy, closeTo(36, 0.000001));
      expect(tops[2].dy - tops[1].dy, closeTo(36, 0.000001));
      expect(tops[0].dx, closeTo(tops[1].dx, 0.000001));
    });

    testWidgets('uncontrolled defaultValue selects one item and changes once',
        (WidgetTester tester) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _host(
          SeedRadioGroup(
            defaultValue: 'apple',
            onValueChange: changes.add,
            children: const <Widget>[
              SeedRadio(value: 'apple', label: 'Apple'),
              SeedRadio(value: 'banana', label: 'Banana'),
              SeedRadio(value: 'orange', label: 'Orange'),
            ],
          ),
        ),
      );
      expect(
        tester
            .widgetList<SeedRadiomark>(find.byType(SeedRadiomark))
            .map((SeedRadiomark mark) => mark.checked)
            .toList(),
        <bool>[true, false, false],
      );
      await tester.tap(find.text('Banana'));
      await tester.pumpAndSettle();
      expect(changes, <String>['banana']);
      expect(
        tester
            .widgetList<SeedRadiomark>(find.byType(SeedRadiomark))
            .map((SeedRadiomark mark) => mark.checked)
            .toList(),
        <bool>[false, true, false],
      );
      expect(_markBackground(tester, index: 1), SeedColors.light.bgBrandSolid);
      expect(_markBackground(tester, index: 0), Colors.transparent);
      await tester.tap(find.text('Banana'));
      await tester.pumpAndSettle();
      expect(changes, <String>['banana']);
    });

    testWidgets('controlled group follows value updates',
        (WidgetTester tester) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _host(
          SeedRadioGroup(
            value: 'apple',
            onValueChange: changes.add,
            children: const <Widget>[
              SeedRadio(value: 'apple', label: 'Apple'),
              SeedRadio(value: 'banana', label: 'Banana'),
            ],
          ),
        ),
      );
      expect(_mark(tester, index: 0).checked, isTrue);
      await tester.tap(find.text('Banana'));
      await tester.pumpAndSettle();
      expect(changes, <String>['banana']);
      expect(_mark(tester, index: 0).checked, isTrue);
      expect(_mark(tester, index: 1).checked, isFalse);
      await tester.pumpWidget(
        _host(
          SeedRadioGroup(
            value: 'banana',
            onValueChange: changes.add,
            children: const <Widget>[
              SeedRadio(value: 'apple', label: 'Apple'),
              SeedRadio(value: 'banana', label: 'Banana'),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_mark(tester, index: 0).checked, isFalse);
      expect(_mark(tester, index: 1).checked, isTrue);
    });

    testWidgets('group disabled disables every item',
        (WidgetTester tester) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _host(
          SeedRadioGroup(
            disabled: true,
            defaultValue: 'apple',
            onValueChange: changes.add,
            children: const <Widget>[
              SeedRadio(value: 'apple', label: 'Apple'),
              SeedRadio(value: 'banana', label: 'Banana'),
            ],
          ),
        ),
      );
      expect(_mark(tester, index: 0).disabled, isTrue);
      expect(_mark(tester, index: 1).disabled, isTrue);
      expect(_markBackground(tester, index: 0), SeedColors.light.bgTransparent);
      expect(
          _markBorderColor(tester, index: 0), SeedColors.light.palette.gray300);
      expect(_radioSemantics(tester, index: 0).properties.enabled, isFalse);
      expect(_radioSemantics(tester, index: 1).properties.enabled, isFalse);
      await tester.tap(find.text('Banana'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      expect(_mark(tester, index: 0).checked, isTrue);
      expect(_mark(tester, index: 1).checked, isFalse);
    });

    testWidgets('item disabled blocks only that item',
        (WidgetTester tester) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _host(
          SeedRadioGroup(
            defaultValue: 'apple',
            onValueChange: changes.add,
            children: const <Widget>[
              SeedRadio(value: 'apple', label: 'Apple'),
              SeedRadio(value: 'banana', label: 'Banana', disabled: true),
              SeedRadio(value: 'orange', label: 'Orange'),
            ],
          ),
        ),
      );
      expect(_mark(tester, index: 1).disabled, isTrue);
      expect(_mark(tester, index: 0).disabled, isFalse);
      await tester.tap(find.text('Banana'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      expect(_mark(tester, index: 0).checked, isTrue);
      await tester.tap(find.text('Orange'));
      await tester.pumpAndSettle();
      expect(changes, <String>['orange']);
      expect(_mark(tester, index: 2).checked, isTrue);
    });

    testWidgets('group exposes semantic label, invalid and disabled states',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedRadioGroup(
            semanticLabel: 'Favorite fruit',
            invalid: true,
            children: <Widget>[
              SeedRadio(value: 'apple', label: 'Apple'),
            ],
          ),
        ),
      );
      Semantics semantics = _groupSemantics(tester, 'Favorite fruit');
      expect(semantics.properties.label, 'Favorite fruit');
      expect(semantics.properties.enabled, isTrue);
      expect(
        semantics.properties.validationResult,
        SemanticsValidationResult.invalid,
      );
      await tester.pumpWidget(
        _host(
          const SeedRadioGroup(
            semanticLabel: 'Favorite fruit',
            disabled: true,
            children: <Widget>[
              SeedRadio(value: 'apple', label: 'Apple'),
            ],
          ),
        ),
      );
      semantics = _groupSemantics(tester, 'Favorite fruit');
      expect(semantics.properties.enabled, isFalse);
      expect(
        semantics.properties.validationResult,
        SemanticsValidationResult.none,
      );
    });

    testWidgets('no selection by default and empty group builds safely',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedRadioGroup(children: <Widget>[]),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(SeedRadio), findsNothing);
      await tester.pumpWidget(
        _host(
          const SeedRadioGroup(
            children: <Widget>[
              SeedRadio(value: 'apple', label: 'Apple'),
              SeedRadio(value: 'banana', label: 'Banana'),
            ],
          ),
        ),
      );
      expect(_mark(tester, index: 0).checked, isFalse);
      expect(_mark(tester, index: 1).checked, isFalse);
    });

    testWidgets('toggling group disabled clears pressed feedback',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedRadioGroup(
            onValueChange: (String value) {},
            children: const <Widget>[
              SeedRadio(value: 'apple', label: 'Apple'),
            ],
          ),
        ),
      );
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('Apple')),
      );
      await tester.pump();
      await tester.pumpAndSettle();
      expect(_markScale(tester).scale, closeTo(_pressScaleFor(20), 0.000001));
      await tester.pumpWidget(
        _host(
          SeedRadioGroup(
            disabled: true,
            onValueChange: (String value) {},
            children: const <Widget>[
              SeedRadio(value: 'apple', label: 'Apple'),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_markScale(tester).scale, 1);
      expect(_mark(tester).disabled, isTrue);
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });
}

void _noop(bool value) {}
