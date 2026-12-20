import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart'
    show LogicalKeyboardKey, MethodCall, SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

const ValueKey<String> _indicatorKey = ValueKey<String>(
  'seed_segmented_control_indicator',
);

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

AnimatedContainer _itemContainer(WidgetTester tester, String label) {
  return tester.widget<AnimatedContainer>(
    find
        .ancestor(
          of: find.text(label),
          matching: find.byType(AnimatedContainer),
        )
        .first,
  );
}

Color? _itemColor(WidgetTester tester, String label) {
  final Decoration? decoration = _itemContainer(tester, label).decoration;
  return decoration is BoxDecoration ? decoration.color : null;
}

BoxBorder? _itemBorder(WidgetTester tester, String label) {
  final Decoration? decoration =
      _itemContainer(tester, label).foregroundDecoration;
  return decoration is BoxDecoration ? decoration.border : null;
}

BoxDecoration _indicatorDecoration(WidgetTester tester) {
  final AnimatedContainer container =
      tester.widget<AnimatedContainer>(find.byKey(_indicatorKey).first);
  return container.decoration! as BoxDecoration;
}

AnimatedPositioned _indicatorPositioned(WidgetTester tester) {
  return tester.widget<AnimatedPositioned>(
    find.ancestor(
      of: find.byKey(_indicatorKey).first,
      matching: find.byType(AnimatedPositioned),
    ),
  );
}

