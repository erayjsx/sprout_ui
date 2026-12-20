import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
  double? width,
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
              child:
                  width == null ? child : SizedBox(width: width, child: child),
            ),
          ),
        );
      },
    ),
  );
}

SeedPressSurface _surfaceOf(WidgetTester tester, {int index = 0}) {
  return tester
      .widgetList<SeedPressSurface>(find.byType(SeedPressSurface))
      .elementAt(index);
}

AnimatedContainer _surfaceContainer(WidgetTester tester, {int index = 0}) {
  return tester.widget<AnimatedContainer>(
    find
        .descendant(
          of: find.byType(SeedPressSurface).at(index),
          matching: find.byType(AnimatedContainer),
        )
        .first,
  );
}

Color? _surfaceColor(WidgetTester tester, {int index = 0}) {
  return (_surfaceContainer(tester, index: index).decoration! as BoxDecoration)
      .color;
}

BoxBorder? _surfaceBorder(WidgetTester tester, {int index = 0}) {
  return _surfaceOf(tester, index: index).border;
}

double _borderWidth(WidgetTester tester, {int index = 0}) {
  return (_surfaceBorder(tester, index: index)! as Border).top.width;
}

Color _borderColor(WidgetTester tester, {int index = 0}) {
  return (_surfaceBorder(tester, index: index)! as Border).top.color;
}

double _surfaceScale(WidgetTester tester, {int index = 0}) {
  final Transform transform = tester.widget<Transform>(
    find
        .descendant(
          of: find.byType(SeedPressSurface).at(index),
          matching: find.byType(Transform),
        )
        .last,
  );
  return transform.transform.storage[0];
}

Finder _checkmarkPaintFinder({int index = 0}) {
  return find.descendant(
    of: find.byType(SeedSelectBoxCheckmark).at(index),
    matching: find.byWidgetPredicate(
      (Widget widget) =>
          widget is CustomPaint &&
          widget.painter != null &&
          widget.painter.runtimeType
              .toString()
              .contains('SelectBoxCheckmarkPainter'),
    ),
  );
}

Color _checkmarkColor(WidgetTester tester, {int index = 0}) {
  final CustomPaint paint = tester.widget<CustomPaint>(
    _checkmarkPaintFinder(index: index),
  );
  final dynamic painter = paint.painter;
  return painter.color as Color;
}

CustomPaint? _focusRingPaint(WidgetTester tester, {int index = 0}) {
  final Iterable<CustomPaint> paints = tester.widgetList<CustomPaint>(
    find.descendant(
      of: find.byType(SeedPressSurface).at(index),
      matching: find.byWidgetPredicate(
        (Widget widget) =>
            widget is CustomPaint &&
            widget.foregroundPainter != null &&
            widget.foregroundPainter!.runtimeType
                .toString()
                .contains('SeedFocusRingPainter'),
      ),
    ),
  );
  return paints.isEmpty ? null : paints.first;
}

Semantics _itemSemantics(WidgetTester tester, {int index = 0}) {
  return tester.widget<Semantics>(
    find
        .descendant(
          of: find.byType(SeedSelectBox).at(index),
          matching: find.byType(Semantics),
        )
        .first,
  );
}

Semantics _groupSemantics(WidgetTester tester) {
  return tester.widget<Semantics>(
    find
        .descendant(
          of: find.byType(SeedSelectBoxGroup),
          matching: find.byType(Semantics),
        )
        .first,
  );
}

AnimatedAlign _footerAlign(WidgetTester tester) {
  return tester.widget<AnimatedAlign>(
    find
        .descendant(
          of: find.byType(SeedSelectBox),
          matching: find.byType(AnimatedAlign),
        )
        .first,
  );
}

AnimatedOpacity _footerOpacity(WidgetTester tester) {
  return tester.widget<AnimatedOpacity>(
    find
        .descendant(
          of: find.byType(SeedSelectBox),
          matching: find.byType(AnimatedOpacity),
        )
        .first,
  );
}

Future<TestGesture> _holdPress(
  WidgetTester tester,
  Finder finder,
) async {
  final TestGesture gesture = await tester.startGesture(
    tester.getCenter(finder),
  );
  await tester.pump(const Duration(milliseconds: 110));
  await tester.pumpAndSettle();
  return gesture;
}

