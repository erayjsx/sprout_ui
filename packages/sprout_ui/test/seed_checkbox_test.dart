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

SeedCheckmark _checkmark(WidgetTester tester) {
  return tester.widget<SeedCheckmark>(find.byType(SeedCheckmark));
}

AnimatedContainer _surface(WidgetTester tester) {
  return tester.widget<AnimatedContainer>(
    find
        .descendant(
          of: find.byType(SeedCheckmark),
          matching: find.byType(AnimatedContainer),
        )
        .first,
  );
}

BoxDecoration _decoration(WidgetTester tester) {
  return _surface(tester).decoration! as BoxDecoration;
}

Color? _background(WidgetTester tester) {
  return _decoration(tester).color;
}

Border? _border(WidgetTester tester) {
  return _decoration(tester).border as Border?;
}

double? _borderWidth(WidgetTester tester) {
  return _border(tester)?.top.width;
}

Color? _borderColor(WidgetTester tester) {
  return _border(tester)?.top.color;
}

Finder _iconPaintFinder() {
  return find.descendant(
    of: find.byType(SeedCheckmark),
    matching: find.byWidgetPredicate(
      (Widget widget) =>
          widget is CustomPaint &&
          widget.painter != null &&
          widget.painter.runtimeType
              .toString()
              .contains('CheckmarkIconPainter'),
    ),
  );
}

CustomPaint _iconPaint(WidgetTester tester) {
  return tester.widget<CustomPaint>(_iconPaintFinder());
}

Color _iconColor(WidgetTester tester) {
  final dynamic painter = _iconPaint(tester).painter;
  return painter.color as Color;
}

bool _iconIndeterminate(WidgetTester tester) {
  final dynamic painter = _iconPaint(tester).painter;
  return painter.indeterminate as bool;
}

double _iconOpacity(WidgetTester tester) {
  final Opacity opacity = tester.widget<Opacity>(
    find
        .ancestor(
          of: _iconPaintFinder(),
          matching: find.byType(Opacity),
        )
        .first,
  );
  return opacity.opacity;
}

double _iconScale(WidgetTester tester) {
  final Transform transform = tester.widget<Transform>(
    find
        .ancestor(
          of: _iconPaintFinder(),
          matching: find.byType(Transform),
        )
        .first,
  );
  return transform.transform.storage[0];
}

AnimatedScale _scaleWidget(WidgetTester tester) {
  return tester.widget<AnimatedScale>(
    find.descendant(
      of: find.byType(SeedCheckmark),
      matching: find.byType(AnimatedScale),
    ),
  );
}

double _pressScaleFor(double dimension) {
  return SeedMotion.scaleForSize(Size.square(dimension));
}

CustomPaint? _focusRingPaint(WidgetTester tester) {
  final Iterable<CustomPaint> paints = tester.widgetList<CustomPaint>(
    find.descendant(
      of: find.byType(SeedCheckmark),
      matching: find.byWidgetPredicate(
        (Widget widget) =>
            widget is CustomPaint &&
            widget.foregroundPainter != null &&
            widget.foregroundPainter!.runtimeType
                .toString()
                .contains('CheckmarkFocusRingPainter'),
      ),
    ),
  );
  return paints.isEmpty ? null : paints.first;
}

Semantics _semantics(WidgetTester tester) {
  return tester.widget<Semantics>(
    find
        .descendant(
          of: find.byType(SeedCheckbox),
          matching: find.byType(Semantics),
        )
        .first,
  );
}

