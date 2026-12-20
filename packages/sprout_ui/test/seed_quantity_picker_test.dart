import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/services.dart'
    show LogicalKeyboardKey, MethodCall, SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

const ValueKey<String> _rootKey = ValueKey<String>('seed_quantity_picker_root');
const ValueKey<String> _decrementKey =
    ValueKey<String>('seed_quantity_picker_decrement');
const ValueKey<String> _incrementKey =
    ValueKey<String>('seed_quantity_picker_increment');
const ValueKey<String> _dividerAKey =
    ValueKey<String>('seed_quantity_picker_divider_0');
const ValueKey<String> _dividerBKey =
    ValueKey<String>('seed_quantity_picker_divider_1');
const ValueKey<String> _valueTextKey =
    ValueKey<String>('seed_quantity_picker_value_text');
const ValueKey<String> _placeholderKey =
    ValueKey<String>('seed_quantity_picker_value_placeholder');

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
  TextDirection? textDirection,
  double? width,
}) {
  Widget content = child;
  if (textDirection != null) {
    content = Directionality(textDirection: textDirection, child: content);
  }
  if (width != null) {
    content = SizedBox(
      width: width,
      child: Align(
        alignment: Alignment.centerLeft,
        child: content,
      ),
    );
  }
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        final MediaQueryData media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(disableAnimations: disableAnimations),
          child: Scaffold(body: Center(child: content)),
        );
      },
    ),
  );
}

