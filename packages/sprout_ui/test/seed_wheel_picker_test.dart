import 'package:flutter/services.dart'
    show LogicalKeyboardKey, MethodCall, SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

const ValueKey<String> _indicatorKey =
    ValueKey<String>('seed_wheel_picker_selection_indicator');
const ValueKey<String> _fogTopKey =
    ValueKey<String>('seed_wheel_picker_scroll_fog_top');
const ValueKey<String> _fogBottomKey =
    ValueKey<String>('seed_wheel_picker_scroll_fog_bottom');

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
              child: SizedBox(width: 358, child: child),
            ),
          ),
        );
      },
    ),
  );
}

List<String?> _recordHaptics() {
  final List<String?> events = <String?>[];
  final TestDefaultBinaryMessenger messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform,
      (MethodCall call) async {
    if (call.method == 'HapticFeedback.vibrate') {
      events.add(call.arguments as String?);
    }
    return null;
  });
  addTearDown(() {
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    SeedHaptics.enabled = true;
  });
  return events;
}

Semantics _columnSemantics(WidgetTester tester, String label) {
  return tester.widgetList<Semantics>(find.byType(Semantics)).firstWhere(
      (Semantics semantics) =>
          semantics.properties.label == label &&
          semantics.properties.value != null);
}

List<Semantics> _rootSemantics(WidgetTester tester, String label) {
  return tester
      .widgetList<Semantics>(find.byType(Semantics))
      .where((Semantics semantics) => semantics.properties.label == label)
      .toList();
}

List<SeedWheelPickerOption> _options(List<String> values) {
  return values
      .map((String value) =>
          SeedWheelPickerOption(value: value.toLowerCase(), label: value))
      .toList();
}

Future<void> _step(WidgetTester tester, String label, int delta) async {
  final Semantics semantics = _columnSemantics(tester, label);
  if (delta > 0) {
    semantics.properties.onIncrease!();
  } else {
    semantics.properties.onDecrease!();
  }
  await tester.pumpAndSettle();
  await tester.pump();
}

