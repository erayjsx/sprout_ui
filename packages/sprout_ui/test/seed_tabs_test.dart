import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

const ValueKey<String> _indicatorKey = ValueKey<String>('seed_tabs_indicator');

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
  double width = 360,
  double textScale = 1,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(400, 800),
        textScaler: TextScaler.linear(textScale),
        disableAnimations: disableAnimations,
      ),
      child: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: width, child: child),
        ),
      ),
    ),
  );
}

List<SeedTab> _tabs({bool withBadge = false}) {
  return <SeedTab>[
    const SeedTab(value: '1', label: 'One'),
    const SeedTab(value: '2', label: 'Two'),
    SeedTab(
      value: '3',
      label: 'Three',
      notification: withBadge,
    ),
  ];
}

Widget _lineTabs({
  Key? key,
  String? value,
  String? defaultValue = '1',
  ValueChanged<String>? onValueChange,
  List<SeedTab>? tabs,
  SeedTabsSize? size,
  SeedTabsTriggerLayout triggerLayout = SeedTabsTriggerLayout.fill,
  SeedTabsTone tone = SeedTabsTone.layer,
  ScrollController? scrollController,
  String? semanticLabel,
  String? listSemanticLabel,
}) {
  return SeedTabs(
    key: key,
    value: value,
    defaultValue: defaultValue,
    onValueChange: onValueChange,
    size: size,
    triggerLayout: triggerLayout,
    tone: tone,
    semanticLabel: semanticLabel,
    children: <Widget>[
      SeedTabList(
        tabs: tabs ?? _tabs(),
        scrollController: scrollController,
        semanticLabel: listSemanticLabel,
      ),
    ],
  );
}

Widget _chipTabs({
  String? value,
  String? defaultValue = '1',
  ValueChanged<String>? onValueChange,
  List<SeedTab>? tabs,
  SeedTabsChipVariant chipVariant = SeedTabsChipVariant.neutralSolid,
  SeedTabsSize? size,
  ScrollController? scrollController,
}) {
  return SeedTabs(
    value: value,
    defaultValue: defaultValue,
    onValueChange: onValueChange,
    variant: SeedTabsVariant.chip,
    chipVariant: chipVariant,
    size: size,
    children: <Widget>[
      SeedTabList(
        tabs: tabs ?? _tabs(),
        scrollController: scrollController,
      ),
    ],
  );
}

SeedPressSurface _surfaceAt(WidgetTester tester, int index) {
  return tester.widget<SeedPressSurface>(
    find.byType(SeedPressSurface).at(index),
  );
}

BoxDecoration? _lineListDecoration(WidgetTester tester) {
  final Iterable<DecoratedBox> boxes = tester.widgetList<DecoratedBox>(
    find.descendant(
      of: find.byType(SeedTabList),
      matching: find.byType(DecoratedBox),
    ),
  );
  for (final DecoratedBox box in boxes) {
    final Decoration decoration = box.decoration;
    if (decoration is BoxDecoration) {
      final BoxBorder? border = decoration.border;
      if (border is Border &&
          border.bottom.width == 1 &&
          border.bottom.color == SeedColors.light.strokeNeutralMuted) {
        return decoration;
      }
    }
  }
  return null;
}

AnimatedPositioned _indicator(WidgetTester tester) {
  return tester.widget<AnimatedPositioned>(find.byKey(_indicatorKey));
}

Semantics _tabSemantics(WidgetTester tester, String label) {
  final Iterable<Semantics> semantics = tester.widgetList<Semantics>(
    find.ancestor(of: find.text(label), matching: find.byType(Semantics)),
  );
  return semantics.firstWhere(
    (Semantics item) => item.properties.selected != null,
  );
}

Color _chipAnimatedColor(WidgetTester tester, int index) {
  final AnimatedContainer container = tester.widget<AnimatedContainer>(
    find
        .descendant(
          of: find.byType(SeedPressSurface).at(index),
          matching: find.byType(AnimatedContainer),
        )
        .first,
  );
  return (container.decoration! as BoxDecoration).color!;
}