void main() {
  group('SeedSegmentedControl', () {
    testWidgets('renders source-backed container, items and indicator',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 300,
            child: SeedSegmentedControl(
              semanticLabel: 'Sort by',
              defaultValue: 'Hot',
              items: <SeedSegmentedControlItem>[
                SeedSegmentedControlItem(value: 'Hot', label: 'Hot'),
                SeedSegmentedControlItem(value: 'New', label: 'New'),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Hot'), findsOneWidget);
      expect(find.text('New'), findsOneWidget);

      final Finder rootFinder = find.byWidgetPredicate(
        (Widget widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).color ==
                SeedColors.light.bgNeutralWeakAlpha,
      );
      expect(rootFinder, findsOneWidget);
      final Container root = tester.widget<Container>(rootFinder);
      expect(root.padding, const EdgeInsets.all(4));
      final BoxDecoration rootDecoration = root.decoration! as BoxDecoration;
      expect(
        rootDecoration.borderRadius,
        BorderRadius.circular(SeedRadii.standard.full),
      );
      expect(tester.getSize(find.byType(SeedSegmentedControl)),
          const Size(300, 42));

      final BoxDecoration indicator = _indicatorDecoration(tester);
      expect(indicator.color, SeedColors.light.palette.gray00);
      expect(
        (indicator.border! as Border).top.color,
        SeedColors.light.strokeNeutralMuted,
      );
      expect(
        indicator.borderRadius,
        BorderRadius.circular(SeedRadii.standard.full),
      );

      final Rect rootRect = tester.getRect(find.byType(SeedSegmentedControl));
      final Rect indicatorRect = tester.getRect(find.byKey(_indicatorKey));
      expect(indicatorRect.left, closeTo(rootRect.left + 4, 0.01));
      expect(indicatorRect.width, closeTo(146, 0.01));
      expect(indicatorRect.height, closeTo(34, 0.01));

      final Text selected = tester.widget<Text>(find.text('Hot'));
      final TextStyle selectedStyle =
          DefaultTextStyle.of(tester.element(find.text('Hot'))).style;
      expect(selectedStyle.fontSize, 16);
      expect(selectedStyle.height, closeTo(22 / 16, 0.000001));
      expect(selectedStyle.fontWeight, FontWeight.w700);
      expect(selectedStyle.color, SeedColors.light.fgNeutral);
      expect(selected.data, 'Hot');

      final TextStyle unselectedStyle =
          DefaultTextStyle.of(tester.element(find.text('New'))).style;
      expect(unselectedStyle.color, SeedColors.light.fgNeutralSubtle);
    });

    testWidgets('supports uncontrolled selection, animation and haptics',
        (WidgetTester tester) async {
      final List<String?> haptics = _recordHaptics(tester);
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            child: SeedSegmentedControl(
              defaultValue: 'Hot',
              onValueChange: changes.add,
              items: const <SeedSegmentedControlItem>[
                SeedSegmentedControlItem(value: 'Hot', label: 'Hot'),
                SeedSegmentedControlItem(value: 'New', label: 'New'),
              ],
            ),
          ),
        ),
      );

      expect(_indicatorPositioned(tester).duration, SeedMotion.d4);
      expect(_indicatorPositioned(tester).curve, SeedMotion.easing);

      await tester.tap(find.text('New'));
      await tester.pump();
      expect(changes, <String>['New']);
      expect(haptics, <String?>['HapticFeedbackType.selectionClick']);
      await tester.pumpAndSettle();
      final Rect rootRect = tester.getRect(find.byType(SeedSegmentedControl));
      expect(
        tester.getRect(find.byKey(_indicatorKey)).left,
        closeTo(rootRect.left + 4 + 146, 0.01),
      );
      expect(
        DefaultTextStyle.of(tester.element(find.text('New'))).style.color,
        SeedColors.light.fgNeutral,
      );
      expect(
        DefaultTextStyle.of(tester.element(find.text('Hot'))).style.color,
        SeedColors.light.fgNeutralSubtle,
      );

      await tester.tap(find.text('Hot'));
      await tester.pumpAndSettle();
      expect(changes, <String>['New', 'Hot']);
      expect(
        tester.getRect(find.byKey(_indicatorKey)).left,
        closeTo(rootRect.left + 4, 0.01),
      );
      expect(haptics.length, 2);

      await tester.tap(find.text('Hot'));
      await tester.pump();
      expect(changes, <String>['New', 'Hot']);
      expect(haptics.length, 3);
    });

    testWidgets('supports controlled value and honors parent state',
        (WidgetTester tester) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 260,
            child: SeedSegmentedControl(
              value: 'Hot',
              onValueChange: changes.add,
              items: const <SeedSegmentedControlItem>[
                SeedSegmentedControlItem(value: 'Hot', label: 'Hot'),
                SeedSegmentedControlItem(value: 'New', label: 'New'),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('New'));
      await tester.pump();
      expect(changes, <String>['New']);
      expect(
        DefaultTextStyle.of(tester.element(find.text('Hot'))).style.color,
        SeedColors.light.fgNeutral,
      );
      expect(
        DefaultTextStyle.of(tester.element(find.text('New'))).style.color,
        SeedColors.light.fgNeutralSubtle,
      );

      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 260,
            child: SeedSegmentedControl(
              value: 'New',
              onValueChange: changes.add,
              items: const <SeedSegmentedControlItem>[
                SeedSegmentedControlItem(value: 'Hot', label: 'Hot'),
                SeedSegmentedControlItem(value: 'New', label: 'New'),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        DefaultTextStyle.of(tester.element(find.text('New'))).style.color,
        SeedColors.light.fgNeutral,
      );
      final Rect rootRect = tester.getRect(find.byType(SeedSegmentedControl));
      expect(
        tester.getRect(find.byKey(_indicatorKey)).left,
        closeTo(rootRect.left + 4 + (260 - 8) / 2, 0.01),
      );
    });

    testWidgets(
        'disabled control and disabled item block selection and haptics',
        (WidgetTester tester) async {
      final List<String?> haptics = _recordHaptics(tester);
      int changes = 0;
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: 260,
                child: SeedSegmentedControl(
                  disabled: true,
                  defaultValue: 'Hot',
                  onValueChange: (_) => changes++,
                  items: const <SeedSegmentedControlItem>[
                    SeedSegmentedControlItem(value: 'Hot', label: 'Hot'),
                    SeedSegmentedControlItem(value: 'New', label: 'New'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: 320,
                child: SeedSegmentedControl(
                  defaultValue: 'Hot',
                  onValueChange: (_) => changes++,
                  items: const <SeedSegmentedControlItem>[
                    SeedSegmentedControlItem(value: 'Hot', label: 'Hot'),
                    SeedSegmentedControlItem(
                      value: 'New',
                      label: 'New',
                      disabled: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

      final BoxDecoration disabledIndicator = _indicatorDecoration(tester);
      expect(disabledIndicator.color, SeedColors.light.bgDisabled);
      expect(
        DefaultTextStyle.of(tester.element(find.text('New').first)).style.color,
        SeedColors.light.fgDisabled,
      );
      await tester.tap(find.text('New').first, warnIfMissed: false);
      await tester.pump();
      expect(changes, 0);
      expect(haptics, isEmpty);

      expect(
        DefaultTextStyle.of(tester.element(find.text('New').last)).style.color,
        SeedColors.light.fgDisabled,
      );
      await tester.tap(find.text('New').last, warnIfMissed: false);
      await tester.pump();
      expect(changes, 0);
      expect(haptics, isEmpty);

      await tester.tap(find.text('Hot').last);
      await tester.pump();
      expect(haptics, <String?>['HapticFeedbackType.selectionClick']);
      expect(changes, 0);
    });

    testWidgets('supports pressed, hover and reduced motion states',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            child: SeedSegmentedControl(
              defaultValue: 'Hot',
              onValueChange: (_) {},
              items: const <SeedSegmentedControlItem>[
                SeedSegmentedControlItem(value: 'Hot', label: 'Hot'),
                SeedSegmentedControlItem(value: 'New', label: 'New'),
              ],
            ),
          ),
        ),
      );

      expect(_itemColor(tester, 'New'), Colors.transparent);
      expect(_itemBorder(tester, 'New'), isNull);

      final TestGesture gesture =
          await tester.startGesture(tester.getCenter(find.text('New')));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_itemColor(tester, 'New'), SeedColors.light.bgNeutralWeakPressed);
      expect(
        (_itemBorder(tester, 'New')! as Border).top.color,
        SeedColors.light.strokeNeutralMuted,
      );
      final AnimatedScale pressedScale = tester.widget<AnimatedScale>(
        find.ancestor(
          of: find.text('New'),
          matching: find.byType(AnimatedScale),
        ),
      );
      expect(pressedScale.scale, SeedMotion.pressScale);
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(_itemColor(tester, 'New'), Colors.transparent);

      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('Hot')));
      await tester.pumpAndSettle();
      expect(_itemColor(tester, 'Hot'), SeedColors.light.palette.gray100);
      expect(
        (_itemBorder(tester, 'Hot')! as Border).top.color,
        SeedColors.light.strokeNeutralMuted,
      );
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_itemColor(tester, 'Hot'), Colors.transparent);

      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            child: SeedSegmentedControl(
              defaultValue: 'Hot',
              onValueChange: (_) {},
              items: const <SeedSegmentedControlItem>[
                SeedSegmentedControlItem(value: 'Hot', label: 'Hot'),
                SeedSegmentedControlItem(value: 'New', label: 'New'),
              ],
            ),
          ),
          disableAnimations: true,
        ),
      );
      expect(_indicatorPositioned(tester).duration, Duration.zero);
      final TestGesture reduced =
          await tester.startGesture(tester.getCenter(find.text('New')));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      final AnimatedScale reducedScale = tester.widget<AnimatedScale>(
        find.ancestor(
          of: find.text('New'),
          matching: find.byType(AnimatedScale),
        ),
      );
      expect(reducedScale.scale, 1);
      await reduced.cancel();
      await tester.pumpAndSettle();
    });

    testWidgets('supports notification dot and custom child content',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 360,
            child: SeedSegmentedControl(
              defaultValue: 'a',
              onValueChange: (_) {},
              items: const <SeedSegmentedControlItem>[
                SeedSegmentedControlItem(
                  value: 'a',
                  label: 'Annual',
                  notification: true,
                ),
                SeedSegmentedControlItem(
                  value: 'b',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.star, size: 16),
                      SizedBox(width: 6),
                      Text('Custom'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Annual'), findsOneWidget);
      expect(find.text('Custom'), findsOneWidget);
      final Finder dotFinder = find.byWidgetPredicate(
        (Widget widget) =>
            widget is Container &&
            widget.constraints ==
                BoxConstraints.tightFor(width: 6, height: 6) &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).color ==
                SeedColors.light.bgBrandSolid,
      );
      expect(dotFinder, findsOneWidget);
      final Widget custom = tester.widget(find.byType(Row).last);
      expect(custom, isNotNull);
    });

    testWidgets('supports keyboard activation and arrow navigation',
        (WidgetTester tester) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            child: SeedSegmentedControl(
              defaultValue: 'Hot',
              onValueChange: changes.add,
              items: const <SeedSegmentedControlItem>[
                SeedSegmentedControlItem(value: 'Hot', label: 'Hot'),
                SeedSegmentedControlItem(value: 'New', label: 'New'),
                SeedSegmentedControlItem(
                  value: 'Off',
                  label: 'Off',
                  disabled: true,
                ),
              ],
            ),
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, isNotNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(changes, <String>['New']);
      expect(
        DefaultTextStyle.of(tester.element(find.text('New'))).style.color,
        SeedColors.light.fgNeutral,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(changes, <String>['New', 'Hot']);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(changes, <String>['New', 'Hot']);
    });

    testWidgets('exposes radio group semantics and dark theme colors',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            child: SeedSegmentedControl(
              semanticLabel: 'Sort by',
              defaultValue: 'Hot',
              onValueChange: (_) {},
              items: const <SeedSegmentedControlItem>[
                SeedSegmentedControlItem(value: 'Hot', label: 'Hot'),
                SeedSegmentedControlItem(
                  value: 'New',
                  label: 'New',
                  semanticLabel: 'New items',
                ),
              ],
            ),
          ),
          theme: SeedTheme.dark(),
        ),
      );

      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics &&
              widget.properties.label == 'Sort by' &&
              widget.container == true &&
              widget.explicitChildNodes == true,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics &&
              widget.properties.checked == true &&
              widget.properties.inMutuallyExclusiveGroup == true,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics &&
              widget.properties.label == 'New items' &&
              widget.properties.checked == false &&
              widget.properties.inMutuallyExclusiveGroup == true,
        ),
        findsOneWidget,
      );

      final BoxDecoration indicator = _indicatorDecoration(tester);
      expect(indicator.color, SeedColors.dark.palette.gray00);
      expect(
        (indicator.border! as Border).top.color,
        SeedColors.dark.strokeNeutralMuted,
      );
      expect(
        DefaultTextStyle.of(tester.element(find.text('Hot'))).style.color,
        SeedColors.dark.fgNeutral,
      );
      expect(
        DefaultTextStyle.of(tester.element(find.text('New'))).style.color,
        SeedColors.dark.fgNeutralSubtle,
      );
    });

    testWidgets('sizes segments equally and handles loose and narrow widths',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSegmentedControl(
            defaultValue: 'a',
            items: <SeedSegmentedControlItem>[
              SeedSegmentedControlItem(value: 'a', label: 'A'),
              SeedSegmentedControlItem(value: 'b', label: 'B'),
            ],
          ),
        ),
      );
      final Size looseSize = tester.getSize(find.byType(SeedSegmentedControl));
      expect(looseSize.width, 86 * 2 + 8);
      expect(looseSize.height, 42);

      await tester.pumpWidget(
        _host(
          const SeedSegmentedControl(
            defaultValue: 'a',
            items: <SeedSegmentedControlItem>[
              SeedSegmentedControlItem(value: 'a', label: '가격 높은 순'),
              SeedSegmentedControlItem(value: 'b', label: '할인율 높은 순'),
            ],
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(SeedSegmentedControl)).width,
        greaterThan(86 * 2 + 8),
      );

      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 120,
            child: SeedSegmentedControl(
              defaultValue: 'a',
              items: <SeedSegmentedControlItem>[
                SeedSegmentedControlItem(value: 'a', label: 'Alpha'),
                SeedSegmentedControlItem(value: 'b', label: 'Beta'),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(SeedSegmentedControl)).width, 120);
      expect(
        tester
            .getRect(find
                .byKey(ValueKey<String>('seed_segmented_control_indicator')))
            .width,
        closeTo((120 - 8) / 2, 0.01),
      );
    });

    testWidgets('stretches segments to equal height when labels wrap',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 180,
            child: SeedSegmentedControl(
              defaultValue: 'short',
              items: <SeedSegmentedControlItem>[
                SeedSegmentedControlItem(value: 'short', label: 'A'),
                SeedSegmentedControlItem(
                  value: 'long',
                  label: 'Very long segment label that wraps',
                ),
              ],
            ),
          ),
        ),
      );
      final Size shortSize = tester.getSize(
        find.byKey(
          const ValueKey<String>('seed_segmented_control_segment_short'),
        ),
      );
      final Size longSize = tester.getSize(
        find.byKey(
          const ValueKey<String>('seed_segmented_control_segment_long'),
        ),
      );
      expect(longSize.height, greaterThan(34));
      expect(shortSize.height, closeTo(longSize.height, 0.001));
    });
  });
}