void main() {
  group('SeedWheelPicker', () {
    testWidgets('renders source medium metrics, colors and semantics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedWheelPicker(
            options: _options(<String>['A', 'B', 'C']),
            defaultValue: 'b',
            semanticLabel: 'Picker',
            columnSemanticLabel: 'Column',
          ),
        ),
      );
      expect(
          tester.getSize(find.byType(SeedWheelPicker)), const Size(358, 220));
      final ColoredBox background = tester.widget<ColoredBox>(
        find
            .descendant(
              of: find.byType(SeedWheelPicker),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(background.color, SeedColors.light.bgLayerFloating);

      final Finder indicator = find.byKey(_indicatorKey);
      expect(tester.getSize(indicator), const Size(326, 44));
      final DecoratedBox indicatorBox = tester.widget<DecoratedBox>(indicator);
      final BoxDecoration indicatorDecoration =
          indicatorBox.decoration as BoxDecoration;
      expect(indicatorDecoration.color, SeedColors.light.bgNeutralWeak);
      expect(indicatorDecoration.borderRadius, BorderRadius.circular(8));

      expect(tester.getSize(find.byKey(_fogTopKey)).height, 88);
      expect(tester.getSize(find.byKey(_fogBottomKey)).height, 88);

      final Text selected = tester.widget<Text>(find.text('B'));
      expect(selected.style?.fontSize, 26);
      expect(selected.style?.height, closeTo(35 / 26, 0.000001));
      expect(selected.style?.fontWeight, SeedTypography.medium);
      expect(selected.style?.color, SeedColors.light.fgNeutral);
      final Text unselected = tester.widget<Text>(find.text('A'));
      expect(unselected.style?.color, SeedColors.light.fgDisabled);

      expect(_rootSemantics(tester, 'Picker'), isNotEmpty);
      final Semantics semantics = _columnSemantics(tester, 'Column');
      expect(semantics.properties.value, 'B');
      expect(semantics.properties.enabled, isTrue);
      expect(semantics.properties.focused, isFalse);
      expect(semantics.properties.onIncrease, isNotNull);
      expect(semantics.properties.onDecrease, isNotNull);
    });

    testWidgets('renders small size metrics and custom geometry',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedWheelPicker(
            options: _options(<String>['A', 'B', 'C']),
            defaultValue: 'a',
            size: SeedWheelPickerSize.small,
          ),
        ),
      );
      expect(
          tester.getSize(find.byType(SeedWheelPicker)), const Size(358, 180));
      expect(
        tester
            .getSize(
              find.byKey(_indicatorKey),
            )
            .height,
        36,
      );
      expect(tester.getSize(find.byKey(_fogTopKey)).height, 72);
      final Text label = tester.widget<Text>(find.text('A'));
      expect(label.style?.fontSize, 20);
      expect(label.style?.height, closeTo(27 / 20, 0.000001));
      expect(label.style?.fontWeight, SeedTypography.medium);

      await tester.pumpWidget(
        _host(
          SeedWheelPicker(
            options: _options(<String>['A', 'B', 'C']),
            defaultValue: 'a',
            itemHeight: 50,
            visibleItemCount: 7,
          ),
        ),
      );
      expect(
          tester.getSize(find.byType(SeedWheelPicker)), const Size(358, 350));
      expect(tester.getSize(find.byKey(_indicatorKey)).height, 50);
      expect(tester.getSize(find.byKey(_fogTopKey)).height, 140);
      final Text customLabel = tester.widget<Text>(find.text('A'));
      expect(customLabel.style?.fontSize, 26);
    });

    testWidgets('rejects invalid geometry and empty inputs',
        (WidgetTester tester) async {
      expect(
        () => SeedWheelPicker(
          options: _options(<String>['A']),
          visibleItemCount: 4,
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedWheelPicker(
          options: _options(<String>['A']),
          itemHeight: 0,
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedWheelPickerOption(value: 'a'),
        throwsAssertionError,
      );
      expect(
        () => SeedWheelPickerColumn(
          options: <SeedWheelPickerOption>[],
        ),
        isNotNull,
      );
    });

    testWidgets('tapping an item commits value, reports index and haptic',
        (WidgetTester tester) async {
      final List<String?> events = _recordHaptics();
      final List<String> values = <String>[];
      final List<String> indexes = <String>[];
      await tester.pumpWidget(
        _host(
          SeedWheelPicker(
            options: _options(<String>['A', 'B', 'C', 'D', 'E']),
            defaultValue: 'a',
            columnSemanticLabel: 'Column',
            onValueChange: values.add,
            onIndexChange: (int index, String value) {
              indexes.add('$index:$value');
            },
          ),
        ),
      );
      await tester.tap(find.text('C'));
      await tester.pumpAndSettle();
      await tester.pump();
      expect(values, <String>['c']);
      expect(indexes, contains('2:c'));
      expect(events, <String?>['HapticFeedbackType.selectionClick']);
      expect(_columnSemantics(tester, 'Column').properties.value, 'C');
      expect(
        tester.widget<Text>(find.text('C')).style?.color,
        SeedColors.light.fgNeutral,
      );
      expect(
        tester.widget<Text>(find.text('A')).style?.color,
        SeedColors.light.fgDisabled,
      );

      await tester.tap(find.text('C'));
      await tester.pumpAndSettle();
      await tester.pump();
      expect(values, <String>['c']);
      expect(events.length, 1);
    });

    testWidgets('drag snaps to nearest item and commits once',
        (WidgetTester tester) async {
      final List<String?> events = _recordHaptics();
      final List<String> values = <String>[];
      final List<String> indexes = <String>[];
      await tester.pumpWidget(
        _host(
          SeedWheelPicker(
            options: _options(<String>['A', 'B', 'C', 'D', 'E']),
            defaultValue: 'a',
            columnSemanticLabel: 'Column',
            onValueChange: values.add,
            onIndexChange: (int index, String value) {
              indexes.add('$index:$value');
            },
          ),
        ),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -90));
      await tester.pumpAndSettle();
      await tester.pump();
      expect(values, <String>['c']);
      expect(indexes, containsAllInOrder(<String>['1:b', '2:c']));
      expect(events, <String?>['HapticFeedbackType.selectionClick']);
      expect(_columnSemantics(tester, 'Column').properties.value, 'C');

      await tester.drag(find.byType(ListView), const Offset(0, 8));
      await tester.pumpAndSettle();
      expect(values, <String>['c']);
      expect(events.length, 1);
    });

    testWidgets('controlled value emits callback and snaps when parent ignores',
        (WidgetTester tester) async {
      final List<String> values = <String>[];
      await tester.pumpWidget(
        _host(
          SeedWheelPicker(
            options: _options(<String>['A', 'B', 'C', 'D', 'E']),
            value: 'a',
            columnSemanticLabel: 'Column',
            onValueChange: values.add,
          ),
        ),
      );
      await tester.tap(find.text('C'));
      await tester.pumpAndSettle();
      expect(values, <String>['c']);
      expect(_columnSemantics(tester, 'Column').properties.value, 'A');

      await tester.pumpWidget(
        _host(
          SeedWheelPicker(
            options: _options(<String>['A', 'B', 'C', 'D', 'E']),
            value: 'b',
            columnSemanticLabel: 'Column',
            onValueChange: values.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_columnSemantics(tester, 'Column').properties.value, 'B');
      expect(
        tester.widget<Text>(find.text('B')).style?.color,
        SeedColors.light.fgNeutral,
      );

      await tester.pumpWidget(
        _host(
          SeedWheelPicker(
            options: _options(<String>['A', 'B', 'C', 'D', 'E']),
            value: 'd',
            columnSemanticLabel: 'Column',
            valueChangeBehavior: SeedWheelPickerValueChangeBehavior.smooth,
            onValueChange: values.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_columnSemantics(tester, 'Column').properties.value, 'D');
    });

    testWidgets('controller exposes index and value and drives selection',
        (WidgetTester tester) async {
      final List<String?> events = _recordHaptics();
      final List<String> values = <String>[];
      final SeedWheelPickerController controller =
          SeedWheelPickerController(initialIndex: 2);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          SeedWheelPicker(
            options: _options(<String>['A', 'B', 'C', 'D', 'E']),
            controller: controller,
            columnSemanticLabel: 'Column',
            onValueChange: values.add,
          ),
        ),
      );
      expect(controller.selectedIndex, 2);
      expect(controller.selectedValue, 'c');
      expect(_columnSemantics(tester, 'Column').properties.value, 'C');

      await tester.tap(find.text('D'));
      await tester.pumpAndSettle();
      await tester.pump();
      expect(controller.selectedIndex, 3);
      expect(controller.selectedValue, 'd');
      expect(values, <String>['d']);
      expect(events.length, 1);

      controller.jumpToValue('b');
      await tester.pumpAndSettle();
      await tester.pump();
      expect(controller.selectedIndex, 1);
      expect(controller.selectedValue, 'b');
      expect(_columnSemantics(tester, 'Column').properties.value, 'B');
      expect(values, <String>['d', 'b']);
      expect(events.length, 1);

      controller.animateToIndex(4);
      await tester.pumpAndSettle();
      await tester.pump();
      expect(controller.selectedIndex, 4);
      expect(controller.selectedValue, 'e');
      expect(_columnSemantics(tester, 'Column').properties.value, 'E');
      expect(values, <String>['d', 'b', 'e']);
    });

    testWidgets('controller initialValue resolves option by value',
        (WidgetTester tester) async {
      final SeedWheelPickerController controller =
          SeedWheelPickerController(initialValue: 'd');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          SeedWheelPicker(
            options: _options(<String>['A', 'B', 'C', 'D', 'E']),
            controller: controller,
            columnSemanticLabel: 'Column',
          ),
        ),
      );
      expect(controller.selectedIndex, 3);
      expect(_columnSemantics(tester, 'Column').properties.value, 'D');
    });

    testWidgets('loop wraps keyboard and semantics navigation',
        (WidgetTester tester) async {
      final List<String?> events = _recordHaptics();
      final List<String> values = <String>[];
      await tester.pumpWidget(
        _host(
          SeedWheelPicker(
            options: _options(<String>['A', 'B', 'C']),
            defaultValue: 'a',
            loop: true,
            columnSemanticLabel: 'Column',
            onValueChange: values.add,
          ),
        ),
      );
      await _step(tester, 'Column', -1);
      expect(values, <String>['c']);
      expect(_columnSemantics(tester, 'Column').properties.value, 'C');
      await _step(tester, 'Column', -1);
      expect(values, <String>['c', 'b']);
      await _step(tester, 'Column', 1);
      expect(values, <String>['c', 'b', 'c']);
      expect(events.length, 3);
    });

    testWidgets('keyboard arrows, home and end change value',
        (WidgetTester tester) async {
      final List<String?> events = _recordHaptics();
      final List<String> values = <String>[];
      await tester.pumpWidget(
        _host(
          SeedWheelPicker(
            options: _options(<String>['A', 'B', 'C', 'D', 'E']),
            defaultValue: 'a',
            autofocus: true,
            columnSemanticLabel: 'Column',
            onValueChange: values.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pumpAndSettle();
      await tester.pump();
      expect(values, <String>['b', 'a', 'e', 'a']);
      expect(events.length, 4);
    });

    testWidgets('disabled blocks focus, actions and changes',
        (WidgetTester tester) async {
      final List<String?> events = _recordHaptics();
      final List<String> values = <String>[];
      await tester.pumpWidget(
        _host(
          SeedWheelPicker(
            options: _options(<String>['A', 'B', 'C', 'D', 'E']),
            defaultValue: 'a',
            disabled: true,
            columnSemanticLabel: 'Column',
            onValueChange: values.add,
          ),
        ),
      );
      final Semantics semantics = _columnSemantics(tester, 'Column');
      expect(semantics.properties.enabled, isFalse);
      expect(semantics.properties.onIncrease, isNull);
      expect(semantics.properties.onDecrease, isNull);
      await tester.tap(find.text('C'), warnIfMissed: false);
      await tester.drag(find.byType(ListView), const Offset(0, -90));
      await tester.pumpAndSettle();
      expect(values, isEmpty);
      expect(events, isEmpty);
      expect(semantics.properties.value, 'A');
    });

    testWidgets('readOnly stays focusable and blocks changes',
        (WidgetTester tester) async {
      final List<String> values = <String>[];
      await tester.pumpWidget(
        _host(
          SeedWheelPicker(
            options: _options(<String>['A', 'B', 'C', 'D', 'E']),
            defaultValue: 'b',
            readOnly: true,
            columnSemanticLabel: 'Column',
            onValueChange: values.add,
          ),
        ),
      );
      final Semantics semantics = _columnSemantics(tester, 'Column');
      expect(semantics.properties.enabled, isTrue);
      expect(semantics.properties.readOnly, isTrue);
      expect(semantics.properties.onIncrease, isNull);
      await tester.tap(find.text('D'), warnIfMissed: false);
      await tester.drag(find.byType(ListView), const Offset(0, -90));
      await tester.pumpAndSettle();
      expect(values, isEmpty);
      expect(semantics.properties.value, 'B');
    });

    testWidgets('reduced motion commits immediately without animation',
        (WidgetTester tester) async {
      final List<String> values = <String>[];
      await tester.pumpWidget(
        _host(
          SeedWheelPicker(
            options: _options(<String>['A', 'B', 'C', 'D', 'E']),
            defaultValue: 'a',
            columnSemanticLabel: 'Column',
            onValueChange: values.add,
          ),
          disableAnimations: true,
        ),
      );
      await tester.tap(find.text('C'));
      expect(values, <String>['c']);
      await tester.pump(const Duration(milliseconds: 16));
      expect(_columnSemantics(tester, 'Column').properties.value, 'C');
    });

    testWidgets('multi-column root coordinates independent columns',
        (WidgetTester tester) async {
      final List<String> themeValues = <String>[];
      final List<String> densityValues = <String>[];
      final List<SeedWheelPickerOption> themes =
          _options(<String>['Light', 'Dark']);
      final List<SeedWheelPickerOption> densities =
          _options(<String>['Normal', 'Dense']);
      await tester.pumpWidget(
        _host(
          SeedWheelPicker.columns(
            semanticLabel: 'Settings',
            columns: <SeedWheelPickerColumn>[
              SeedWheelPickerColumn(
                id: 'theme',
                options: themes,
                defaultValue: 'light',
                semanticLabel: 'Theme',
                onValueChange: themeValues.add,
              ),
              SeedWheelPickerColumn(
                id: 'density',
                options: densities,
                defaultValue: 'normal',
                semanticLabel: 'Density',
                onValueChange: densityValues.add,
              ),
            ],
          ),
        ),
      );
      expect(_rootSemantics(tester, 'Settings'), isNotEmpty);
      expect(_columnSemantics(tester, 'Theme').properties.value, 'Light');
      expect(_columnSemantics(tester, 'Density').properties.value, 'Normal');
      await tester.tap(find.text('Dense'));
      await tester.pumpAndSettle();
      expect(themeValues, isEmpty);
      expect(densityValues, <String>['dense']);
      expect(_columnSemantics(tester, 'Density').properties.value, 'Dense');
    });

    testWidgets('custom child labels use semantics and source colors',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedWheelPicker(
            options: const <SeedWheelPickerOption>[
              SeedWheelPickerOption(
                value: 'star',
                child: Text('\u2605'),
                semanticLabel: 'Star',
              ),
              SeedWheelPickerOption(
                value: 'heart',
                child: Text('\u2665'),
                semanticLabel: 'Heart',
              ),
            ],
            defaultValue: 'heart',
            columnSemanticLabel: 'Icon',
          ),
        ),
      );
      expect(find.text('\u2605'), findsOneWidget);
      expect(find.text('\u2665'), findsOneWidget);
      expect(_columnSemantics(tester, 'Icon').properties.value, 'Heart');
      final DefaultTextStyle style = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('\u2665'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(style.style.color, SeedColors.light.fgNeutral);
      expect(style.style.fontSize, 26);
      expect(tester.getSize(find.text('\u2665')).width, greaterThan(20));
    });

    testWidgets('dark theme uses dark token colors',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedWheelPicker(
            options: _options(<String>['A', 'B', 'C']),
            defaultValue: 'a',
            columnSemanticLabel: 'Column',
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final ColoredBox background = tester.widget<ColoredBox>(
        find
            .descendant(
              of: find.byType(SeedWheelPicker),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(background.color, SeedColors.dark.bgLayerFloating);
      final DecoratedBox indicatorBox =
          tester.widget<DecoratedBox>(find.byKey(_indicatorKey));
      expect(
        (indicatorBox.decoration as BoxDecoration).color,
        SeedColors.dark.bgNeutralWeak,
      );
      expect(
        tester.widget<Text>(find.text('A')).style?.color,
        SeedColors.dark.fgNeutral,
      );
      expect(
        tester.widget<Text>(find.text('B')).style?.color,
        SeedColors.dark.fgDisabled,
      );
    });
  });
}