void main() {
  group('SeedCheckbox layout and typography', () {
    testWidgets('renders source defaults for medium regular square brand',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedCheckbox(label: 'Label')),
      );
      final SeedColors colors = SeedColors.light;
      expect(find.text('Label'), findsOneWidget);
      final Text label = tester.widget<Text>(find.text('Label'));
      expect(label.style?.fontSize, 14);
      expect(label.style?.height, closeTo(19 / 14, 0.000001));
      expect(label.style?.fontWeight, FontWeight.w400);
      expect(label.style?.color, colors.fgNeutral);

      final SeedCheckmark checkmark = _checkmark(tester);
      expect(checkmark.variant, SeedCheckboxVariant.square);
      expect(checkmark.tone, SeedCheckboxTone.brand);
      expect(checkmark.size, SeedCheckboxSize.medium);
      expect(checkmark.checked, isFalse);
      expect(checkmark.indeterminate, isFalse);
      expect(checkmark.enabled, isTrue);
      expect(checkmark.pressed, isFalse);
      expect(checkmark.hovered, isFalse);
      expect(checkmark.focused, isFalse);

      expect(tester.getSize(find.byType(SeedCheckmark)), const Size(20, 20));
      expect(tester.getSize(find.byType(SeedCheckbox)).height, 32);
      expect(_background(tester), Colors.transparent);
      expect(_borderWidth(tester), 1);
      expect(_borderColor(tester), colors.strokeNeutralWeak);
      expect(_decoration(tester).borderRadius, BorderRadius.circular(4));
      expect(_iconPaintFinder(), findsOneWidget);
      expect(_iconOpacity(tester), 0);
      expect(_iconScale(tester), closeTo(0.6, 0.000001));
    });

    testWidgets('positions checkmark and label with source margins and gap',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedCheckbox(label: 'Label')),
      );
      final Offset rootTopLeft = tester.getTopLeft(find.byType(SeedCheckbox));
      final Offset checkmarkTopLeft =
          tester.getTopLeft(find.byType(SeedCheckmark));
      final Offset labelTopLeft = tester.getTopLeft(find.text('Label'));
      expect(checkmarkTopLeft - rootTopLeft, const Offset(0, 6));
      expect(labelTopLeft - rootTopLeft, const Offset(28, 6.5));

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('large'),
            label: 'Label',
            size: SeedCheckboxSize.large,
          ),
        ),
      );
      final Offset largeRootTopLeft =
          tester.getTopLeft(find.byType(SeedCheckbox));
      final Offset largeCheckmarkTopLeft =
          tester.getTopLeft(find.byType(SeedCheckmark));
      final Offset largeLabelTopLeft = tester.getTopLeft(find.text('Label'));
      expect(largeCheckmarkTopLeft - largeRootTopLeft, const Offset(0, 6));
      expect(largeLabelTopLeft - largeRootTopLeft, const Offset(32, 7));
      expect(tester.getSize(find.byType(SeedCheckmark)), const Size(24, 24));
      expect(tester.getSize(find.byType(SeedCheckbox)).height, 36);
    });

    testWidgets('scales label top margin with the ambient text scaler',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(label: 'Scaled'),
          textScale: 1.5,
        ),
      );
      final Offset rootTopLeft = tester.getTopLeft(find.byType(SeedCheckbox));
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
      const ValueKey<String> checkboxKey = ValueKey<String>('fallback');
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: checkboxKey,
            label: 'Fallback',
            checked: false,
            defaultChecked: false,
          ),
        ),
      );
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: checkboxKey,
            label: 'Fallback',
            checked: true,
            defaultChecked: false,
          ),
        ),
      );
      await tester.pump();
      expect(_checkmark(tester).checked, isTrue);
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: checkboxKey,
            label: 'Fallback',
            defaultChecked: false,
          ),
        ),
      );
      await tester.pump();
      expect(_checkmark(tester).checked, isFalse);
    });

    testWidgets('renders large and bold typography variants',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Large bold',
            size: SeedCheckboxSize.large,
            weight: SeedCheckboxWeight.bold,
          ),
        ),
      );
      final Text label = tester.widget<Text>(find.text('Large bold'));
      expect(label.style?.fontSize, 16);
      expect(label.style?.height, closeTo(22 / 16, 0.000001));
      expect(label.style?.fontWeight, FontWeight.w700);
      expect(label.style?.color, SeedColors.light.fgNeutral);
      expect(tester.getSize(find.byType(SeedCheckbox)).height, 36);

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Medium bold',
            weight: SeedCheckboxWeight.bold,
          ),
        ),
      );
      final Text mediumBold = tester.widget<Text>(find.text('Medium bold'));
      expect(mediumBold.style?.fontSize, 14);
      expect(mediumBold.style?.fontWeight, FontWeight.w700);
      expect(tester.getSize(find.byType(SeedCheckbox)).height, 32);
    });

    testWidgets('supports custom child slot with label style',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            child: Text('Custom child'),
            weight: SeedCheckboxWeight.bold,
          ),
        ),
      );
      expect(find.text('Custom child'), findsOneWidget);
      final DefaultTextStyle style = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('Custom child'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(style.style.fontSize, 14);
      expect(style.style.fontWeight, FontWeight.w700);
      expect(style.style.color, SeedColors.light.fgNeutral);
    });

    testWidgets('asserts label and child are mutually exclusive',
        (WidgetTester tester) async {
      expect(
        () => SeedCheckbox(label: 'A', child: const Text('B')),
        throwsAssertionError,
      );
    });

    testWidgets('wraps long labels within bounded width',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label:
                'Consequat ut veniam aliqua deserunt occaecat enim occaecat veniam et et cillum nulla officia incididunt incididunt.',
          ),
          width: 160,
        ),
      );
      expect(tester.getSize(find.byType(SeedCheckbox)).width, 160);
      expect(
        tester.getSize(find.byType(SeedCheckbox)).height,
        greaterThan(32),
      );
    });

    testWidgets('uses custom radii token for the checkmark corner',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Rounded',
            checked: true,
          ),
          theme: SeedTheme.light(radii: const SeedRadii(r1: 10)),
        ),
      );
      expect(
        _decoration(tester).borderRadius,
        BorderRadius.circular(10),
      );
    });
  });

  group('SeedCheckbox square checkmark states', () {
    testWidgets('renders enabled checked brand and neutral colors',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Brand',
            checked: true,
            tone: SeedCheckboxTone.brand,
          ),
        ),
      );
      expect(_background(tester), colors.bgBrandSolid);
      expect(_border(tester), isNull);
      expect(_iconColor(tester), colors.fgOnBrandSolid);
      expect(_iconIndeterminate(tester), isFalse);

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('neutral'),
            label: 'Neutral',
            checked: true,
            tone: SeedCheckboxTone.neutral,
          ),
        ),
      );
      expect(_background(tester), colors.bgNeutralSolid);
      expect(_border(tester), isNull);
      expect(_iconColor(tester), colors.fgOnNeutralSolid);
    });

    testWidgets('renders indeterminate with minus and selected styling',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Parent',
            indeterminate: true,
          ),
        ),
      );
      expect(_background(tester), colors.bgBrandSolid);
      expect(_border(tester), isNull);
      expect(_iconColor(tester), colors.fgOnBrandSolid);
      expect(_iconIndeterminate(tester), isTrue);
      expect(tester.getSize(_iconPaintFinder()), const Size(12, 12));

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('neutral-indeterminate'),
            label: 'Parent',
            indeterminate: true,
            tone: SeedCheckboxTone.neutral,
          ),
        ),
      );
      expect(_background(tester), colors.bgNeutralSolid);
      expect(_iconColor(tester), colors.fgOnNeutralSolid);
      expect(_iconIndeterminate(tester), isTrue);
    });

    testWidgets('renders disabled square states with disabled tokens',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Disabled unchecked',
            enabled: false,
          ),
        ),
      );
      expect(_background(tester), colors.bgDisabled);
      expect(_borderWidth(tester), 1);
      expect(_borderColor(tester), colors.strokeNeutralWeak);
      expect(
        tester.widget<Text>(find.text('Disabled unchecked')).style?.color,
        colors.fgDisabled,
      );
      expect(_iconPaintFinder(), findsOneWidget);
      expect(_iconOpacity(tester), 0);
      expect(_iconScale(tester), closeTo(0.6, 0.000001));

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('disabled-checked'),
            label: 'Disabled checked',
            checked: true,
            enabled: false,
          ),
        ),
      );
      expect(_background(tester), colors.bgDisabled);
      expect(_border(tester), isNull);
      expect(_iconColor(tester), colors.fgDisabled);
      expect(_iconIndeterminate(tester), isFalse);

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('disabled-indeterminate'),
            label: 'Disabled indeterminate',
            indeterminate: true,
            enabled: false,
          ),
        ),
      );
      expect(_background(tester), colors.bgDisabled);
      expect(_border(tester), isNull);
      expect(_iconColor(tester), colors.fgDisabled);
      expect(_iconIndeterminate(tester), isTrue);
    });

    testWidgets('renders square icon sizes per size variant',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Medium',
            checked: true,
            size: SeedCheckboxSize.medium,
          ),
        ),
      );
      expect(tester.getSize(_iconPaintFinder()), const Size(12, 12));
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('large-square'),
            label: 'Large',
            checked: true,
            size: SeedCheckboxSize.large,
          ),
        ),
      );
      expect(tester.getSize(_iconPaintFinder()), const Size(14, 14));
    });
  });

  group('SeedCheckbox ghost checkmark states', () {
    testWidgets('renders enabled unchecked ghost with placeholder checkmark',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Ghost',
            variant: SeedCheckboxVariant.ghost,
          ),
        ),
      );
      expect(_background(tester), Colors.transparent);
      expect(_border(tester), isNull);
      expect(_iconColor(tester), colors.fgPlaceholder);
      expect(_iconIndeterminate(tester), isFalse);
      expect(tester.getSize(_iconPaintFinder()), const Size(14, 14));
    });

    testWidgets('renders ghost checked and indeterminate tone colors',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Ghost brand',
            variant: SeedCheckboxVariant.ghost,
            tone: SeedCheckboxTone.brand,
            checked: true,
          ),
        ),
      );
      expect(_background(tester), Colors.transparent);
      expect(_iconColor(tester), colors.fgBrand);

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('ghost-neutral'),
            label: 'Ghost neutral',
            variant: SeedCheckboxVariant.ghost,
            tone: SeedCheckboxTone.neutral,
            checked: true,
          ),
        ),
      );
      expect(_iconColor(tester), colors.fgNeutral);

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('ghost-indeterminate'),
            label: 'Ghost indeterminate',
            variant: SeedCheckboxVariant.ghost,
            indeterminate: true,
          ),
        ),
      );
      expect(_iconColor(tester), colors.fgBrand);
      expect(_iconIndeterminate(tester), isTrue);

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('ghost-large'),
            label: 'Ghost large',
            variant: SeedCheckboxVariant.ghost,
            size: SeedCheckboxSize.large,
            checked: true,
          ),
        ),
      );
      expect(tester.getSize(_iconPaintFinder()), const Size(18, 18));
    });

    testWidgets('renders disabled ghost states with disabled icon color',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Disabled ghost',
            variant: SeedCheckboxVariant.ghost,
            enabled: false,
          ),
        ),
      );
      expect(_background(tester), Colors.transparent);
      expect(_border(tester), isNull);
      expect(_iconColor(tester), colors.fgDisabled);

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('disabled-ghost-checked'),
            label: 'Disabled ghost checked',
            variant: SeedCheckboxVariant.ghost,
            enabled: false,
            checked: true,
            tone: SeedCheckboxTone.brand,
          ),
        ),
      );
      expect(_background(tester), Colors.transparent);
      expect(_iconColor(tester), colors.fgDisabled);
      expect(
        tester.widget<Text>(find.text('Disabled ghost checked')).style?.color,
        colors.fgDisabled,
      );
    });

    testWidgets('renders ghost medium and large icon sizes',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Ghost medium',
            variant: SeedCheckboxVariant.ghost,
          ),
        ),
      );
      expect(tester.getSize(_iconPaintFinder()), const Size(14, 14));
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('ghost-large-icon'),
            label: 'Ghost large',
            variant: SeedCheckboxVariant.ghost,
            size: SeedCheckboxSize.large,
          ),
        ),
      );
      expect(tester.getSize(_iconPaintFinder()), const Size(18, 18));
    });
  });

  group('SeedCheckbox interaction', () {
    testWidgets('toggles uncontrolled value and calls onChanged',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedCheckbox(
            label: 'Toggle',
            onChanged: changes.add,
          ),
        ),
      );
      expect(_checkmark(tester).checked, isFalse);
      await tester.tap(find.text('Toggle'));
      await tester.pump();
      expect(changes, <bool>[true]);
      expect(_checkmark(tester).checked, isTrue);
      expect(_background(tester), SeedColors.light.bgBrandSolid);

      await tester.tap(find.byType(SeedCheckmark));
      await tester.pump();
      expect(changes, <bool>[true, false]);
      expect(_checkmark(tester).checked, isFalse);
      expect(_background(tester), Colors.transparent);
    });

    testWidgets('respects defaultChecked and controlled checked',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedCheckbox(
            label: 'Default',
            defaultChecked: true,
            onChanged: changes.add,
          ),
        ),
      );
      expect(_checkmark(tester).checked, isTrue);
      await tester.tap(find.text('Default'));
      await tester.pump();
      expect(changes, <bool>[false]);
      expect(_checkmark(tester).checked, isFalse);

      await tester.pumpWidget(
        _host(
          SeedCheckbox(
            key: const ValueKey<String>('controlled'),
            label: 'Controlled',
            checked: false,
            onChanged: changes.add,
          ),
        ),
      );
      expect(_checkmark(tester).checked, isFalse);
      await tester.tap(find.text('Controlled'));
      await tester.pump();
      expect(changes, <bool>[false, true]);
      expect(_checkmark(tester).checked, isFalse);

      await tester.pumpWidget(
        _host(
          SeedCheckbox(
            key: const ValueKey<String>('controlled'),
            label: 'Controlled',
            checked: true,
            onChanged: changes.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_checkmark(tester).checked, isTrue);
      expect(_background(tester), SeedColors.light.bgBrandSolid);
    });

    testWidgets('toggles enabled checkbox even when onChanged is null',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedCheckbox(label: 'No callback')),
      );
      expect(_checkmark(tester).checked, isFalse);
      await tester.tap(find.text('No callback'));
      await tester.pump();
      expect(_checkmark(tester).checked, isTrue);
      expect(_background(tester), SeedColors.light.bgBrandSolid);
    });

    testWidgets('indeterminate click toggles from resolved checked value',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedCheckbox(
            label: 'Parent',
            indeterminate: true,
            onChanged: changes.add,
          ),
        ),
      );
      await tester.tap(find.text('Parent'));
      await tester.pump();
      expect(changes, <bool>[true]);
      expect(_checkmark(tester).checked, isTrue);
      expect(_checkmark(tester).indeterminate, isTrue);
      expect(_iconIndeterminate(tester), isTrue);

      changes.clear();
      await tester.pumpWidget(
        _host(
          SeedCheckbox(
            key: const ValueKey<String>('checked-indeterminate'),
            label: 'Parent',
            checked: true,
            indeterminate: true,
            onChanged: changes.add,
          ),
        ),
      );
      await tester.tap(find.text('Parent'));
      await tester.pump();
      expect(changes, <bool>[false]);
    });

    testWidgets('disabled blocks taps and callbacks',
        (WidgetTester tester) async {
      int calls = 0;
      await tester.pumpWidget(
        _host(
          SeedCheckbox(
            label: 'Disabled',
            enabled: false,
            onChanged: (_) => calls++,
          ),
        ),
      );
      await tester.tap(find.text('Disabled'), warnIfMissed: false);
      await tester.pump();
      expect(calls, 0);
      expect(_checkmark(tester).checked, isFalse);
    });

    testWidgets('press scales checkmark and uses source pressed colors',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Press',
            checked: true,
            tone: SeedCheckboxTone.brand,
          ),
        ),
      );
      expect(_scaleWidget(tester).duration, SeedMotion.pressDown);
      expect(_scaleWidget(tester).curve, SeedMotion.pressCurve);
      expect(_scaleWidget(tester).scale, 1);
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('Press')),
      );
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_checkmark(tester).pressed, isTrue);
      expect(_scaleWidget(tester).scale, _pressScaleFor(20));
      expect(_background(tester), colors.bgBrandSolidPressed);
      await gesture.up();
      await tester.pump();
      expect(_checkmark(tester).pressed, isFalse);
      expect(_scaleWidget(tester).scale, 1);
      expect(_background(tester), colors.bgBrandSolid);
    });

    testWidgets('pressed colors for neutral square and ghost tones',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Neutral',
            checked: true,
            tone: SeedCheckboxTone.neutral,
          ),
        ),
      );
      TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('Neutral')),
      );
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_background(tester), colors.bgNeutralSolidPressed);
      await gesture.up();
      await tester.pump();

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('ghost-brand'),
            label: 'Ghost brand',
            checked: true,
            variant: SeedCheckboxVariant.ghost,
            tone: SeedCheckboxTone.brand,
          ),
        ),
      );
      gesture = await tester.startGesture(
        tester.getCenter(find.text('Ghost brand')),
      );
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_background(tester), colors.palette.carrot200);
      expect(_iconColor(tester), colors.fgBrand);
      await gesture.up();
      await tester.pump();
      expect(_background(tester), Colors.transparent);

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('ghost-neutral'),
            label: 'Ghost neutral',
            checked: true,
            variant: SeedCheckboxVariant.ghost,
            tone: SeedCheckboxTone.neutral,
          ),
        ),
      );
      gesture = await tester.startGesture(
        tester.getCenter(find.text('Ghost neutral')),
      );
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_background(tester), colors.palette.gray200);
      expect(_iconColor(tester), colors.fgNeutral);
      await gesture.up();
      await tester.pump();
    });

    testWidgets('unselected square and ghost use transparent pressed color',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(const SeedCheckbox(label: 'Unchecked')),
      );
      TestGesture gesture =
          await tester.startGesture(tester.getCenter(find.text('Unchecked')));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_background(tester), colors.bgTransparentPressed);
      await gesture.up();
      await tester.pump();

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('ghost-unchecked'),
            label: 'Ghost unchecked',
            variant: SeedCheckboxVariant.ghost,
          ),
        ),
      );
      gesture = await tester.startGesture(
        tester.getCenter(find.text('Ghost unchecked')),
      );
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_background(tester), colors.bgTransparentPressed);
      expect(_iconColor(tester), colors.fgPlaceholder);
      await gesture.up();
      await tester.pump();
    });

    testWidgets('large checkmark uses its own computed press scale',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Large',
            size: SeedCheckboxSize.large,
            checked: true,
          ),
        ),
      );
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('Large')),
      );
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_scaleWidget(tester).scale, _pressScaleFor(24));
      await gesture.up();
      await tester.pump();
    });

    testWidgets('disabled does not press or scale',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Disabled',
            enabled: false,
            checked: true,
          ),
        ),
      );
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('Disabled')),
      );
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_checkmark(tester).pressed, isFalse);
      expect(_scaleWidget(tester).scale, 1);
      expect(_background(tester), SeedColors.light.bgDisabled);
      await gesture.up();
      await tester.pump();
    });

    testWidgets('respects reduced motion by disabling scale feedback',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Reduced',
            checked: true,
          ),
          disableAnimations: true,
        ),
      );
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('Reduced')),
      );
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_checkmark(tester).pressed, isTrue);
      expect(_scaleWidget(tester).scale, 1);
      expect(_background(tester), SeedColors.light.bgBrandSolidPressed);
      await gesture.up();
      await tester.pump();
    });

    testWidgets('mouse hover applies source hover color for enabled only',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Hover',
            checked: true,
          ),
        ),
      );
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      final Offset center = tester.getCenter(find.text('Hover'));
      await mouse.moveTo(center);
      await tester.pump();
      expect(_checkmark(tester).hovered, isTrue);
      expect(_background(tester), colors.bgBrandSolidPressed);
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(_checkmark(tester).hovered, isFalse);
      expect(_background(tester), colors.bgBrandSolid);

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('disabled-hover'),
            label: 'Hover disabled',
            checked: true,
            enabled: false,
          ),
        ),
      );
      await mouse.moveTo(tester.getCenter(find.text('Hover disabled')));
      await tester.pump();
      expect(_checkmark(tester).hovered, isFalse);
      expect(_background(tester), colors.bgDisabled);
    });
  });

  group('SeedCheckbox focus, semantics and accessibility', () {
    testWidgets('renders source focus ring only while focused',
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
        _host(
          SeedCheckbox(
            label: 'Focus',
            focusNode: focusNode,
          ),
        ),
      );
      expect(_focusRingPaint(tester), isNull);
      focusNode.requestFocus();
      await tester.pump();
      expect(_checkmark(tester).focused, isTrue);
      final CustomPaint? ring = _focusRingPaint(tester);
      expect(ring, isNotNull);
      final dynamic painter = ring!.foregroundPainter;
      expect(painter.color, SeedColors.light.strokeFocusRing);
      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(_checkmark(tester).focused, isFalse);
      expect(_focusRingPaint(tester), isNull);
    });

    testWidgets('hides source focus ring while highlight mode is touch',
        (WidgetTester tester) async {
      final FocusHighlightStrategy previous =
          FocusManager.instance.highlightStrategy;
      addTearDown(() {
        FocusManager.instance.highlightStrategy = previous;
      });
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          SeedCheckbox(
            label: 'Touch focus',
            focusNode: focusNode,
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      expect(_checkmark(tester).focused, isFalse);
      expect(_focusRingPaint(tester), isNull);
    });

    testWidgets('keyboard space and enter toggle the checkbox',
        (WidgetTester tester) async {
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedCheckbox(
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
      expect(_checkmark(tester).checked, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(changes, <bool>[true, false]);
      expect(_checkmark(tester).checked, isFalse);
    });

    testWidgets(
        'exposes checked, indeterminate, disabled and required semantics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Agree',
            checked: true,
            semanticLabel: 'Agree to terms',
            semanticHint: 'Required',
            required: true,
          ),
        ),
      );
      Semantics semantics = _semantics(tester);
      expect(semantics.properties.checked, isTrue);
      expect(semantics.properties.mixed, isNull);
      expect(semantics.properties.enabled, isTrue);
      expect(semantics.properties.isRequired, isTrue);
      expect(semantics.properties.label, 'Agree to terms');
      expect(semantics.properties.hint, 'Required');
      expect(
        semantics.properties.validationResult,
        SemanticsValidationResult.none,
      );
      expect(semantics.properties.onTap, isNotNull);

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('indeterminate-semantics'),
            label: 'Parent',
            indeterminate: true,
            enabled: false,
          ),
        ),
      );
      semantics = _semantics(tester);
      expect(semantics.properties.checked, isFalse);
      expect(semantics.properties.mixed, isTrue);
      expect(semantics.properties.enabled, isFalse);
      expect(semantics.properties.onTap, isNull);
    });

    testWidgets('invalid maps to semantics validation without visual changes',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Invalid',
            invalid: true,
          ),
        ),
      );
      final Semantics semantics = _semantics(tester);
      expect(
        semantics.properties.validationResult,
        SemanticsValidationResult.invalid,
      );
      expect(_background(tester), Colors.transparent);
      expect(_borderWidth(tester), 1);
      expect(_borderColor(tester), SeedColors.light.strokeNeutralWeak);
      expect(
        tester.widget<Text>(find.text('Invalid')).style?.color,
        SeedColors.light.fgNeutral,
      );
    });

    testWidgets('semantics onTap toggles the value',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedCheckbox(
            label: 'Accessible',
            onChanged: changes.add,
          ),
        ),
      );
      _semantics(tester).properties.onTap!();
      await tester.pump();
      expect(changes, <bool>[true]);
      expect(_checkmark(tester).checked, isTrue);
    });
  });

  group('SeedCheckbox dark theme and standalone checkmark', () {
    testWidgets('uses dark theme tokens for square, ghost and disabled states',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.dark;
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Dark',
            checked: true,
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(_background(tester), colors.bgBrandSolid);
      expect(_iconColor(tester), colors.fgOnBrandSolid);
      expect(
        tester.widget<Text>(find.text('Dark')).style?.color,
        colors.fgNeutral,
      );

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('dark-unchecked'),
            label: 'Dark unchecked',
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(_background(tester), Colors.transparent);
      expect(_borderColor(tester), colors.strokeNeutralWeak);

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('dark-disabled'),
            label: 'Dark disabled',
            checked: true,
            enabled: false,
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(_background(tester), colors.bgDisabled);
      expect(_iconColor(tester), colors.fgDisabled);
      expect(
        tester.widget<Text>(find.text('Dark disabled')).style?.color,
        colors.fgDisabled,
      );

      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            key: ValueKey<String>('dark-ghost'),
            label: 'Dark ghost',
            variant: SeedCheckboxVariant.ghost,
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(_iconColor(tester), colors.fgPlaceholder);
    });

    testWidgets('standalone checkmark supports states and scale feedback',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedCheckmark()),
      );
      expect(tester.getSize(find.byType(SeedCheckmark)), const Size(20, 20));
      expect(_background(tester), Colors.transparent);
      expect(_borderColor(tester), SeedColors.light.strokeNeutralWeak);
      expect(_iconPaintFinder(), findsOneWidget);
      expect(_iconOpacity(tester), 0);
      expect(_iconScale(tester), closeTo(0.6, 0.000001));

      await tester.pumpWidget(
        _host(
          const SeedCheckmark(
            key: ValueKey<String>('standalone-checked'),
            checked: true,
            size: SeedCheckboxSize.large,
            pressed: true,
            focused: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(SeedCheckmark)), const Size(24, 24));
      expect(_background(tester), SeedColors.light.bgBrandSolidPressed);
      expect(_iconColor(tester), SeedColors.light.fgOnBrandSolid);
      expect(tester.getSize(_iconPaintFinder()), const Size(14, 14));
      expect(_iconOpacity(tester), 1);
      expect(_iconScale(tester), closeTo(1, 0.000001));
      expect(_scaleWidget(tester).scale, _pressScaleFor(24));
      expect(_focusRingPaint(tester), isNotNull);
    });

    testWidgets('animates checkmark icon presence and scale on toggle',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedCheckbox(label: 'Animate')));
      expect(_iconOpacity(tester), 0);
      expect(_iconScale(tester), closeTo(0.6, 0.000001));

      await tester.tap(find.text('Animate'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 75));
      final double enteringOpacity = _iconOpacity(tester);
      final double enteringScale = _iconScale(tester);
      expect(enteringOpacity, greaterThan(0));
      expect(enteringOpacity, lessThan(1));
      expect(enteringScale, greaterThan(0.6));
      expect(enteringScale, lessThan(1));

      await tester.pumpAndSettle();
      expect(_iconOpacity(tester), 1);
      expect(_iconScale(tester), closeTo(1, 0.000001));

      await tester.tap(find.text('Animate'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 75));
      final double leavingOpacity = _iconOpacity(tester);
      expect(leavingOpacity, greaterThan(0));
      expect(leavingOpacity, lessThan(1));

      await tester.pumpAndSettle();
      expect(_iconOpacity(tester), 0);
      expect(_iconScale(tester), closeTo(0.6, 0.000001));
    });

    testWidgets('ghost checkmark scales between uncertain and selected',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(
            label: 'Ghost animate',
            variant: SeedCheckboxVariant.ghost,
          ),
        ),
      );
      expect(_iconOpacity(tester), 1);
      expect(_iconScale(tester), closeTo(0.85, 0.000001));

      await tester.tap(find.text('Ghost animate'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 75));
      expect(_iconScale(tester), greaterThan(0.85));
      expect(_iconScale(tester), lessThan(1));

      await tester.pumpAndSettle();
      expect(_iconScale(tester), closeTo(1, 0.000001));
    });

    testWidgets('reduced motion applies icon state without animating',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedCheckbox(label: 'Reduced animate'),
          disableAnimations: true,
        ),
      );
      await tester.tap(find.text('Reduced animate'));
      await tester.pump();
      expect(_iconOpacity(tester), 1);
      expect(_iconScale(tester), closeTo(1, 0.000001));
    });
  });
}