void main() {
  group('SeedTabs line variant', () {
    testWidgets('renders default fill small metrics, colors and indicator',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(_lineTabs()));
      await tester.pumpAndSettle();
      final SeedColors colors = SeedColors.light;
      expect(find.byType(SeedPressSurface), findsNWidgets(3));
      for (int index = 0; index < 3; index++) {
        final SeedPressSurface surface = _surfaceAt(tester, index);
        expect(surface.backgroundColor, colors.bgTransparent);
        expect(surface.pressedBackgroundColor, colors.bgTransparent);
        expect(surface.border, isNull);
        expect(surface.borderRadius, BorderRadius.zero);
        expect(surface.padding, const EdgeInsets.symmetric(horizontal: 10));
        expect(surface.minHeight, 40);
        expect(surface.isButton, isTrue);
        expect(surface.enabled, isTrue);
        expect(
            tester.getSize(find.byType(SeedPressSurface).at(index)).height, 40);
        expect(tester.getSize(find.byType(SeedPressSurface).at(index)).width,
            closeTo(120, 0.001));
      }
      final Text selected = tester.widget<Text>(find.text('One'));
      expect(selected.style?.fontSize, 14);
      expect(selected.style?.height, closeTo(19 / 14, 0.000001));
      expect(selected.style?.fontWeight, FontWeight.w700);
      expect(selected.style?.color, colors.fgNeutral);
      final Text unselected = tester.widget<Text>(find.text('Two'));
      expect(unselected.style?.fontSize, 14);
      expect(unselected.style?.fontWeight, FontWeight.w700);
      expect(unselected.style?.color, colors.fgNeutralSubtle);
      final BoxDecoration? decoration = _lineListDecoration(tester);
      expect(decoration, isNotNull);
      expect(decoration!.color, colors.bgLayer);
      final AnimatedPositioned indicator = _indicator(tester);
      expect(indicator.left, closeTo(16, 0.001));
      expect(indicator.width, closeTo(88, 0.001));
      expect(indicator.height, 2);
      expect(indicator.bottom, 0);
      expect(indicator.duration, SeedMotion.d4);
      expect(indicator.curve, SeedMotion.easing);
      final ColoredBox indicatorBox = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byKey(_indicatorKey),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(indicatorBox.color, colors.fgNeutral);
    });

    testWidgets('supports medium size typography and metrics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(_lineTabs(size: SeedTabsSize.medium)),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(SeedPressSurface).first).height, 44);
      expect(_surfaceAt(tester, 0).minHeight, 44);
      final Text selected = tester.widget<Text>(find.text('One'));
      expect(selected.style?.fontSize, 16);
      expect(selected.style?.height, closeTo(22 / 16, 0.000001));
      expect(selected.style?.fontWeight, FontWeight.w700);
      final Text unselected = tester.widget<Text>(find.text('Two'));
      expect(unselected.style?.fontSize, 16);
      expect(_indicator(tester).width, closeTo(88, 0.001));
    });

    testWidgets('uncontrolled selection, callbacks and indicator animation',
        (WidgetTester tester) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _host(_lineTabs(onValueChange: changes.add)),
      );
      await tester.pumpAndSettle();
      expect(_indicator(tester).left, closeTo(16, 0.001));
      await tester.tap(find.text('Two'));
      await tester.pump();
      await tester.pump();
      expect(changes, <String>['2']);
      expect(_indicator(tester).left, closeTo(136, 0.001));
      await tester.pump(const Duration(milliseconds: 100));
      final double midLeft = tester.getRect(find.byKey(_indicatorKey)).left;
      expect(midLeft, greaterThan(16));
      expect(midLeft, lessThan(136));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(_indicatorKey)).left, closeTo(136, 0.5));
      expect(
        tester.widget<Text>(find.text('Two')).style?.color,
        SeedColors.light.fgNeutral,
      );
      await tester.tap(find.text('Two'));
      await tester.pump();
      expect(changes, <String>['2']);
      await tester.pumpWidget(
        _host(
          _lineTabs(
            key: const ValueKey<String>('controlled'),
            value: '3',
            onValueChange: changes.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_indicator(tester).left, closeTo(256, 0.001));
      await tester.tap(find.text('One'));
      await tester.pump();
      expect(changes.last, '1');
      expect(_indicator(tester).left, closeTo(256, 0.001));
      expect(
        tester.widget<Text>(find.text('Three')).style?.color,
        SeedColors.light.fgNeutral,
      );
    });

    testWidgets('uses zero duration for indicator with reduced motion',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          _lineTabs(),
          disableAnimations: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(_indicator(tester).duration, Duration.zero);
      await tester.tap(find.text('Two'));
      await tester.pump();
      await tester.pump();
      expect(tester.getRect(find.byKey(_indicatorKey)).left, closeTo(136, 0.5));
    });

    testWidgets('hug layout uses gutter padding, intrinsic widths and scroll',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          _lineTabs(triggerLayout: SeedTabsTriggerLayout.hug),
          width: 360,
        ),
      );
      await tester.pumpAndSettle();
      final Rect first = tester.getRect(find.byType(SeedPressSurface).first);
      expect(first.left, closeTo(16, 0.001));
      expect(first.width, lessThan(120));
      final Rect second = tester.getRect(find.byType(SeedPressSurface).at(1));
      expect(second.left, closeTo(first.right, 0.001));
      expect(_indicator(tester).left, closeTo(16, 0.001));
      expect(_indicator(tester).width, closeTo(first.width, 0.001));
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    testWidgets('tone transparent removes the list background',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(_lineTabs(tone: SeedTabsTone.transparent)),
      );
      await tester.pumpAndSettle();
      final BoxDecoration? decoration = _lineListDecoration(tester);
      expect(decoration, isNotNull);
      expect(decoration!.color, isNull);
      expect(
        (decoration.border! as Border).bottom.color,
        SeedColors.light.strokeNeutralMuted,
      );
    });

    testWidgets('disabled tabs use disabled color and block interaction',
        (WidgetTester tester) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _host(
          _lineTabs(
            tabs: const <SeedTab>[
              SeedTab(value: '1', label: 'One'),
              SeedTab(value: '2', label: 'Two', disabled: true),
              SeedTab(value: '3', label: 'Three'),
            ],
            onValueChange: changes.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final Text disabledText = tester.widget<Text>(find.text('Two'));
      expect(disabledText.style?.color, SeedColors.light.fgDisabled);
      final SeedPressSurface disabledSurface = _surfaceAt(tester, 1);
      expect(disabledSurface.enabled, isFalse);
      expect(disabledSurface.onTap, isNull);
      expect(disabledSurface.cursor, SystemMouseCursors.forbidden);
      await tester.tap(find.text('Two'), warnIfMissed: false);
      await tester.pump();
      expect(changes, isEmpty);
      final Semantics disabledSemantics = _tabSemantics(tester, 'Two');
      expect(disabledSemantics.properties.enabled, isFalse);
      expect(disabledSemantics.properties.selected, isFalse);
    });

    testWidgets('keyboard arrows, home, end and focus traversal',
        (WidgetTester tester) async {
      final FocusNode first = FocusNode();
      final FocusNode second = FocusNode();
      final FocusNode third = FocusNode();
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      addTearDown(third.dispose);
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _host(
          _lineTabs(
            onValueChange: changes.add,
            tabs: <SeedTab>[
              SeedTab(value: '1', label: 'One', focusNode: first),
              SeedTab(
                value: '2',
                label: 'Two',
                disabled: true,
                focusNode: second,
              ),
              SeedTab(value: '3', label: 'Three', focusNode: third),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(first.skipTraversal, isFalse);
      expect(second.skipTraversal, isTrue);
      expect(third.skipTraversal, isTrue);
      first.requestFocus();
      await tester.pump();
      expect(first.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(changes, <String>['3']);
      expect(third.hasFocus, isTrue);
      expect(third.skipTraversal, isFalse);
      expect(first.skipTraversal, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(changes, <String>['3', '1']);
      expect(first.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      expect(changes.last, '3');
      expect(third.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pumpAndSettle();
      expect(changes.last, '1');
      expect(first.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(changes.last, '3');
      expect(third.hasFocus, isTrue);
    });

    testWidgets('keyboard activation selects focused tab',
        (WidgetTester tester) async {
      final FocusNode secondFocus = FocusNode();
      addTearDown(secondFocus.dispose);
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _host(
          _lineTabs(
            onValueChange: changes.add,
            tabs: <SeedTab>[
              const SeedTab(value: '1', label: 'One'),
              SeedTab(
                value: '2',
                label: 'Two',
                focusNode: secondFocus,
              ),
              const SeedTab(value: '3', label: 'Three'),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      secondFocus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(changes, isNotEmpty);
      expect(changes.last, '2');
      expect(
        tester.widget<Text>(find.text('Two')).style?.color,
        SeedColors.light.fgNeutral,
      );
      secondFocus.requestFocus();
      await tester.pump();
      changes.clear();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
    });

    testWidgets('exposes tab semantics and list semantics label',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _lineTabs(
            listSemanticLabel: 'Content sections',
            semanticLabel: 'Tabs root',
            tabs: const <SeedTab>[
              SeedTab(
                value: '1',
                label: 'One',
                semanticLabel: 'First tab',
              ),
              SeedTab(value: '2', label: 'Two'),
              SeedTab(value: '3', label: 'Three', disabled: true),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Tabs root'), findsOneWidget);
      expect(find.bySemanticsLabel('Content sections'), findsOneWidget);
      expect(find.bySemanticsLabel('First tab'), findsOneWidget);
      final Semantics first = _tabSemantics(tester, 'One');
      expect(first.properties.button, isTrue);
      expect(first.properties.selected, isTrue);
      expect(first.properties.enabled, isTrue);
      expect(first.properties.label, 'First tab');
      final Semantics second = _tabSemantics(tester, 'Two');
      expect(second.properties.selected, isFalse);
      expect(second.properties.inMutuallyExclusiveGroup, isTrue);
      final Semantics third = _tabSemantics(tester, 'Three');
      expect(third.properties.enabled, isFalse);
      expect(third.properties.selected, isFalse);
      handle.dispose();
    });

    testWidgets('supports custom child, notification badge and dark theme',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          _lineTabs(
            tabs: <SeedTab>[
              const SeedTab(
                value: '1',
                child: Text('Custom'),
              ),
              const SeedTab(
                value: '2',
                label: 'Two',
                notification: true,
              ),
              const SeedTab(
                value: '3',
                label: 'Three',
                badge: SizedBox(
                  key: ValueKey<String>('custom-badge'),
                  width: 8,
                  height: 8,
                ),
              ),
            ],
          ),
          theme: SeedTheme.dark(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Custom'), findsOneWidget);
      expect(
          find.byKey(const ValueKey<String>('custom-badge')), findsOneWidget);
      final DefaultTextStyle style = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('Custom'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(style.style.color, SeedColors.dark.fgNeutral);
      expect(style.style.fontSize, 14);
      expect(style.style.fontWeight, FontWeight.w700);
      final BoxDecoration? decoration = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(SeedTabList),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((DecoratedBox box) => box.decoration)
          .whereType<BoxDecoration>()
          .firstWhere((BoxDecoration d) => d.color == SeedColors.dark.bgLayer);
      expect(decoration!.color, SeedColors.dark.bgLayer);
      await tester.tap(find.text('Two'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.text('Two')).style?.color,
        SeedColors.dark.fgNeutral,
      );
      final Finder dots = find.descendant(
        of: find.byType(SeedTabList),
        matching: find.byWidgetPredicate((Widget widget) {
          if (widget is! SizedBox) {
            return false;
          }
          final Widget? child = widget.child;
          if (child is! DecoratedBox) {
            return false;
          }
          final Decoration decoration = child.decoration;
          return decoration is BoxDecoration &&
              decoration.color == SeedColors.dark.bgBrandSolid;
        }),
      );
      expect(dots, findsOneWidget);
    });

    testWidgets('overlays line notification without shifting the label',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          _lineTabs(
            tabs: const <SeedTab>[
              SeedTab(value: '1', label: 'One', notification: true),
              SeedTab(value: '2', label: 'Two'),
              SeedTab(value: '3', label: 'Three'),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final Rect labelRect = tester.getRect(find.text('One'));
      final Rect tabRect = tester.getRect(find.byType(SeedPressSurface).first);
      expect(labelRect.center.dx, closeTo(tabRect.center.dx, 0.5));
      final Finder dotFinder = find.descendant(
        of: find.byType(SeedTabList),
        matching: find.byWidgetPredicate((Widget widget) {
          if (widget is! SizedBox || widget.width != 6 || widget.height != 6) {
            return false;
          }
          final Widget? child = widget.child;
          if (child is! DecoratedBox) {
            return false;
          }
          final Decoration decoration = child.decoration;
          return decoration is BoxDecoration &&
              decoration.color == SeedColors.light.bgBrandSolid;
        }),
      );
      expect(dotFinder, findsOneWidget);
      final Rect dotRect = tester.getRect(dotFinder);
      expect(dotRect.left - labelRect.right, closeTo(2, 0.001));
      expect(dotRect.top, closeTo(labelRect.top, 0.001));
    });

    testWidgets('clears the indicator when the selected value is missing',
        (WidgetTester tester) async {
      const ValueKey<String> key = ValueKey<String>('controlled-tabs');
      await tester.pumpWidget(
        _host(
          _lineTabs(
            key: key,
            value: '1',
            onValueChange: (String value) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(_indicatorKey), findsOneWidget);
      await tester.pumpWidget(
        _host(
          _lineTabs(
            key: key,
            value: 'missing',
            onValueChange: (String value) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(_indicatorKey), findsNothing);
    });

    testWidgets('validates tab and tab list arguments',
        (WidgetTester tester) async {
      expect(
        () => SeedTab(value: '1'),
        throwsAssertionError,
      );
      expect(
        () => SeedTab(
          value: '1',
          label: 'A',
          child: const Text('B'),
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedTab(
          value: '1',
          label: 'A',
          notification: true,
          badge: const SizedBox(),
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedTabs(
          size: SeedTabsSize.large,
          children: const <Widget>[],
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedTabs(
          variant: SeedTabsVariant.chip,
          size: SeedTabsSize.small,
          children: const <Widget>[],
        ),
        throwsAssertionError,
      );
    });
  });

  group('SeedTabs chip variant', () {
    testWidgets('renders medium sizes, spacing, colors and no indicator',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(_chipTabs()));
      await tester.pumpAndSettle();
      final SeedColors colors = SeedColors.light;
      expect(find.byKey(_indicatorKey), findsNothing);
      expect(find.byType(SeedPressSurface), findsNWidgets(3));
      for (int index = 0; index < 3; index++) {
        final SeedPressSurface surface = _surfaceAt(tester, index);
        expect(surface.borderRadius, BorderRadius.circular(9999));
        expect(surface.padding, const EdgeInsets.symmetric(horizontal: 14));
        expect(surface.minHeight, 36);
        expect(surface.minWidth, 48);
        expect(surface.isButton, isTrue);
        expect(
            tester.getSize(find.byType(SeedPressSurface).at(index)).height, 36);
        expect(
          tester.getSize(find.byType(SeedPressSurface).at(index)).width,
          greaterThanOrEqualTo(48),
        );
      }
      expect(_surfaceAt(tester, 0).backgroundColor, colors.bgNeutralSolid);
      expect(
        _surfaceAt(tester, 0).pressedBackgroundColor,
        colors.bgNeutralSolidPressed,
      );
      expect(_surfaceAt(tester, 1).backgroundColor, colors.bgNeutralWeakAlpha);
      expect(_surfaceAt(tester, 1).pressedBackgroundColor,
          colors.bgNeutralWeakAlphaPressed);
      expect(_surfaceAt(tester, 1).border, isNull);
      final Rect first = tester.getRect(find.byType(SeedPressSurface).first);
      final Rect second = tester.getRect(find.byType(SeedPressSurface).at(1));
      expect(first.left, closeTo(16, 0.001));
      expect(second.left - first.right, closeTo(8, 0.001));
      final Text selected = tester.widget<Text>(find.text('One'));
      expect(selected.style?.fontSize, 14);
      expect(selected.style?.height, closeTo(19 / 14, 0.000001));
      expect(selected.style?.fontWeight, FontWeight.w500);
      expect(selected.style?.color, colors.fgOnNeutralSolid);
      final Text unselected = tester.widget<Text>(find.text('Two'));
      expect(unselected.style?.color, colors.fgNeutral);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
      expect(_chipAnimatedColor(tester, 0), colors.bgNeutralSolid);
      expect(_chipAnimatedColor(tester, 1), colors.bgNeutralWeakAlpha);
    });

    testWidgets('renders large sizes and neutral outline variant',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          _chipTabs(
            size: SeedTabsSize.large,
            chipVariant: SeedTabsChipVariant.neutralOutline,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final SeedColors colors = SeedColors.light;
      final SeedPressSurface selected = _surfaceAt(tester, 0);
      expect(selected.minHeight, 40);
      expect(selected.minWidth, 52);
      expect(selected.padding, const EdgeInsets.symmetric(horizontal: 16));
      expect(selected.backgroundColor, colors.bgNeutralSolid);
      expect(selected.pressedBackgroundColor, colors.bgNeutralSolidPressed);
      expect(selected.border, isNull);
      final SeedPressSurface unselected = _surfaceAt(tester, 1);
      expect(unselected.minHeight, 40);
      expect(unselected.minWidth, 52);
      expect(unselected.backgroundColor, colors.bgTransparent);
      expect(unselected.pressedBackgroundColor, colors.bgTransparentPressed);
      final Border border = unselected.border! as Border;
      expect(border.top.color, colors.strokeNeutralWeak);
      expect(border.top.width, 1);
      expect(tester.getSize(find.byType(SeedPressSurface).first).height, 40);
    });

    testWidgets('selection, disabled opacity and semantics',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _host(
          _chipTabs(
            onValueChange: changes.add,
            tabs: const <SeedTab>[
              SeedTab(value: '1', label: 'One'),
              SeedTab(value: '2', label: 'Two', disabled: true),
              SeedTab(value: '3', label: 'Three'),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final SeedPressSurface disabled = _surfaceAt(tester, 1);
      expect(disabled.enabled, isFalse);
      expect(disabled.onTap, isNull);
      expect(disabled.cursor, SystemMouseCursors.forbidden);
      final Opacity opacity = tester.widget<Opacity>(
        find
            .ancestor(
              of: find.text('Two'),
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(opacity.opacity, 0.5);
      await tester.tap(find.text('Two'), warnIfMissed: false);
      await tester.pump();
      expect(changes, isEmpty);
      final Semantics disabledSemantics = _tabSemantics(tester, 'Two');
      expect(disabledSemantics.properties.enabled, isFalse);
      await tester.tap(find.text('Three'));
      await tester.pumpAndSettle();
      expect(changes, <String>['3']);
      expect(_surfaceAt(tester, 2).backgroundColor,
          SeedColors.light.bgNeutralSolid);
      expect(_chipAnimatedColor(tester, 2), SeedColors.light.bgNeutralSolid);
      expect(
        tester.widget<Text>(find.text('Three')).style?.color,
        SeedColors.light.fgOnNeutralSolid,
      );
      handle.dispose();
    });

    testWidgets('notification is inline after label with source gap',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          _chipTabs(
            tabs: const <SeedTab>[
              SeedTab(value: '1', label: 'One', notification: true),
              SeedTab(value: '2', label: 'Two'),
              SeedTab(value: '3', label: 'Three'),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final Rect labelRect = tester.getRect(find.text('One'));
      final Finder dotFinder = find.descendant(
        of: find.byType(SeedTabList),
        matching: find.byWidgetPredicate((Widget widget) {
          if (widget is! SizedBox || widget.width != 6 || widget.height != 6) {
            return false;
          }
          final Widget? child = widget.child;
          if (child is! DecoratedBox) {
            return false;
          }
          final Decoration decoration = child.decoration;
          return decoration is BoxDecoration &&
              decoration.color == SeedColors.light.bgBrandSolid;
        }),
      );
      expect(dotFinder, findsOneWidget);
      final Rect dotRect = tester.getRect(dotFinder);
      expect(dotRect.left - labelRect.right, closeTo(6, 0.001));
      expect(dotRect.center.dy, closeTo(labelRect.center.dy, 0.5));
    });

    testWidgets('scrolls horizontally and keeps selected tab visible',
        (WidgetTester tester) async {
      final ScrollController controller = ScrollController();
      addTearDown(controller.dispose);
      final List<SeedTab> manyTabs = <SeedTab>[
        for (int index = 1; index <= 12; index++)
          SeedTab(value: '$index', label: 'Tab $index'),
      ];
      await tester.pumpWidget(
        _host(
          _chipTabs(
            defaultValue: '12',
            tabs: manyTabs,
            scrollController: controller,
          ),
          width: 220,
        ),
      );
      await tester.pumpAndSettle();
      expect(controller.offset, greaterThan(0));
      expect(controller.offset,
          lessThanOrEqualTo(controller.position.maxScrollExtent));
      final Rect lastRect = tester.getRect(find.text('Tab 12'));
      expect(lastRect.right, lessThanOrEqualTo(220 - 16 + 0.5));
      expect(lastRect.left, greaterThanOrEqualTo(16 - 0.5));
      final double scrolledOffset = controller.offset;
      controller.jumpTo(0);
      await tester.pump();
      await tester.tap(find.text('Tab 1'));
      await tester.pumpAndSettle();
      expect(controller.offset, lessThan(scrolledOffset));
      final Rect firstRect = tester.getRect(find.text('Tab 1'));
      expect(firstRect.left, greaterThanOrEqualTo(16 - 0.5));
    });

    testWidgets('supports dark theme tokens', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          _chipTabs(
            chipVariant: SeedTabsChipVariant.neutralOutline,
          ),
          theme: SeedTheme.dark(),
        ),
      );
      await tester.pumpAndSettle();
      expect(_surfaceAt(tester, 0).backgroundColor,
          SeedColors.dark.bgNeutralSolid);
      expect(_surfaceAt(tester, 0).pressedBackgroundColor,
          SeedColors.dark.bgNeutralSolidPressed);
      expect((_surfaceAt(tester, 1).border! as Border).top.color,
          SeedColors.dark.strokeNeutralWeak);
      expect(
        tester.widget<Text>(find.text('One')).style?.color,
        SeedColors.dark.fgOnNeutralSolid,
      );
      expect(
        tester.widget<Text>(find.text('Two')).style?.color,
        SeedColors.dark.fgNeutral,
      );
    });

    testWidgets('chip hover uses the pressed background unless disabled',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(_chipTabs()));
      await tester.pumpAndSettle();
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(
        tester.getCenter(find.byType(SeedPressSurface).at(1)),
      );
      await tester.pumpAndSettle();
      expect(
        _surfaceAt(tester, 1).backgroundColor,
        SeedColors.light.bgNeutralWeakAlphaPressed,
      );
      expect(
        _chipAnimatedColor(tester, 1),
        SeedColors.light.bgNeutralWeakAlphaPressed,
      );
      await mouse.moveTo(
        tester.getCenter(find.byType(SeedPressSurface).first),
      );
      await tester.pumpAndSettle();
      expect(
        _surfaceAt(tester, 0).backgroundColor,
        SeedColors.light.bgNeutralSolidPressed,
      );
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(
        _surfaceAt(tester, 0).backgroundColor,
        SeedColors.light.bgNeutralSolid,
      );
      await tester.pumpWidget(
        _host(
          _chipTabs(
            tabs: const <SeedTab>[
              SeedTab(value: '1', label: 'One'),
              SeedTab(value: '2', label: 'Two', disabled: true),
              SeedTab(value: '3', label: 'Three'),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await mouse.moveTo(
        tester.getCenter(find.byType(SeedPressSurface).at(1)),
      );
      await tester.pumpAndSettle();
      expect(
        _surfaceAt(tester, 1).backgroundColor,
        SeedColors.light.bgNeutralWeakAlpha,
      );
    });

    testWidgets('validates chip size combinations',
        (WidgetTester tester) async {
      expect(
        () => SeedTabs(
          variant: SeedTabsVariant.chip,
          size: SeedTabsSize.small,
          children: const <Widget>[],
        ),
        throwsAssertionError,
      );
    });
  });

  testWidgets('standalone SeedTab supports selected state and taps',
      (WidgetTester tester) async {
    int taps = 0;
    await tester.pumpWidget(
      _host(
        Center(
          child: SeedTab(
            value: 'standalone',
            label: 'Standalone',
            selected: true,
            onTap: () => taps++,
          ),
        ),
      ),
    );
    expect(find.text('Standalone'), findsOneWidget);
    expect(_surfaceAt(tester, 0).isButton, isTrue);
    await tester.tap(find.text('Standalone'));
    await tester.pump();
    expect(taps, 1);
    final Semantics semantics = _tabSemantics(tester, 'Standalone');
    expect(semantics.properties.selected, isTrue);
  });
}