List<String?> _recordHaptics(WidgetTester tester) {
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

SeedPressSurface _pressSurface(WidgetTester tester, ValueKey<String> key) {
  return tester.widget<SeedPressSurface>(
    find
        .descendant(
          of: find.byKey(key),
          matching: find.byType(SeedPressSurface),
        )
        .first,
  );
}

BoxDecoration _rootDecoration(WidgetTester tester) {
  return tester.widget<Container>(find.byKey(_rootKey)).decoration!
      as BoxDecoration;
}

Border _rootBorder(WidgetTester tester) {
  final Container root = tester.widget<Container>(find.byKey(_rootKey));
  final BoxDecoration foreground = root.foregroundDecoration! as BoxDecoration;
  return foreground.border! as Border;
}

Color _dividerColor(WidgetTester tester, ValueKey<String> key) {
  final ColoredBox box = tester.widget<ColoredBox>(
    find
        .descendant(
          of: find.byKey(key),
          matching: find.byType(ColoredBox),
        )
        .first,
  );
  return box.color;
}

IconThemeData _buttonIconTheme(WidgetTester tester, ValueKey<String> key) {
  final IconTheme theme = tester.widget<IconTheme>(
    find
        .descendant(
          of: find.byKey(key),
          matching: find.byType(IconTheme),
        )
        .first,
  );
  return theme.data;
}

Text _valueText(WidgetTester tester) {
  return tester.widget<Text>(find.byKey(_valueTextKey));
}

Semantics _rootSemantics(WidgetTester tester, String label) {
  return tester
      .widgetList<Semantics>(find.byType(Semantics))
      .firstWhere((Semantics semantics) => semantics.properties.label == label);
}

Semantics _buttonSemantics(WidgetTester tester, ValueKey<String> key) {
  return tester.widget<Semantics>(
    find
        .descendant(
          of: find.byKey(key),
          matching: find.byType(Semantics),
        )
        .first,
  );
}

void main() {
  group('SeedQuantityPicker layout and source metrics', () {
    testWidgets('medium defaults match source dimensions, colors and type',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedQuantityPicker(min: 1, max: 99, defaultValue: 2),
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(tester.getSize(find.byKey(_rootKey)).height, 40);
      expect(tester.getSize(find.byKey(_decrementKey)), const Size(40, 40));
      expect(tester.getSize(find.byKey(_incrementKey)), const Size(40, 40));
      expect(tester.getSize(find.byKey(_dividerAKey)), const Size(1, 16));
      expect(tester.getSize(find.byKey(_dividerBKey)), const Size(1, 16));
      expect(_dividerColor(tester, _dividerAKey), colors.strokeNeutralSubtle);
      expect(_dividerColor(tester, _dividerBKey), colors.strokeNeutralSubtle);

      final BoxDecoration decoration = _rootDecoration(tester);
      expect(decoration.color, colors.bgLayerDefault);
      expect(decoration.borderRadius, BorderRadius.circular(8));
      final Border border = _rootBorder(tester);
      expect(border.top.width, 1);
      expect(border.top.color, colors.strokeNeutralWeak);

      final Text value = _valueText(tester);
      expect(value.data, '2');
      expect(value.style?.fontSize, 16);
      expect(value.style?.height, closeTo(22 / 16, 0.000001));
      expect(value.style?.fontWeight, FontWeight.w500);
      expect(value.style?.color, colors.fgNeutral);
      expect(value.style?.fontFeatures?.isNotEmpty, isTrue);

      expect(_buttonIconTheme(tester, _decrementKey).size, 18);
      expect(_buttonIconTheme(tester, _decrementKey).color, colors.fgNeutral);
      expect(_buttonIconTheme(tester, _incrementKey).size, 18);
      expect(_buttonIconTheme(tester, _incrementKey).color, colors.fgNeutral);
      expect(find.byIcon(Icons.remove), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);

      final SeedPressSurface decrement = _pressSurface(tester, _decrementKey);
      final SeedPressSurface increment = _pressSurface(tester, _incrementKey);
      expect(decrement.backgroundColor, colors.bgTransparent);
      expect(decrement.pressedBackgroundColor, colors.bgTransparentPressed);
      expect(decrement.borderRadius, BorderRadius.circular(8));
      expect(decrement.semanticLabel, '수량 줄이기');
      expect(increment.backgroundColor, colors.bgTransparent);
      expect(increment.pressedBackgroundColor, colors.bgTransparentPressed);
      expect(increment.semanticLabel, '수량 늘리기');
    });

    testWidgets('small and large sizes use source dimensions and typography',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedQuantityPicker(
            min: 0,
            max: 9,
            defaultValue: 5,
            size: SeedQuantityPickerSize.small,
          ),
        ),
      );
      expect(tester.getSize(find.byKey(_rootKey)).height, 36);
      expect(tester.getSize(find.byKey(_decrementKey)), const Size(36, 36));
      expect(tester.getSize(find.byKey(_incrementKey)), const Size(36, 36));
      expect(_rootBorder(tester).top.width, 1);
      final BoxDecoration smallDecoration = _rootDecoration(tester);
      expect(smallDecoration.borderRadius, BorderRadius.circular(8));
      expect(_buttonIconTheme(tester, _decrementKey).size, 16);
      expect(_buttonIconTheme(tester, _incrementKey).size, 16);
      expect(_valueText(tester).style?.fontSize, 16);
      expect(_valueText(tester).style?.height, closeTo(22 / 16, 0.000001));

      await tester.pumpWidget(
        _host(
          const SeedQuantityPicker(
            min: 0,
            max: 9,
            defaultValue: 5,
            size: SeedQuantityPickerSize.large,
          ),
        ),
      );
      expect(tester.getSize(find.byKey(_rootKey)).height, 52);
      expect(tester.getSize(find.byKey(_decrementKey)), const Size(52, 52));
      expect(tester.getSize(find.byKey(_incrementKey)), const Size(52, 52));
      expect(_rootDecoration(tester).borderRadius, BorderRadius.circular(12));
      expect(_buttonIconTheme(tester, _decrementKey).size, 22);
      expect(_buttonIconTheme(tester, _incrementKey).size, 22);
      final Text largeValue = _valueText(tester);
      expect(largeValue.style?.fontSize, 18);
      expect(largeValue.style?.height, closeTo(24 / 18, 0.000001));
      expect(largeValue.style?.fontWeight, FontWeight.w500);
      expect(largeValue.style?.fontFeatures?.isNotEmpty, isTrue);
    });

    testWidgets('dark theme resolves source tokens',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedQuantityPicker(min: 0, max: 5, defaultValue: 2),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedColors colors = SeedColors.dark;
      expect(_rootDecoration(tester).color, colors.bgLayerDefault);
      expect(_rootBorder(tester).top.color, colors.strokeNeutralWeak);
      expect(_valueText(tester).style?.color, colors.fgNeutral);
      expect(_dividerColor(tester, _dividerAKey), colors.strokeNeutralSubtle);
      expect(find.byKey(_rootKey), findsOneWidget);
    });

    testWidgets('hug and fill layouts differ only in value display growth',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedQuantityPicker(min: 1, max: 99, defaultValue: 1),
          width: 320,
        ),
      );
      final double hugWidth = tester.getSize(find.byKey(_rootKey)).width;
      expect(hugWidth, lessThan(320));

      await tester.pumpWidget(
        _host(
          const SeedQuantityPicker(
            min: 1,
            max: 99,
            defaultValue: 1,
            layout: SeedQuantityPickerLayout.fill,
          ),
          width: 320,
        ),
      );
      expect(tester.getSize(find.byKey(_rootKey)).width, 320);
      expect(tester.getSize(find.byKey(_decrementKey)), const Size(40, 40));
      expect(tester.getSize(find.byKey(_incrementKey)), const Size(40, 40));
    });

    testWidgets(
        'hug stays content width under stretch constraints while fill fills',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SeedQuantityPicker(min: 1, max: 99, defaultValue: 1),
              ],
            ),
          ),
        ),
      );
      final Size hugSize = tester.getSize(find.byKey(_rootKey));
      expect(hugSize.height, 40);
      expect(hugSize.width, lessThan(320));
      expect(hugSize.width, greaterThanOrEqualTo(98));

      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SeedQuantityPicker(
                  min: 1,
                  max: 99,
                  defaultValue: 1,
                  layout: SeedQuantityPickerLayout.fill,
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byKey(_rootKey)).width, 320);
    });
  });

  group('SeedQuantityPicker state and interaction', () {
    testWidgets('uncontrolled increment and decrement clamp at bounds',
        (WidgetTester tester) async {
      final List<int> changes = <int>[];
      await tester.pumpWidget(
        _host(
          SeedQuantityPicker(
            min: 1,
            max: 3,
            defaultValue: 1,
            onValueChange: changes.add,
          ),
        ),
      );
      expect(_valueText(tester).data, '1');
      expect(_pressSurface(tester, _decrementKey).enabled, isFalse);
      expect(_pressSurface(tester, _incrementKey).enabled, isTrue);

      await tester.tap(find.byKey(_incrementKey));
      await tester.pump();
      expect(_valueText(tester).data, '2');
      expect(changes, <int>[2]);

      await tester.tap(find.byKey(_incrementKey));
      await tester.pump();
      expect(_valueText(tester).data, '3');
      expect(changes, <int>[2, 3]);
      expect(_pressSurface(tester, _incrementKey).enabled, isFalse);
      expect(_pressSurface(tester, _incrementKey).onTap, isNull);

      await tester.tap(find.byKey(_incrementKey), warnIfMissed: false);
      await tester.pump();
      expect(_valueText(tester).data, '3');
      expect(changes, <int>[2, 3]);

      await tester.tap(find.byKey(_decrementKey));
      await tester.pump();
      expect(_valueText(tester).data, '2');
      expect(changes, <int>[2, 3, 2]);
      await tester.tap(find.byKey(_decrementKey));
      await tester.pump();
      expect(_valueText(tester).data, '1');
      expect(_pressSurface(tester, _decrementKey).enabled, isFalse);
      expect(_pressSurface(tester, _decrementKey).onTap, isNull);
    });

    testWidgets('moves by step from current value and clamps at max',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedQuantityPicker(
            min: 0,
            max: 10,
            defaultValue: 3,
            step: 2,
          ),
        ),
      );
      await tester.tap(find.byKey(_incrementKey));
      await tester.pump();
      expect(_valueText(tester).data, '5');
      await tester.tap(find.byKey(_decrementKey));
      await tester.pump();
      expect(_valueText(tester).data, '3');
      await tester.tap(find.byKey(_incrementKey));
      await tester.pump();
      await tester.tap(find.byKey(_incrementKey));
      await tester.pump();
      await tester.tap(find.byKey(_incrementKey));
      await tester.pump();
      expect(_valueText(tester).data, '9');
      await tester.tap(find.byKey(_incrementKey));
      await tester.pump();
      expect(_valueText(tester).data, '10');
    });

    testWidgets('controlled value waits for parent rebuild',
        (WidgetTester tester) async {
      int value = 2;
      final List<int> changes = <int>[];
      late StateSetter setHostState;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              setHostState = setState;
              return SeedQuantityPicker(
                min: 1,
                max: 9,
                value: value,
                onValueChange: (int next) {
                  changes.add(next);
                  value = next;
                },
              );
            },
          ),
        ),
      );
      expect(_valueText(tester).data, '2');
      await tester.tap(find.byKey(_incrementKey));
      await tester.pump();
      expect(changes, <int>[3]);
      expect(_valueText(tester).data, '2');
      setHostState(() {});
      await tester.pump();
      expect(_valueText(tester).data, '3');
      await tester.tap(find.byKey(_decrementKey));
      await tester.pump();
      expect(changes, <int>[3, 2]);
      expect(_valueText(tester).data, '3');
      setHostState(() {});
      await tester.pump();
      expect(_valueText(tester).data, '2');
    });

    testWidgets('disabled blocks actions, uses disabled colors and semantics',
        (WidgetTester tester) async {
      final List<int> changes = <int>[];
      await tester.pumpWidget(
        _host(
          SeedQuantityPicker(
            min: 1,
            max: 5,
            defaultValue: 3,
            disabled: true,
            semanticLabel: '상품 수량',
            onValueChange: changes.add,
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(_valueText(tester).style?.color, colors.fgDisabled);
      expect(_buttonIconTheme(tester, _decrementKey).color, colors.fgDisabled);
      expect(_buttonIconTheme(tester, _incrementKey).color, colors.fgDisabled);
      expect(_rootBorder(tester).top.color, colors.strokeNeutralWeak);
      expect(_pressSurface(tester, _decrementKey).enabled, isFalse);
      expect(_pressSurface(tester, _incrementKey).enabled, isFalse);
      await tester.tap(find.byKey(_incrementKey), warnIfMissed: false);
      await tester.tap(find.byKey(_decrementKey), warnIfMissed: false);
      await tester.pump();
      expect(changes, isEmpty);
      expect(_valueText(tester).data, '3');
      final Semantics root = _rootSemantics(tester, '상품 수량');
      expect(root.properties.enabled, isFalse);
      expect(
        root.properties.validationResult,
        SemanticsValidationResult.none,
      );
    });

    testWidgets(
        'invalid state uses critical 2px border and validation semantics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedQuantityPicker(
            min: 0,
            max: 5,
            defaultValue: 2,
            invalid: true,
            semanticLabel: 'Invalid quantity',
          ),
        ),
      );
      final Border border = _rootBorder(tester);
      expect(border.top.width, 2);
      expect(border.top.color, SeedColors.light.strokeCriticalSolid);
      expect(tester.getSize(find.byKey(_rootKey)).height, 40);
      final Semantics root = _rootSemantics(tester, 'Invalid quantity');
      expect(
        root.properties.validationResult,
        SemanticsValidationResult.invalid,
      );
      expect(root.properties.enabled, isTrue);
    });

    testWidgets('readOnly keeps value but blocks both actions',
        (WidgetTester tester) async {
      final List<int> changes = <int>[];
      int removed = 0;
      await tester.pumpWidget(
        _host(
          SeedQuantityPicker(
            min: 1,
            max: 5,
            defaultValue: 2,
            readOnly: true,
            removable: true,
            onRemove: () => removed++,
            onValueChange: changes.add,
          ),
        ),
      );
      expect(_valueText(tester).style?.color, SeedColors.light.fgNeutral);
      expect(
        _buttonIconTheme(tester, _decrementKey).color,
        SeedColors.light.fgDisabled,
      );
      expect(
        _buttonIconTheme(tester, _incrementKey).color,
        SeedColors.light.fgDisabled,
      );
      await tester.tap(find.byKey(_incrementKey), warnIfMissed: false);
      await tester.tap(find.byKey(_decrementKey), warnIfMissed: false);
      await tester.pump();
      expect(changes, isEmpty);
      expect(removed, 0);
      expect(_valueText(tester).data, '2');
    });

    testWidgets('removable swaps decrement to remove only at min',
        (WidgetTester tester) async {
      int removed = 0;
      final List<int> changes = <int>[];
      await tester.pumpWidget(
        _host(
          SeedQuantityPicker(
            min: 1,
            max: 5,
            defaultValue: 1,
            removable: true,
            removeSemanticLabel: 'Remove item',
            onRemove: () => removed++,
            onValueChange: changes.add,
          ),
        ),
      );
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
      expect(find.byIcon(Icons.remove), findsNothing);
      expect(_pressSurface(tester, _decrementKey).semanticLabel, 'Remove item');
      await tester.tap(find.byKey(_decrementKey));
      await tester.pump();
      expect(removed, 1);
      expect(changes, isEmpty);
      expect(_valueText(tester).data, '1');

      await tester.pumpWidget(
        _host(
          SeedQuantityPicker(
            key: const ValueKey<String>('removable_in_range'),
            min: 1,
            max: 5,
            defaultValue: 2,
            removable: true,
            removeSemanticLabel: 'Remove item',
            onRemove: () => removed++,
            onValueChange: changes.add,
          ),
        ),
      );
      expect(find.byIcon(Icons.remove), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsNothing);
      expect(_pressSurface(tester, _decrementKey).semanticLabel, '수량 줄이기');
      await tester.tap(find.byKey(_decrementKey));
      await tester.pump();
      expect(changes, <int>[1]);
      expect(_valueText(tester).data, '1');
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('custom icons, labels and value text are applied',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedQuantityPicker(
            min: 1,
            max: 123,
            defaultValue: 2,
            semanticLabel: 'Quantity',
            decrementSemanticLabel: 'Less',
            incrementSemanticLabel: 'More',
            decrementIcon: const Icon(Icons.keyboard_arrow_down),
            incrementIcon: const Icon(Icons.keyboard_arrow_up),
            getValueText: (String valueText, int value) => '$valueText개',
          ),
        ),
      );
      expect(find.byIcon(Icons.keyboard_arrow_down), findsOneWidget);
      expect(find.byIcon(Icons.keyboard_arrow_up), findsOneWidget);
      expect(_pressSurface(tester, _decrementKey).semanticLabel, 'Less');
      expect(_pressSurface(tester, _incrementKey).semanticLabel, 'More');
      expect(_valueText(tester).data, '2개');
      final Text placeholder = tester.widget<Text>(find.byKey(_placeholderKey));
      expect(placeholder.data, '000개');
      final Opacity placeholderOpacity = tester.widget<Opacity>(
        find.ancestor(
          of: find.byKey(_placeholderKey),
          matching: find.byType(Opacity),
        ),
      );
      expect(placeholderOpacity.opacity, 0);
      expect(
        find.ancestor(
          of: find.byKey(_placeholderKey),
          matching: find.byType(ExcludeSemantics),
        ),
        findsWidgets,
      );
      expect(_valueText(tester).style?.fontFeatures?.isNotEmpty, isTrue);
    });

    testWidgets('remove state falls back to decrement icon before default',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedQuantityPicker(
            min: 1,
            max: 5,
            defaultValue: 1,
            removable: true,
            decrementIcon: Icon(Icons.keyboard_arrow_down),
          ),
        ),
      );
      expect(find.byIcon(Icons.keyboard_arrow_down), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsNothing);

      await tester.pumpWidget(
        _host(
          const SeedQuantityPicker(
            key: ValueKey<String>('remove-icon'),
            min: 1,
            max: 5,
            defaultValue: 1,
            removable: true,
            decrementIcon: Icon(Icons.keyboard_arrow_down),
            removeIcon: Icon(Icons.delete_forever),
          ),
        ),
      );
      expect(find.byIcon(Icons.delete_forever), findsOneWidget);
      expect(find.byIcon(Icons.keyboard_arrow_down), findsNothing);
    });

    testWidgets('semantics expose group, live value and action labels',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const SeedQuantityPicker(
            min: 1,
            max: 9,
            defaultValue: 2,
            semanticLabel: '상품 수량',
          ),
        ),
      );
      final Semantics root = _rootSemantics(tester, '상품 수량');
      expect(root.properties.enabled, isTrue);
      final Semantics decrement = _buttonSemantics(tester, _decrementKey);
      expect(decrement.properties.button, isTrue);
      expect(decrement.properties.label, '수량 줄이기');
      expect(decrement.properties.enabled, isTrue);
      final Semantics increment = _buttonSemantics(tester, _incrementKey);
      expect(increment.properties.label, '수량 늘리기');
      expect(increment.properties.enabled, isTrue);
      final List<Semantics> valueSemantics = tester
          .widgetList<Semantics>(
            find.ancestor(
              of: find.byKey(_valueTextKey),
              matching: find.byType(Semantics),
            ),
          )
          .where(
              (Semantics semantics) => semantics.properties.liveRegion == true)
          .toList();
      expect(valueSemantics, hasLength(1));
      expect(valueSemantics.first.properties.label, '2');
      handle.dispose();
    });
  });

  group('SeedQuantityPicker feedback, loading and direction', () {
    testWidgets('press shows pressed surface, emits tap haptic and updates',
        (WidgetTester tester) async {
      final List<String?> events = _recordHaptics(tester);
      final List<int> changes = <int>[];
      await tester.pumpWidget(
        _host(
          SeedQuantityPicker(
            min: 1,
            max: 5,
            defaultValue: 2,
            onValueChange: changes.add,
          ),
        ),
      );
      final Finder increment = find.byKey(_incrementKey);
      final TestGesture gesture =
          await tester.startGesture(tester.getCenter(increment));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pumpAndSettle();
      final AnimatedContainer surface = tester.widget<AnimatedContainer>(
        find
            .descendant(
              of: find.byKey(_incrementKey),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      expect(
        (surface.decoration! as BoxDecoration).color,
        SeedColors.light.bgTransparentPressed,
      );
      await gesture.up();
      await tester.pumpAndSettle();
      expect(changes, <int>[3]);
      expect(events, <String?>['HapticFeedbackType.lightImpact']);
      expect(_valueText(tester).data, '3');
    });

    testWidgets('disabled boundary buttons do not emit haptics',
        (WidgetTester tester) async {
      final List<String?> events = _recordHaptics(tester);
      await tester.pumpWidget(
        _host(
          const SeedQuantityPicker(min: 1, max: 5, defaultValue: 1),
        ),
      );
      await tester.tap(find.byKey(_decrementKey), warnIfMissed: false);
      await tester.pump();
      expect(events, isEmpty);
      expect(_valueText(tester).data, '1');
    });

    testWidgets('loading blocks actions, shows spinner and pressed background',
        (WidgetTester tester) async {
      final List<int> changes = <int>[];
      await tester.pumpWidget(
        _host(
          SeedQuantityPicker(
            min: 1,
            max: 5,
            defaultValue: 2,
            loading: true,
            onValueChange: changes.add,
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsNWidgets(2));
      final SeedPressSurface decrement = _pressSurface(tester, _decrementKey);
      final SeedPressSurface increment = _pressSurface(tester, _incrementKey);
      expect(decrement.enabled, isFalse);
      expect(increment.enabled, isFalse);
      expect(decrement.backgroundColor, SeedColors.light.bgTransparentPressed);
      expect(increment.backgroundColor, SeedColors.light.bgTransparentPressed);
      expect(find.byIcon(Icons.remove), findsNothing);
      expect(find.byIcon(Icons.add), findsNothing);
      await tester.tap(find.byKey(_incrementKey), warnIfMissed: false);
      await tester.pump();
      expect(changes, isEmpty);
      expect(_valueText(tester).data, '2');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('per-action loading only blocks the loading action',
        (WidgetTester tester) async {
      final List<int> changes = <int>[];
      await tester.pumpWidget(
        _host(
          SeedQuantityPicker(
            min: 1,
            max: 5,
            defaultValue: 2,
            decrementLoading: true,
            loadingIndicator: const SizedBox.square(
              key: ValueKey<String>('custom_loading'),
              dimension: 16,
            ),
            onValueChange: changes.add,
          ),
        ),
      );
      expect(
        find.byKey(const ValueKey<String>('custom_loading')),
        findsOneWidget,
      );
      expect(_pressSurface(tester, _decrementKey).enabled, isFalse);
      expect(
        _pressSurface(tester, _decrementKey).backgroundColor,
        SeedColors.light.bgTransparentPressed,
      );
      expect(_pressSurface(tester, _incrementKey).enabled, isTrue);
      expect(find.byIcon(Icons.add), findsOneWidget);
      await tester.tap(find.byKey(_incrementKey));
      await tester.pump();
      expect(changes, <int>[3]);
      expect(_valueText(tester).data, '3');
    });

    testWidgets('keyboard activation works on focused action and shows ring',
        (WidgetTester tester) async {
      final FocusHighlightStrategy previous =
          FocusManager.instance.highlightStrategy;
      addTearDown(() {
        FocusManager.instance.highlightStrategy = previous;
      });
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      final FocusNode incrementFocus = FocusNode();
      addTearDown(incrementFocus.dispose);
      await tester.pumpWidget(
        _host(
          SeedQuantityPicker(
            min: 1,
            max: 5,
            defaultValue: 2,
            incrementFocusNode: incrementFocus,
          ),
        ),
      );
      incrementFocus.requestFocus();
      await tester.pumpAndSettle();
      final Iterable<CustomPaint> rings = tester.widgetList<CustomPaint>(
        find.descendant(
          of: find.byKey(_incrementKey),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(
        rings.where((CustomPaint paint) {
          final CustomPainter? painter = paint.foregroundPainter;
          return painter != null &&
              painter.runtimeType.toString().contains('SeedFocusRingPainter');
        }),
        isNotEmpty,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(_valueText(tester).data, '3');
    });

    testWidgets('rtl keeps action order and mirrors focus reading order',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedQuantityPicker(min: 1, max: 9, defaultValue: 4),
          textDirection: TextDirection.rtl,
        ),
      );
      final double decrementX = tester.getCenter(find.byKey(_decrementKey)).dx;
      final double incrementX = tester.getCenter(find.byKey(_incrementKey)).dx;
      expect(incrementX, greaterThan(decrementX));
      expect(_dividerColor(tester, _dividerAKey),
          SeedColors.light.strokeNeutralSubtle);
      await tester.tap(find.byKey(_incrementKey));
      await tester.pump();
      expect(_valueText(tester).data, '5');
    });
  });
}