void main() {
  group('SeedSelectBox layout and tokens', () {
    testWidgets('renders horizontal defaults with source metrics and colors',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            title: 'Apple',
            description: 'Fresh fruit',
          ),
          width: 320,
        ),
      );
      final SeedColors colors = SeedColors.light;
      final SeedRadii radii = SeedRadii.standard;
      expect(find.text('Apple'), findsOneWidget);
      expect(find.text('Fresh fruit'), findsOneWidget);
      final Text title = tester.widget<Text>(find.text('Apple'));
      expect(title.style?.fontSize, 16);
      expect(title.style?.height, closeTo(22 / 16, 0.000001));
      expect(title.style?.fontWeight, FontWeight.w500);
      expect(title.style?.color, colors.fgNeutral);
      final Text description = tester.widget<Text>(find.text('Fresh fruit'));
      expect(description.style?.fontSize, 13);
      expect(description.style?.height, closeTo(18 / 13, 0.000001));
      expect(description.style?.fontWeight, FontWeight.w400);
      expect(description.style?.color, colors.fgNeutralMuted);

      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.backgroundColor, colors.bgTransparent);
      expect(surface.pressedBackgroundColor, colors.bgTransparentPressed);
      expect(surface.borderRadius, BorderRadius.circular(radii.r3));
      expect(surface.padding, EdgeInsets.zero);
      expect(_borderWidth(tester), 1);
      expect(_borderColor(tester), colors.strokeNeutralWeak);
      expect(_surfaceColor(tester), colors.bgTransparent);
      expect(find.byType(SeedSelectBoxCheckmark), findsOneWidget);
      expect(tester.getSize(find.byType(SeedSelectBoxCheckmark)),
          const Size(20, 20));
      expect(tester.getSize(_checkmarkPaintFinder()), const Size(15, 15));
      expect(_checkmarkColor(tester), colors.fgPlaceholder);
      expect(tester.getSize(find.byType(SeedSelectBox)), const Size(320, 74));

      final Offset rootTopLeft = tester.getTopLeft(find.byType(SeedSelectBox));
      expect(tester.getTopLeft(find.text('Apple')) - rootTopLeft,
          const Offset(20, 16));
      expect(tester.getTopLeft(find.text('Fresh fruit')) - rootTopLeft,
          const Offset(20, 40));
      expect(
        tester.getTopLeft(find.byType(SeedSelectBoxCheckmark)) - rootTopLeft,
        const Offset(284, 27),
      );
    });

    testWidgets('renders vertical layout with source padding and gaps',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            title: 'Apple',
            description: 'Fresh fruit',
            prefix: Icon(Icons.star),
            layout: SeedSelectBoxLayout.vertical,
          ),
          width: 320,
        ),
      );
      final Offset rootTopLeft = tester.getTopLeft(find.byType(SeedSelectBox));
      expect(tester.getSize(find.byType(SeedSelectBox)), const Size(320, 114));
      expect(tester.getTopLeft(find.text('Apple')) - rootTopLeft,
          const Offset(16, 52));
      expect(tester.getTopLeft(find.text('Fresh fruit')) - rootTopLeft,
          const Offset(16, 76));
      expect(
        tester.getTopLeft(find.byType(SeedSelectBoxCheckmark)) - rootTopLeft,
        const Offset(284, 20),
      );
      final Offset iconTopLeft = tester.getTopLeft(find.byIcon(Icons.star));
      expect(iconTopLeft - rootTopLeft, const Offset(16, 20));
      expect(tester.getSize(find.byIcon(Icons.star)), const Size(22, 22));
    });

    testWidgets('renders title, description, prefix, avatar and badge slots',
        (WidgetTester tester) async {
      const ValueKey<String> avatarKey = ValueKey<String>('avatar-slot');
      const ValueKey<String> badgeKey = ValueKey<String>('badge-slot');
      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            title: 'Apple',
            descriptionChild: Text('Rich description'),
            prefix: Icon(Icons.star),
            avatar: SizedBox(key: avatarKey, width: 32, height: 32),
            badge: SizedBox(key: badgeKey, width: 24, height: 16),
          ),
          width: 360,
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(find.byKey(avatarKey), findsOneWidget);
      expect(find.byKey(badgeKey), findsOneWidget);
      final DefaultTextStyle descriptionStyle = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('Rich description'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(descriptionStyle.style.fontSize, 13);
      expect(descriptionStyle.style.color, colors.fgNeutralMuted);
      final IconTheme iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.star),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(iconTheme.data.size, 22);
      expect(iconTheme.data.color, colors.fgNeutral);
      final Offset rootTopLeft = tester.getTopLeft(find.byType(SeedSelectBox));
      expect(tester.getTopLeft(find.byKey(avatarKey)) - rootTopLeft,
          Offset(20, 16 + (42 - 32) / 2));
      expect(tester.getTopLeft(find.byKey(badgeKey)).dy,
          closeTo(rootTopLeft.dy + 16 + (22 - 16) / 2, 0.000001));
    });

    testWidgets('renders custom titleChild and supports control variants',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            titleChild: Text('Custom title'),
            control: SeedSelectBoxControl.none,
          ),
          width: 300,
        ),
      );
      expect(find.text('Custom title'), findsOneWidget);
      expect(find.byType(SeedSelectBoxCheckmark), findsNothing);
      expect(find.byType(SeedRadiomark), findsNothing);
      final DefaultTextStyle titleStyle = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('Custom title'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(titleStyle.style.fontWeight, FontWeight.w500);
      expect(titleStyle.style.color, SeedColors.light.fgNeutral);

      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            key: ValueKey<String>('radio-control'),
            title: 'Single',
            mode: SeedSelectBoxMode.single,
          ),
          width: 300,
        ),
      );
      expect(find.byType(SeedRadiomark), findsOneWidget);
      expect(find.byType(SeedSelectBoxCheckmark), findsNothing);
      expect(tester.widget<SeedRadiomark>(find.byType(SeedRadiomark)).tone,
          SeedRadioTone.neutral);

      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            key: ValueKey<String>('check-control'),
            title: 'Check',
            mode: SeedSelectBoxMode.multiple,
            control: SeedSelectBoxControl.none,
          ),
          width: 300,
        ),
      );
      expect(find.byType(SeedRadiomark), findsNothing);
      expect(find.byType(SeedSelectBoxCheckmark), findsNothing);

      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            key: ValueKey<String>('custom-suffix'),
            title: 'Suffix',
            suffix: Text('+1,000'),
          ),
          width: 300,
        ),
      );
      expect(find.text('+1,000'), findsOneWidget);
      expect(find.byType(SeedSelectBoxCheckmark), findsNothing);
    });

    testWidgets('asserts mutually exclusive title and description slots',
        (WidgetTester tester) async {
      expect(
        () => SeedSelectBox(
          title: 'A',
          titleChild: const Text('B'),
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedSelectBox(
          description: 'A',
          descriptionChild: const Text('B'),
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedSelectBoxGroup(columns: 4, children: const <Widget>[]),
        throwsAssertionError,
      );
      expect(
        () => SeedSelectBoxGroup(columns: 0, children: const <Widget>[]),
        throwsAssertionError,
      );
    });

    testWidgets('uses custom radii and dark theme tokens',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.dark;
      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            title: 'Dark',
            description: 'Dark description',
            prefix: Icon(Icons.star),
            selected: true,
          ),
          theme: SeedTheme.dark(radii: const SeedRadii(r3: 18)),
          width: 320,
        ),
      );
      expect(_surfaceOf(tester).borderRadius, BorderRadius.circular(18));
      expect(_surfaceColor(tester), colors.bgTransparent);
      expect(_borderWidth(tester), 2);
      expect(_borderColor(tester), colors.strokeNeutralContrast);
      expect(tester.widget<Text>(find.text('Dark')).style?.color,
          colors.fgNeutral);
      expect(
        tester.widget<Text>(find.text('Dark description')).style?.color,
        colors.fgNeutralMuted,
      );
      expect(_checkmarkColor(tester), colors.fgNeutral);
    });
  });

  group('SeedSelectBox states and press feedback', () {
    testWidgets('renders selected enabled, disabled and selected disabled',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            title: 'Selected',
            description: 'Description',
            prefix: Icon(Icons.star),
            selected: true,
          ),
          width: 320,
        ),
      );
      expect(_borderWidth(tester), 2);
      expect(_borderColor(tester), colors.strokeNeutralContrast);
      expect(_checkmarkColor(tester), colors.fgNeutral);
      expect(_surfaceColor(tester), colors.bgTransparent);

      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            key: ValueKey<String>('disabled'),
            title: 'Disabled',
            description: 'Description',
            prefix: Icon(Icons.star),
            disabled: true,
          ),
          width: 320,
        ),
      );
      expect(_borderWidth(tester), 1);
      expect(_borderColor(tester), colors.strokeNeutralWeak);
      expect(tester.widget<Text>(find.text('Disabled')).style?.color,
          colors.fgDisabled);
      expect(
        tester.widget<Text>(find.text('Description')).style?.color,
        colors.fgDisabled,
      );
      final IconTheme iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.star),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(iconTheme.data.color, colors.fgDisabled);
      expect(_checkmarkColor(tester), colors.fgDisabled);

      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            key: ValueKey<String>('disabled-selected'),
            title: 'Disabled selected',
            selected: true,
            enabled: false,
          ),
          width: 320,
        ),
      );
      expect(_borderWidth(tester), 2);
      expect(_borderColor(tester), colors.strokeNeutralWeak);
      expect(_surfaceOf(tester).enabled, isFalse);
      expect(_checkmarkColor(tester), colors.fgDisabled);
    });

    testWidgets('pressed state colors background and scales surface',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const SeedSelectBox(title: 'Press', description: 'Description'),
          width: 320,
        ),
      );
      final Size size = tester.getSize(find.byType(SeedSelectBox));
      expect(_surfaceScale(tester), closeTo(1, 0.0001));
      final TestGesture gesture =
          await _holdPress(tester, find.byType(SeedSelectBox));
      expect(_surfaceColor(tester), colors.bgTransparentPressed);
      expect(
          _surfaceScale(tester), closeTo(SeedMotion.scaleForSize(size), 0.001));
      final Transform outerTransform = tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(SeedPressSurface),
              matching: find.byType(Transform),
            )
            .first,
      );
      expect(outerTransform.transform.storage[0], closeTo(1, 0.0001));
      expect(
        tester
            .widget<SeedSelectBoxCheckmark>(find.byType(SeedSelectBoxCheckmark))
            .pressed,
        isTrue,
      );
      expect(_checkmarkColor(tester), colors.fgNeutralSubtle);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_surfaceColor(tester), colors.bgTransparent);
      expect(_surfaceScale(tester), closeTo(1, 0.0001));
      expect(_borderWidth(tester), 2);
      expect(_checkmarkColor(tester), colors.fgNeutral);
    });

    testWidgets('selected pressed keeps selected checkmark color',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const SeedSelectBox(title: 'Selected press', selected: true),
          width: 320,
        ),
      );
      final TestGesture gesture = await _holdPress(
        tester,
        find.byType(SeedSelectBox),
      );
      expect(_surfaceColor(tester), colors.bgTransparentPressed);
      expect(_checkmarkColor(tester), colors.fgNeutral);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('hover uses transparent pressed color for enabled only',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(
        _host(
          const SeedSelectBox(title: 'Hover'),
          width: 320,
        ),
      );
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(SeedSelectBox)));
      await tester.pumpAndSettle();
      expect(_surfaceColor(tester), colors.bgTransparentPressed);
      expect(_checkmarkColor(tester), colors.fgNeutralSubtle);
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_surfaceColor(tester), colors.bgTransparent);
      expect(_checkmarkColor(tester), colors.fgPlaceholder);

      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            key: ValueKey<String>('disabled-hover'),
            title: 'Hover disabled',
            disabled: true,
          ),
          width: 320,
        ),
      );
      await mouse.moveTo(tester.getCenter(find.byType(SeedSelectBox)));
      await tester.pump();
      expect(_surfaceColor(tester), colors.bgTransparent);
      expect(_checkmarkColor(tester), colors.fgDisabled);
    });

    testWidgets('disabled blocks press scale and taps',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedSelectBox(
            title: 'Disabled',
            disabled: true,
            onChanged: changes.add,
          ),
          width: 320,
        ),
      );
      final TestGesture gesture = await _holdPress(
        tester,
        find.byType(SeedSelectBox),
      );
      expect(_surfaceScale(tester), closeTo(1, 0.0001));
      expect(_surfaceColor(tester), SeedColors.light.bgTransparent);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
    });

    testWidgets('reduced motion keeps color feedback without scaling',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelectBox(title: 'Reduced'),
          width: 320,
          disableAnimations: true,
        ),
      );
      final TestGesture gesture = await _holdPress(
        tester,
        find.byType(SeedSelectBox),
      );
      expect(_surfaceScale(tester), closeTo(1, 0.0001));
      expect(_surfaceColor(tester), SeedColors.light.bgTransparentPressed);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('scaleOnPress false disables scale feedback',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelectBox(title: 'No scale', scaleOnPress: false),
          width: 320,
        ),
      );
      final TestGesture gesture = await _holdPress(
        tester,
        find.byType(SeedSelectBox),
      );
      expect(_surfaceScale(tester), closeTo(1, 0.0001));
      expect(_surfaceColor(tester), SeedColors.light.bgTransparentPressed);
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  group('SeedSelectBox selection behavior', () {
    testWidgets('check mode toggles uncontrolled and controlled selection',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedSelectBox(
            title: 'Check',
            onChanged: changes.add,
          ),
          width: 320,
        ),
      );
      await tester.tap(find.byType(SeedSelectBox));
      await tester.pumpAndSettle();
      expect(changes, <bool>[true]);
      expect(_borderWidth(tester), 2);
      expect(_borderColor(tester), SeedColors.light.strokeNeutralContrast);
      expect(_checkmarkColor(tester), SeedColors.light.fgNeutral);

      await tester.tap(find.byType(SeedSelectBox));
      await tester.pumpAndSettle();
      expect(changes, <bool>[true, false]);
      expect(_borderWidth(tester), 1);

      await tester.pumpWidget(
        _host(
          SeedSelectBox(
            key: const ValueKey<String>('controlled'),
            title: 'Controlled',
            selected: false,
            defaultSelected: true,
            onChanged: changes.add,
          ),
          width: 320,
        ),
      );
      expect(_borderWidth(tester), 1);
      await tester.tap(find.byType(SeedSelectBox));
      await tester.pumpAndSettle();
      expect(changes, <bool>[true, false, true]);
      expect(_borderWidth(tester), 1);

      await tester.pumpWidget(
        _host(
          SeedSelectBox(
            key: const ValueKey<String>('controlled'),
            title: 'Controlled',
            selected: true,
            onChanged: changes.add,
          ),
          width: 320,
        ),
      );
      expect(_borderWidth(tester), 2);
    });

    testWidgets('defaultSelected renders selected initially',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            title: 'Default selected',
            defaultSelected: true,
          ),
          width: 320,
        ),
      );
      expect(_borderWidth(tester), 2);
      expect(_checkmarkColor(tester), SeedColors.light.fgNeutral);
    });

    testWidgets('single group manages uncontrolled value and radio semantics',
        (WidgetTester tester) async {
      final List<String> changes = <String>[];
      final List<bool> itemChanges = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedSelectBoxGroup(
            defaultValue: 'apple',
            onValueChange: changes.add,
            children: <Widget>[
              const SeedSelectBox(value: 'apple', title: 'Apple'),
              SeedSelectBox(
                value: 'banana',
                title: 'Banana',
                onChanged: itemChanges.add,
              ),
              const SeedSelectBox(value: 'orange', title: 'Orange'),
            ],
          ),
          width: 320,
        ),
      );
      expect(find.byType(SeedRadiomark), findsNWidgets(3));
      expect(find.byType(SeedSelectBoxCheckmark), findsNothing);
      expect(
        tester
            .widgetList<SeedRadiomark>(find.byType(SeedRadiomark))
            .map((SeedRadiomark mark) => mark.checked)
            .toList(),
        <bool>[true, false, false],
      );
      expect(_borderWidth(tester, index: 0), 2);
      expect(_borderWidth(tester, index: 1), 1);
      expect(_borderWidth(tester, index: 2), 1);
      expect(
        tester.widgetList<SeedSelectBox>(find.byType(SeedSelectBox)).first.mode,
        isNull,
      );

      await tester.pumpWidget(
        _host(
          SeedSelectBoxGroup(
            defaultValue: 'apple',
            onValueChange: changes.add,
            children: <Widget>[
              const SeedSelectBox(value: 'apple', title: 'Apple'),
              SeedSelectBox(
                value: 'banana',
                title: 'Banana',
                onChanged: itemChanges.add,
              ),
              const SeedSelectBox(value: 'orange', title: 'Orange'),
            ],
          ),
          width: 320,
        ),
      );
      await tester.tap(find.text('Banana'));
      await tester.pumpAndSettle();
      expect(changes, <String>['banana']);
      expect(itemChanges, <bool>[true]);
      expect(_borderWidth(tester, index: 0), 1);
      expect(_borderWidth(tester, index: 1), 2);
      expect(_borderWidth(tester, index: 2), 1);

      await tester.tap(find.text('Banana'));
      await tester.pumpAndSettle();
      expect(changes, <String>['banana']);
    });

    testWidgets('single group uses radiomark when mode is single',
        (WidgetTester tester) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _host(
          SeedSelectBoxGroup(
            mode: SeedSelectBoxMode.single,
            defaultValue: 'apple',
            onValueChange: changes.add,
            children: const <Widget>[
              SeedSelectBox(
                value: 'apple',
                title: 'Apple',
                mode: SeedSelectBoxMode.single,
              ),
              SeedSelectBox(
                value: 'banana',
                title: 'Banana',
                mode: SeedSelectBoxMode.single,
              ),
            ],
          ),
          width: 320,
        ),
      );
      expect(find.byType(SeedRadiomark), findsNWidgets(2));
      expect(find.byType(SeedSelectBoxCheckmark), findsNothing);
      List<SeedRadiomark> marks =
          tester.widgetList<SeedRadiomark>(find.byType(SeedRadiomark)).toList();
      expect(marks[0].checked, isTrue);
      expect(marks[1].checked, isFalse);
      await tester.tap(find.text('Banana'));
      await tester.pumpAndSettle();
      expect(changes, <String>['banana']);
      marks =
          tester.widgetList<SeedRadiomark>(find.byType(SeedRadiomark)).toList();
      expect(marks[0].checked, isFalse);
      expect(marks[1].checked, isTrue);
      final Semantics semantics = _itemSemantics(tester, index: 0);
      expect(semantics.properties.inMutuallyExclusiveGroup, isTrue);
      expect(semantics.properties.checked, isFalse);
    });

    testWidgets('single group controlled value follows parent updates',
        (WidgetTester tester) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _host(
          SeedSelectBoxGroup(
            value: 'apple',
            onValueChange: changes.add,
            children: const <Widget>[
              SeedSelectBox(value: 'apple', title: 'Apple'),
              SeedSelectBox(value: 'banana', title: 'Banana'),
            ],
          ),
          width: 320,
        ),
      );
      expect(_borderWidth(tester, index: 0), 2);
      await tester.tap(find.text('Banana'));
      await tester.pumpAndSettle();
      expect(changes, <String>['banana']);
      expect(_borderWidth(tester, index: 0), 2);
      expect(_borderWidth(tester, index: 1), 1);

      await tester.pumpWidget(
        _host(
          SeedSelectBoxGroup(
            value: 'banana',
            onValueChange: changes.add,
            children: const <Widget>[
              SeedSelectBox(value: 'apple', title: 'Apple'),
              SeedSelectBox(value: 'banana', title: 'Banana'),
            ],
          ),
          width: 320,
        ),
      );
      await tester.pumpAndSettle();
      expect(_borderWidth(tester, index: 0), 1);
      expect(_borderWidth(tester, index: 1), 2);
    });

    testWidgets('multiple group toggles independent values and callback set',
        (WidgetTester tester) async {
      final List<Set<String>> changes = <Set<String>>[];
      await tester.pumpWidget(
        _host(
          SeedSelectBoxGroup(
            mode: SeedSelectBoxMode.multiple,
            defaultValues: const <String>{'apple'},
            onValuesChange: changes.add,
            children: const <Widget>[
              SeedSelectBox(value: 'apple', title: 'Apple'),
              SeedSelectBox(value: 'banana', title: 'Banana'),
              SeedSelectBox(value: 'orange', title: 'Orange'),
            ],
          ),
          width: 320,
        ),
      );
      expect(find.byType(SeedSelectBoxCheckmark), findsNWidgets(3));
      expect(_borderWidth(tester, index: 0), 2);
      expect(_borderWidth(tester, index: 1), 1);
      await tester.tap(find.text('Banana'));
      await tester.pumpAndSettle();
      expect(changes, <Set<String>>[
        <String>{'apple', 'banana'},
      ]);
      expect(_borderWidth(tester, index: 0), 2);
      expect(_borderWidth(tester, index: 1), 2);
      await tester.tap(find.text('Apple'));
      await tester.pumpAndSettle();
      expect(changes.last, <String>{'banana'});
      expect(changes.length, 2);
      expect(_borderWidth(tester, index: 0), 1);
      expect(_borderWidth(tester, index: 1), 2);
    });

    testWidgets('multiple group controlled values follow parent updates',
        (WidgetTester tester) async {
      final List<Set<String>> changes = <Set<String>>[];
      await tester.pumpWidget(
        _host(
          SeedSelectBoxGroup(
            mode: SeedSelectBoxMode.multiple,
            values: const <String>{'apple', 'orange'},
            onValuesChange: changes.add,
            children: const <Widget>[
              SeedSelectBox(value: 'apple', title: 'Apple'),
              SeedSelectBox(value: 'banana', title: 'Banana'),
              SeedSelectBox(value: 'orange', title: 'Orange'),
            ],
          ),
          width: 320,
        ),
      );
      expect(_borderWidth(tester, index: 0), 2);
      expect(_borderWidth(tester, index: 1), 1);
      expect(_borderWidth(tester, index: 2), 2);
      await tester.tap(find.text('Banana'));
      await tester.pumpAndSettle();
      expect(changes, <Set<String>>[
        <String>{'apple', 'orange', 'banana'},
      ]);
      expect(_borderWidth(tester, index: 1), 1);
    });

    testWidgets('check group leaves selection state to each item',
        (WidgetTester tester) async {
      final List<bool> first = <bool>[];
      final List<bool> second = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedSelectBoxGroup(
            mode: SeedSelectBoxMode.check,
            children: <Widget>[
              SeedSelectBox(
                title: 'First',
                defaultSelected: true,
                onChanged: first.add,
              ),
              SeedSelectBox(
                title: 'Second',
                onChanged: second.add,
              ),
            ],
          ),
          width: 320,
        ),
      );
      expect(_borderWidth(tester, index: 0), 2);
      expect(_borderWidth(tester, index: 1), 1);
      await tester.tap(find.text('Second'));
      await tester.pumpAndSettle();
      expect(first, isEmpty);
      expect(second, <bool>[true]);
      expect(_borderWidth(tester, index: 0), 2);
      expect(_borderWidth(tester, index: 1), 2);
    });

    testWidgets('group disabled blocks items and exposes disabled semantics',
        (WidgetTester tester) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _host(
          SeedSelectBoxGroup(
            disabled: true,
            semanticLabel: 'Choose fruit',
            onValueChange: changes.add,
            children: const <Widget>[
              SeedSelectBox(value: 'apple', title: 'Apple'),
              SeedSelectBox(value: 'banana', title: 'Banana'),
            ],
          ),
          width: 320,
        ),
      );
      await tester.tap(find.text('Banana'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      final Semantics groupSemantics = _groupSemantics(tester);
      expect(groupSemantics.properties.label, 'Choose fruit');
      expect(groupSemantics.properties.enabled, isFalse);
      final Semantics itemSemantics = _itemSemantics(tester, index: 0);
      expect(itemSemantics.properties.enabled, isFalse);
      expect(itemSemantics.properties.onTap, isNull);
      expect(
        tester.widget<SeedRadiomark>(find.byType(SeedRadiomark).first).disabled,
        isTrue,
      );
      expect(_borderWidth(tester, index: 0), 1);
    });

    testWidgets('item disabled overrides enabled group',
        (WidgetTester tester) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _host(
          SeedSelectBoxGroup(
            onValueChange: changes.add,
            children: const <Widget>[
              SeedSelectBox(value: 'apple', title: 'Apple', disabled: true),
              SeedSelectBox(value: 'banana', title: 'Banana'),
            ],
          ),
          width: 320,
        ),
      );
      await tester.tap(find.text('Apple'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      await tester.tap(find.text('Banana'));
      await tester.pumpAndSettle();
      expect(changes, <String>['banana']);
    });
  });

  group('SeedSelectBox group grid layout', () {
    testWidgets('stacks single column with x3 vertical gap',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelectBoxGroup(
            children: <Widget>[
              SeedSelectBox(value: 'a', title: 'A'),
              SeedSelectBox(value: 'b', title: 'B', description: 'Description'),
              SeedSelectBox(value: 'c', title: 'C'),
            ],
          ),
          width: 320,
        ),
      );
      final List<Offset> tops = List<Offset>.generate(
        3,
        (int index) => tester.getTopLeft(find.byType(SeedSelectBox).at(index)),
      );
      final List<Size> sizes = List<Size>.generate(
        3,
        (int index) => tester.getSize(find.byType(SeedSelectBox).at(index)),
      );
      expect(sizes[0].height, 54);
      expect(sizes[1].height, 74);
      expect(sizes[2].height, 54);
      expect(tops[1].dy - tops[0].dy, closeTo(54 + 12, 0.000001));
      expect(tops[2].dy - tops[1].dy, closeTo(74 + 12, 0.000001));
      expect(tops[1].dx, closeTo(tops[0].dx, 0.000001));
      expect(tops[2].dx, closeTo(tops[0].dx, 0.000001));
      expect(sizes[0].width, 320);
    });

    testWidgets('builds multi-column rows with equal widths and row heights',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelectBoxGroup(
            columns: 2,
            children: <Widget>[
              SeedSelectBox(value: 'a', title: 'A'),
              SeedSelectBox(value: 'b', title: 'B', description: 'Description'),
              SeedSelectBox(value: 'c', title: 'C'),
            ],
          ),
          width: 360,
        ),
      );
      final Offset first = tester.getTopLeft(find.byType(SeedSelectBox).at(0));
      final Offset second = tester.getTopLeft(find.byType(SeedSelectBox).at(1));
      final Offset third = tester.getTopLeft(find.byType(SeedSelectBox).at(2));
      final Size firstSize = tester.getSize(find.byType(SeedSelectBox).at(0));
      final Size secondSize = tester.getSize(find.byType(SeedSelectBox).at(1));
      final Size thirdSize = tester.getSize(find.byType(SeedSelectBox).at(2));
      expect(firstSize.width, 174);
      expect(secondSize.width, 174);
      expect(thirdSize.width, 174);
      expect(firstSize.height, secondSize.height);
      expect(firstSize.height, 100);
      expect(thirdSize.height, 62);
      expect(second.dx - first.dx, 186);
      expect(third.dy - first.dy, 112);
      expect(third.dx, first.dx);
      final SeedSelectBox secondItem =
          tester.widget<SeedSelectBox>(find.byType(SeedSelectBox).at(1));
      expect(secondItem.layout, isNull);
    });

    testWidgets('three columns and vertical layout default apply',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelectBoxGroup(
            columns: 3,
            children: <Widget>[
              SeedSelectBox(title: 'A'),
              SeedSelectBox(title: 'B'),
              SeedSelectBox(title: 'C'),
            ],
          ),
          width: 360,
        ),
      );
      final List<Size> sizes = List<Size>.generate(
        3,
        (int index) => tester.getSize(find.byType(SeedSelectBox).at(index)),
      );
      expect(sizes[0].width, 112);
      expect(sizes[0].height, 62);
      expect(sizes[1].width, 112);
      expect(sizes[2].width, 112);
      final Offset first = tester.getTopLeft(find.byType(SeedSelectBox).at(0));
      final Offset second = tester.getTopLeft(find.byType(SeedSelectBox).at(1));
      expect(second.dx - first.dx, 124);
      expect(
        tester.getTopLeft(find.text('A')) - first,
        const Offset(16, 20),
      );
    });
  });

  group('SeedSelectBox footer visibility', () {
    testWidgets(
        'whenSelected footer expands and collapses with source durations',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            title: 'Footer',
            footer: Text('Footer content'),
          ),
          width: 320,
        ),
      );
      expect(find.text('Footer content'), findsOneWidget);
      expect(_footerAlign(tester).heightFactor, 0);
      expect(_footerAlign(tester).duration, SeedMotion.d6);
      expect(_footerOpacity(tester).opacity, 0);
      expect(_footerOpacity(tester).duration, _footerCollapseOpacityDuration);
      final IgnorePointer ignorePointer = tester.widget<IgnorePointer>(
        find
            .ancestor(
              of: find.text('Footer content'),
              matching: find.byType(IgnorePointer),
            )
            .first,
      );
      expect(ignorePointer.ignoring, isTrue);

      final double collapsedHeight =
          tester.getSize(find.byType(SeedSelectBox)).height;
      expect(collapsedHeight, 54);
      await tester.tap(find.byType(SeedSelectBox));
      await tester.pump();
      expect(_footerAlign(tester).heightFactor, 1);
      expect(
        _footerAlign(tester).duration,
        const Duration(milliseconds: 400),
      );
      expect(_footerOpacity(tester).opacity, 1);
      expect(_footerOpacity(tester).duration, SeedMotion.d6);
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(SeedSelectBox)).height,
          greaterThan(collapsedHeight));

      await tester.tap(find.byType(SeedSelectBox));
      await tester.pump();
      expect(_footerAlign(tester).heightFactor, 0);
      expect(_footerAlign(tester).duration, SeedMotion.d6);
      expect(_footerOpacity(tester).opacity, 0);
      expect(
        _footerOpacity(tester).duration,
        _footerCollapseOpacityDuration,
      );
      await tester.pumpAndSettle();
      expect(
          tester.getSize(find.byType(SeedSelectBox)).height, collapsedHeight);
    });

    testWidgets('always and whenNotSelected footer modes',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            title: 'Always',
            footerVisibility: SeedSelectBoxFooterVisibility.always,
            footer: Text('Always footer'),
          ),
          width: 320,
        ),
      );
      expect(_footerAlign(tester).heightFactor, 1);
      expect(_footerOpacity(tester).opacity, 1);

      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            key: ValueKey<String>('when-not-selected'),
            title: 'Not selected',
            footerVisibility: SeedSelectBoxFooterVisibility.whenNotSelected,
            footer: Text('Unselected footer'),
          ),
          width: 320,
        ),
      );
      expect(_footerAlign(tester).heightFactor, 1);
      await tester.tap(find.byType(SeedSelectBox));
      await tester.pumpAndSettle();
      expect(_footerAlign(tester).heightFactor, 0);
    });

    testWidgets('reduced motion uses zero footer durations',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            title: 'Reduced',
            footer: Text('Footer'),
          ),
          width: 320,
          disableAnimations: true,
        ),
      );
      expect(_footerAlign(tester).duration, Duration.zero);
      expect(_footerOpacity(tester).duration, Duration.zero);
      await tester.tap(find.byType(SeedSelectBox));
      await tester.pump();
      expect(_footerAlign(tester).duration, Duration.zero);
      expect(_footerOpacity(tester).duration, Duration.zero);
      expect(_footerAlign(tester).heightFactor, 1);
    });
  });

  group('SeedSelectBox focus, keyboard and semantics', () {
    testWidgets('renders focus ring and focused semantics state',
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
          SeedSelectBox(
            title: 'Focus',
            focusNode: focusNode,
          ),
          width: 320,
        ),
      );
      expect(_focusRingPaint(tester), isNull);
      expect(_itemSemantics(tester).properties.focused, isFalse);
      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
      expect(_itemSemantics(tester).properties.focused, isTrue);
      final CustomPaint? ring = _focusRingPaint(tester);
      expect(ring, isNotNull);
      final dynamic painter = ring!.foregroundPainter;
      expect(painter.color, SeedColors.light.strokeFocusRing);
      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(_focusRingPaint(tester), isNull);
      expect(_itemSemantics(tester).properties.focused, isFalse);
    });

    testWidgets('keyboard space and enter toggle selection',
        (WidgetTester tester) async {
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedSelectBox(
            title: 'Keyboard',
            focusNode: focusNode,
            onChanged: changes.add,
          ),
          width: 320,
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(changes, <bool>[true]);
      expect(_borderWidth(tester), 2);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(changes, <bool>[true, false]);
      expect(_borderWidth(tester), 1);
    });

    testWidgets('exposes checked, enabled, label, hint and tap semantics',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedSelectBox(
            title: 'Apple',
            description: 'Fresh fruit',
            selected: true,
            semanticLabel: 'Select apple',
            semanticHint: 'Fruit option',
            onChanged: changes.add,
          ),
          width: 320,
        ),
      );
      Semantics semantics = _itemSemantics(tester);
      expect(semantics.properties.checked, isTrue);
      expect(semantics.properties.enabled, isTrue);
      expect(semantics.properties.label, 'Select apple');
      expect(semantics.properties.hint, 'Fruit option');
      expect(semantics.properties.inMutuallyExclusiveGroup, isNull);
      expect(semantics.properties.onTap, isNotNull);
      semantics.properties.onTap!();
      await tester.pumpAndSettle();
      expect(changes, <bool>[false]);

      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            title: 'Disabled semantics',
            disabled: true,
          ),
          width: 320,
        ),
      );
      semantics = _itemSemantics(tester);
      expect(semantics.properties.checked, isFalse);
      expect(semantics.properties.enabled, isFalse);
      expect(semantics.properties.label, 'Disabled semantics');
      expect(semantics.properties.onTap, isNull);
    });

    testWidgets('uses description as semantic label fallback',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelectBox(description: 'Description only'),
          width: 320,
        ),
      );
      expect(_itemSemantics(tester).properties.label, 'Description only');

      await tester.pumpWidget(
        _host(
          const SeedSelectBox(
            title: 'Apple',
            description: 'Fresh fruit',
          ),
          width: 320,
        ),
      );
      final Semantics semantics = _itemSemantics(tester);
      expect(semantics.properties.label, 'Apple');
      expect(semantics.properties.hint, 'Fresh fruit');
    });
  });

  group('SeedSelectBoxCheckmark standalone', () {
    testWidgets('renders size, default icon size and source colors',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      await tester.pumpWidget(_host(const SeedSelectBoxCheckmark()));
      expect(tester.getSize(find.byType(SeedSelectBoxCheckmark)),
          const Size(20, 20));
      expect(tester.getSize(_checkmarkPaintFinder()), const Size(15, 15));
      expect(_checkmarkColor(tester), colors.fgPlaceholder);

      await tester.pumpWidget(
        _host(
          const SeedSelectBoxCheckmark(
            key: ValueKey<String>('pressed'),
            pressed: true,
          ),
        ),
      );
      expect(_checkmarkColor(tester), colors.fgNeutralSubtle);

      await tester.pumpWidget(
        _host(
          const SeedSelectBoxCheckmark(
            key: ValueKey<String>('hovered'),
            hovered: true,
          ),
        ),
      );
      expect(_checkmarkColor(tester), colors.fgNeutralSubtle);

      await tester.pumpWidget(
        _host(
          const SeedSelectBoxCheckmark(
            key: ValueKey<String>('selected'),
            selected: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_checkmarkColor(tester), colors.fgNeutral);

      await tester.pumpWidget(
        _host(
          const SeedSelectBoxCheckmark(
            key: ValueKey<String>('selected-pressed'),
            selected: true,
            pressed: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_checkmarkColor(tester), colors.fgNeutral);

      await tester.pumpWidget(
        _host(
          const SeedSelectBoxCheckmark(
            key: ValueKey<String>('disabled'),
            disabled: true,
            pressed: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_checkmarkColor(tester), colors.fgDisabled);

      await tester.pumpWidget(
        _host(
          const SeedSelectBoxCheckmark(
            key: ValueKey<String>('disabled-selected'),
            selected: true,
            disabled: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_checkmarkColor(tester), colors.fgDisabled);
    });

    testWidgets('supports custom color and dark theme tokens',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSelectBoxCheckmark(
            selected: true,
            color: Color(0xFF112233),
          ),
        ),
      );
      expect(_checkmarkColor(tester), const Color(0xFF112233));

      await tester.pumpWidget(
        _host(
          const SeedSelectBoxCheckmark(
            key: ValueKey<String>('dark-selected'),
            selected: true,
          ),
          theme: SeedTheme.dark(),
        ),
      );
      await tester.pumpAndSettle();
      expect(_checkmarkColor(tester), SeedColors.dark.fgNeutral);

      await tester.pumpWidget(
        _host(
          const SeedSelectBoxCheckmark(
            key: ValueKey<String>('dark-disabled'),
            disabled: true,
          ),
          theme: SeedTheme.dark(),
        ),
      );
      await tester.pumpAndSettle();
      expect(_checkmarkColor(tester), SeedColors.dark.fgDisabled);
    });
  });
}

const Duration _footerCollapseOpacityDuration = Duration(milliseconds: 400);
