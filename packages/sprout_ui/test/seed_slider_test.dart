import 'dart:ui' show PointerDeviceKind, SemanticsValidationResult;

import 'package:flutter/services.dart'
    show LogicalKeyboardKey, MethodCall, SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

const ValueKey<String> _trackKey = ValueKey<String>('seed_slider_track');
const ValueKey<String> _rangeKey = ValueKey<String>('seed_slider_range');

ValueKey<String> _thumbKey(int index) =>
    ValueKey<String>('seed_slider_thumb_$index');
ValueKey<String> _thumbScaleKey(int index) =>
    ValueKey<String>('seed_slider_thumb_scale_$index');
ValueKey<String> _indicatorKey(int index) =>
    ValueKey<String>('seed_slider_value_indicator_$index');
ValueKey<String> _tickKey(int index) =>
    ValueKey<String>('seed_slider_tick_$index');
ValueKey<String> _markerKey(int index) =>
    ValueKey<String>('seed_slider_marker_$index');

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
  double width = 300,
  TextDirection? textDirection,
}) {
  Widget content = SizedBox(width: width, child: child);
  if (textDirection != null) {
    content = Directionality(textDirection: textDirection, child: content);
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

BoxDecoration _decorationOf(WidgetTester tester, Finder finder) {
  return tester.widget<Container>(finder).decoration! as BoxDecoration;
}

Color _trackColor(WidgetTester tester) {
  return _decorationOf(tester, find.byKey(_trackKey)).color!;
}

Color _rangeColor(WidgetTester tester) {
  return _decorationOf(tester, find.byKey(_rangeKey)).color!;
}

Color _thumbColor(WidgetTester tester, int index) {
  return _decorationOf(tester, find.byKey(_thumbKey(index))).color!;
}

double _thumbScale(WidgetTester tester, int index) {
  return tester.widget<AnimatedScale>(find.byKey(_thumbScaleKey(index))).scale;
}

double _indicatorOpacity(WidgetTester tester, int index) {
  final Finder finder = find
      .ancestor(
        of: find.byKey(_indicatorKey(index)),
        matching: find.byType(Opacity),
      )
      .first;
  return tester.widget<Opacity>(finder).opacity;
}

Rect _rootRect(WidgetTester tester) {
  return tester.getRect(find.byType(SeedSlider));
}

Offset _tapPosition(WidgetTester tester, double localX) {
  final Rect root = _rootRect(tester);
  return Offset(root.left + localX, root.top + 13);
}

double _thumbCenterX(WidgetTester tester, int index) {
  final Rect root = _rootRect(tester);
  return tester.getCenter(find.byKey(_thumbKey(index))).dx - root.left;
}

Semantics _sliderSemantics(WidgetTester tester, {int index = 0}) {
  final List<Semantics> items = tester
      .widgetList<Semantics>(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics && widget.properties.slider == true,
        ),
      )
      .toList();
  return items[index];
}

Iterable<CustomPaint> _focusRingPaints(WidgetTester tester) {
  return tester
      .widgetList<CustomPaint>(
    find.descendant(
      of: find.byType(SeedSlider),
      matching: find.byType(CustomPaint),
    ),
  )
      .where((CustomPaint paint) {
    final CustomPainter? painter = paint.foregroundPainter;
    return painter != null &&
        painter.runtimeType
            .toString()
            .contains('SeedSliderThumbFocusRingPainter');
  });
}

Future<void> _sendShiftArrowRight(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pump();
}

void main() {
  group('SeedSlider layout and source metrics', () {
    testWidgets('renders midpoint default, source colors and geometry',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedSlider(min: 0, max: 100)),
      );
      final SeedColors colors = SeedColors.light;
      final Rect root = _rootRect(tester);
      expect(root.size, const Size(300, 26));
      expect(
        tester.getSize(find.byKey(_trackKey)),
        const Size(300, 4),
      );
      expect(
        _decorationOf(tester, find.byKey(_trackKey)).borderRadius,
        BorderRadius.circular(9999),
      );
      expect(_trackColor(tester), colors.palette.gray400);
      expect(_rangeColor(tester), colors.fgNeutral);
      expect(
        _decorationOf(tester, find.byKey(_rangeKey)).borderRadius,
        BorderRadius.circular(9999),
      );
      final Rect rangeRect = tester.getRect(find.byKey(_rangeKey));
      expect(rangeRect.left - root.left, closeTo(0, 0.000001));
      expect(rangeRect.width, closeTo(150, 0.000001));
      expect(rangeRect.height, 4);
      expect(
        tester.getSize(find.byKey(_thumbKey(0))),
        const Size(20, 20),
      );
      expect(
        _decorationOf(tester, find.byKey(_thumbKey(0))).shape,
        BoxShape.circle,
      );
      expect(_thumbColor(tester, 0), colors.bgNeutralSolid);
      expect(_thumbCenterX(tester, 0), closeTo(150, 0.000001));
      expect(_thumbScale(tester, 0), 1);
      expect(find.byKey(_indicatorKey(0)), findsOneWidget);
      expect(_indicatorOpacity(tester, 0), 0);
      expect(_sliderSemantics(tester).properties.value, '50');
    });

    testWidgets('ticks and markers use source styles and placement',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSlider(
            min: 0,
            max: 100,
            defaultValues: <double>[50],
            ticks: <double>[20, 40, 60, 80],
            markers: <SeedSliderMarker>[
              SeedSliderMarker(0, label: '0°C'),
              SeedSliderMarker(50, label: '50°C'),
              SeedSliderMarker(100, label: '100°C'),
            ],
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      final Rect root = _rootRect(tester);
      expect(root.height, 46);
      expect(find.byKey(_tickKey(0)), findsOneWidget);
      expect(find.byKey(_tickKey(3)), findsOneWidget);
      expect(tester.getSize(find.byKey(_tickKey(0))), const Size(1, 4));
      final ColoredBox tickBox = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byKey(_tickKey(0)),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(tickBox.color, colors.fgOnNeutralSolid);
      final Rect tick0Rect = tester.getRect(find.byKey(_tickKey(0)));
      expect(tick0Rect.center.dx - root.left, closeTo(66, 0.000001));

      final Text marker0 = tester.widget<Text>(find.byKey(_markerKey(0)));
      expect(marker0.data, '0°C');
      expect(marker0.style?.fontSize, 13);
      expect(marker0.style?.height, closeTo(18 / 13, 0.000001));
      expect(marker0.style?.fontWeight, FontWeight.w400);
      expect(marker0.style?.color, colors.fgNeutralMuted);
      final Rect marker0Rect = tester.getRect(find.byKey(_markerKey(0)));
      final Rect marker1Rect = tester.getRect(find.byKey(_markerKey(1)));
      final Rect marker2Rect = tester.getRect(find.byKey(_markerKey(2)));
      expect(marker0Rect.left - root.left, closeTo(0, 0.000001));
      expect(
        marker1Rect.center.dx - root.left,
        closeTo(150, 0.000001),
      );
      expect(marker2Rect.right - root.left, closeTo(300, 0.000001));

      await tester.pumpWidget(
        _host(
          const SeedSlider(
            min: 0,
            max: 100,
            defaultValues: <double>[50],
            ticks: <double>[20],
            tickWeight: SeedSliderTickWeight.thick,
          ),
        ),
      );
      expect(tester.getSize(find.byKey(_tickKey(0))), const Size(4, 4));
    });

    testWidgets('disabled slider uses disabled tokens and blocks input',
        (WidgetTester tester) async {
      final List<List<double>> changes = <List<double>>[];
      final List<List<double>> commits = <List<double>>[];
      await tester.pumpWidget(
        _host(
          SeedSlider(
            min: 0,
            max: 100,
            defaultValues: const <double>[50],
            disabled: true,
            markers: const <SeedSliderMarker>[
              SeedSliderMarker(50, label: 'Mid'),
            ],
            onValuesChange: changes.add,
            onValuesCommit: commits.add,
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(_trackColor(tester), colors.bgDisabled);
      expect(_rangeColor(tester), colors.fgDisabled);
      expect(_thumbColor(tester, 0), colors.fgDisabled);
      final Text marker = tester.widget<Text>(find.byKey(_markerKey(0)));
      expect(marker.style?.color, colors.fgDisabled);
      await tester.tapAt(_tapPosition(tester, 200));
      await tester.pump();
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byKey(_thumbKey(0))),
      );
      await gesture.moveBy(const Offset(30, 0));
      await gesture.up();
      await tester.pump();
      expect(changes, isEmpty);
      expect(commits, isEmpty);
      final Semantics semantics = _sliderSemantics(tester);
      expect(semantics.properties.enabled, isFalse);
      expect(semantics.properties.onIncrease, isNull);
      expect(semantics.properties.onDecrease, isNull);
    });

    testWidgets('dark theme resolves source tokens',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSlider(
            min: 0,
            max: 100,
            defaultValues: <double>[50],
            markers: <SeedSliderMarker>[
              SeedSliderMarker(50, label: 'Mid'),
            ],
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedColors colors = SeedColors.dark;
      expect(_trackColor(tester), colors.palette.gray400);
      expect(_rangeColor(tester), colors.fgNeutral);
      expect(_thumbColor(tester, 0), colors.bgNeutralSolid);
      expect(
        tester.widget<Text>(find.byKey(_markerKey(0))).style?.color,
        colors.fgNeutralMuted,
      );
    });

    testWidgets('reduced motion sets movement and scale durations to zero',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSlider(min: 0, max: 100, defaultValues: <double>[50]),
          disableAnimations: true,
        ),
      );
      expect(
        tester.widget<AnimatedScale>(find.byKey(_thumbScaleKey(0))).duration,
        Duration.zero,
      );
      final AnimatedPositioned rangePositioned =
          tester.widget<AnimatedPositioned>(
        find.ancestor(
          of: find.byKey(_rangeKey),
          matching: find.byType(AnimatedPositioned),
        ),
      );
      expect(rangePositioned.duration, Duration.zero);

      await tester.pumpWidget(
        _host(
          const SeedSlider(min: 0, max: 100, defaultValues: <double>[50]),
        ),
      );
      expect(
        tester.widget<AnimatedScale>(find.byKey(_thumbScaleKey(0))).duration,
        SeedMotion.d3,
      );
      final AnimatedPositioned animatedRange =
          tester.widget<AnimatedPositioned>(
        find.ancestor(
          of: find.byKey(_rangeKey),
          matching: find.byType(AnimatedPositioned),
        ),
      );
      expect(animatedRange.duration, SeedMotion.d3);
    });
  });

  group('SeedSlider value state and pointer interaction', () {
    testWidgets(
        'track tap jump updates uncontrolled value, snaps step and commits',
        (WidgetTester tester) async {
      final List<String?> haptics = _recordHaptics(tester);
      final List<List<double>> changes = <List<double>>[];
      final List<List<double>> commits = <List<double>>[];
      await tester.pumpWidget(
        _host(
          SeedSlider(
            min: 0,
            max: 100,
            step: 10,
            defaultValues: const <double>[20],
            onValuesChange: changes.add,
            onValuesCommit: commits.add,
          ),
        ),
      );
      await tester.tapAt(_tapPosition(tester, 141));
      await tester.pumpAndSettle();
      expect(changes, <List<double>>[
        <double>[50],
      ]);
      expect(commits, <List<double>>[
        <double>[50],
      ]);
      expect(haptics, <String?>['HapticFeedbackType.selectionClick']);
      expect(_sliderSemantics(tester).properties.value, '50');
      expect(_thumbCenterX(tester, 0), closeTo(150, 0.000001));
      expect(
          tester.getRect(find.byKey(_rangeKey)).width, closeTo(150, 0.000001));
    });

    testWidgets('allowedValues snaps taps and moves keyboard through list',
        (WidgetTester tester) async {
      final List<List<double>> changes = <List<double>>[];
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          SeedSlider(
            min: 0,
            max: 100,
            allowedValues: const <double>[0, 10, 50, 100],
            defaultValues: const <double>[0],
            onValuesChange: changes.add,
            focusNode: focusNode,
          ),
        ),
      );
      await tester.tapAt(_tapPosition(tester, 183));
      await tester.pumpAndSettle();
      expect(changes.last, <double>[50]);

      await tester.pumpWidget(
        _host(
          SeedSlider(
            key: const ValueKey<String>('allowed_keyboard'),
            min: 0,
            max: 100,
            allowedValues: const <double>[0, 10, 50, 100],
            defaultValues: const <double>[0],
            onValuesChange: changes.add,
            focusNode: focusNode,
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(changes.last, <double>[10]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(changes.last, <double>[50]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(changes.last, <double>[100]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(changes.last, <double>[100]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(changes.last, <double>[50]);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(changes.last, <double>[0]);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(changes.last, <double>[100]);
    });

    testWidgets('controlled values wait for parent rebuild',
        (WidgetTester tester) async {
      List<double> values = <double>[30];
      final List<List<double>> changes = <List<double>>[];
      final List<List<double>> commits = <List<double>>[];
      late StateSetter setHostState;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              setHostState = setState;
              return SeedSlider(
                min: 0,
                max: 100,
                values: values,
                onValuesChange: (List<double> next) {
                  changes.add(next);
                  values = next;
                },
                onValuesCommit: commits.add,
              );
            },
          ),
        ),
      );
      await tester.tapAt(_tapPosition(tester, 210));
      await tester.pump();
      expect(changes, <List<double>>[
        <double>[70],
      ]);
      expect(commits, <List<double>>[
        <double>[70],
      ]);
      expect(_sliderSemantics(tester).properties.value, '30');
      expect(_thumbCenterX(tester, 0), closeTo(94, 0.000001));
      setHostState(() {});
      await tester.pumpAndSettle();
      expect(_sliderSemantics(tester).properties.value, '70');
      expect(_thumbCenterX(tester, 0), closeTo(206, 0.000001));
    });

    testWidgets(
        'dragging thumb scales, moves continuously, shows indicator and commits once',
        (WidgetTester tester) async {
      final List<List<double>> changes = <List<double>>[];
      final List<List<double>> commits = <List<double>>[];
      await tester.pumpWidget(
        _host(
          SeedSlider(
            min: 0,
            max: 100,
            defaultValues: const <double>[50],
            onValuesChange: changes.add,
            onValuesCommit: commits.add,
          ),
        ),
      );
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byKey(_thumbKey(0))),
      );
      await tester.pump();
      expect(_thumbScale(tester, 0), 1.2);
      final AnimatedPositioned rangePositioned =
          tester.widget<AnimatedPositioned>(
        find.ancestor(
          of: find.byKey(_rangeKey),
          matching: find.byType(AnimatedPositioned),
        ),
      );
      expect(rangePositioned.duration, Duration.zero);
      await tester.pumpAndSettle();
      expect(_indicatorOpacity(tester, 0), 1);

      await gesture.moveBy(const Offset(60, 0));
      await tester.pump();
      expect(changes, <List<double>>[
        <double>[70],
      ]);
      expect(commits, isEmpty);
      expect(
          tester.getRect(find.byKey(_rangeKey)).width, closeTo(210, 0.000001));

      await gesture.moveBy(const Offset(120, 0));
      await tester.pump();
      expect(changes.last, <double>[100]);
      expect(commits, isEmpty);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(commits, <List<double>>[
        <double>[100],
      ]);
      expect(_thumbScale(tester, 0), 1);
      expect(_indicatorOpacity(tester, 0), 0);
    });

    testWidgets('track drag starts after source delay and commits on release',
        (WidgetTester tester) async {
      final List<List<double>> changes = <List<double>>[];
      final List<List<double>> commits = <List<double>>[];
      await tester.pumpWidget(
        _host(
          SeedSlider(
            min: 0,
            max: 100,
            defaultValues: const <double>[0],
            dragStartDelayInMilliseconds: 150,
            onValuesChange: changes.add,
            onValuesCommit: commits.add,
          ),
        ),
      );
      final Offset start = _tapPosition(tester, 150);
      final TestGesture gesture = await tester.startGesture(start);
      await tester.pump(const Duration(milliseconds: 100));
      expect(changes, isEmpty);
      expect(commits, isEmpty);
      await tester.pump(const Duration(milliseconds: 60));
      expect(changes, <List<double>>[
        <double>[50],
      ]);
      expect(commits, isEmpty);
      expect(_thumbScale(tester, 0), 1.2);
      await gesture.moveBy(const Offset(30, 0));
      await tester.pump();
      expect(changes.last, <double>[60]);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(commits, <List<double>>[
        <double>[60],
      ]);
      expect(_thumbScale(tester, 0), 1);
    });

    testWidgets(
        'range has two thumbs, closest thumb updates and blocks crossing',
        (WidgetTester tester) async {
      final List<List<double>> changes = <List<double>>[];
      final List<List<double>> commits = <List<double>>[];
      await tester.pumpWidget(
        _host(
          SeedSlider(
            min: 0,
            max: 100,
            defaultValues: const <double>[20, 80],
            getSemanticLabel: (int index) => index == 0 ? 'Minimum' : 'Maximum',
            onValuesChange: changes.add,
            onValuesCommit: commits.add,
          ),
        ),
      );
      expect(find.byKey(_thumbKey(0)), findsOneWidget);
      expect(find.byKey(_thumbKey(1)), findsOneWidget);
      expect(_sliderSemantics(tester, index: 0).properties.label, 'Minimum');
      expect(_sliderSemantics(tester, index: 1).properties.label, 'Maximum');
      expect(_sliderSemantics(tester, index: 0).properties.value, '20');
      expect(_sliderSemantics(tester, index: 1).properties.value, '80');
      expect(_thumbCenterX(tester, 0), closeTo(66, 0.000001));
      expect(_thumbCenterX(tester, 1), closeTo(234, 0.000001));
      final Rect rangeRect = tester.getRect(find.byKey(_rangeKey));
      final Rect root = _rootRect(tester);
      expect(rangeRect.left - root.left, closeTo(60, 0.000001));
      expect(rangeRect.width, closeTo(180, 0.000001));

      await tester.tapAt(_tapPosition(tester, 255));
      await tester.pumpAndSettle();
      expect(changes, <List<double>>[
        <double>[20, 85],
      ]);
      expect(commits, <List<double>>[
        <double>[20, 85],
      ]);

      await tester.pumpWidget(
        _host(
          SeedSlider(
            key: const ValueKey<String>('range_min_steps'),
            min: 0,
            max: 100,
            defaultValues: const <double>[10, 50],
            minStepsBetweenThumbs: 40,
            onValuesChange: changes.add,
            onValuesCommit: commits.add,
          ),
        ),
      );
      final int changeCount = changes.length;
      final int commitCount = commits.length;
      await tester.tapAt(_tapPosition(tester, 90));
      await tester.pumpAndSettle();
      expect(changes.length, changeCount);
      expect(commits.length, commitCount);
    });

    testWidgets('rtl mirrors pointer mapping, positions and arrow direction',
        (WidgetTester tester) async {
      final List<List<double>> changes = <List<double>>[];
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          SeedSlider(
            min: 0,
            max: 100,
            defaultValues: const <double>[20],
            onValuesChange: changes.add,
            focusNode: focusNode,
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      final Rect root = _rootRect(tester);
      expect(_thumbCenterX(tester, 0), closeTo(234, 0.000001));
      await tester.tapAt(
        Offset(root.left + 30, root.top + 13),
      );
      await tester.pumpAndSettle();
      expect(changes.last, <double>[90]);
      expect(_thumbCenterX(tester, 0), closeTo(38, 0.000001));

      await tester.pumpWidget(
        _host(
          SeedSlider(
            key: const ValueKey<String>('rtl_keyboard'),
            min: 0,
            max: 100,
            defaultValues: const <double>[20],
            onValuesChange: changes.add,
            focusNode: focusNode,
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(changes.last, <double>[19]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(changes.last, <double>[20]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(changes.last, <double>[19]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(changes.last, <double>[20]);
    });

    testWidgets('defaults to exact midpoint without step rounding',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedSlider(min: 0, max: 5)),
      );
      expect(_sliderSemantics(tester).properties.value, '2.5');
      expect(_thumbCenterX(tester, 0), closeTo(150, 0.000001));
    });
  });

  group('SeedSlider keyboard, focus and semantics', () {
    testWidgets('keyboard step, jump, page, home and end adjust and commit',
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
      final List<List<double>> changes = <List<double>>[];
      final List<List<double>> commits = <List<double>>[];
      await tester.pumpWidget(
        _host(
          SeedSlider(
            min: 0,
            max: 100,
            defaultValues: const <double>[50],
            valueIndicatorTrigger: SeedSliderValueIndicatorTrigger.active,
            onValuesChange: changes.add,
            onValuesCommit: commits.add,
            focusNode: focusNode,
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(_focusRingPaints(tester), isNotEmpty);
      expect(_indicatorOpacity(tester, 0), 1);
      expect(_sliderSemantics(tester).properties.focused, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(changes.last, <double>[51]);
      expect(commits.last, <double>[51]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(changes.last, <double>[52]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(changes.last, <double>[51]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(changes.last, <double>[50]);
      await _sendShiftArrowRight(tester);
      expect(changes.last, <double>[60]);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pump();
      expect(changes.last, <double>[50]);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
      await tester.pump();
      expect(changes.last, <double>[60]);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(changes.last, <double>[0]);
      expect(commits.last, <double>[0]);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(changes.last, <double>[100]);
      expect(commits.last, <double>[100]);

      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(_focusRingPaints(tester), isEmpty);
      expect(_indicatorOpacity(tester, 0), 0);
    });

    testWidgets('range keyboard labels and focus nodes work independently',
        (WidgetTester tester) async {
      final FocusNode minNode = FocusNode();
      final FocusNode maxNode = FocusNode();
      addTearDown(minNode.dispose);
      addTearDown(maxNode.dispose);
      final List<List<double>> changes = <List<double>>[];
      await tester.pumpWidget(
        _host(
          SeedSlider(
            min: 0,
            max: 100,
            defaultValues: const <double>[20, 80],
            focusNodes: <FocusNode>[minNode, maxNode],
            getSemanticLabel: (int index) => index == 0 ? 'Minimum' : 'Maximum',
            onValuesChange: changes.add,
          ),
        ),
      );
      maxNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(changes.last, <double>[20, 81]);
      minNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(changes.last, <double>[19, 81]);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(changes.last, <double>[19, 100]);
    });

    testWidgets(
        'readOnly stays focusable but blocks pointer and keyboard changes',
        (WidgetTester tester) async {
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final List<List<double>> changes = <List<double>>[];
      await tester.pumpWidget(
        _host(
          SeedSlider(
            min: 0,
            max: 100,
            defaultValues: const <double>[50],
            readOnly: true,
            onValuesChange: changes.add,
            focusNode: focusNode,
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.tapAt(_tapPosition(tester, 200));
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byKey(_thumbKey(0))),
      );
      await gesture.moveBy(const Offset(40, 0));
      await gesture.up();
      await tester.pump();
      expect(changes, isEmpty);
      final Semantics semantics = _sliderSemantics(tester);
      expect(semantics.properties.readOnly, isTrue);
      expect(semantics.properties.focused, isTrue);
      expect(semantics.properties.onIncrease, isNull);
      expect(semantics.properties.onDecrease, isNull);
    });

    testWidgets(
        'semantics expose labels, formatted values, validation and actions',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final List<List<double>> changes = <List<double>>[];
      await tester.pumpWidget(
        _host(
          SeedSlider(
            min: 0,
            max: 100,
            defaultValues: const <double>[25],
            invalid: true,
            semanticLabel: 'Volume',
            semanticHint: 'Adjust volume',
            getSemanticLabel: (int index) => 'Volume',
            getSemanticValueText: (double value) => '${value.round()}%',
            onValuesChange: changes.add,
          ),
        ),
      );
      Semantics semantics = _sliderSemantics(tester);
      expect(semantics.properties.slider, isTrue);
      expect(semantics.properties.label, 'Volume');
      expect(semantics.properties.hint, 'Adjust volume');
      expect(semantics.properties.value, '25%');
      expect(semantics.properties.increasedValue, '26%');
      expect(semantics.properties.decreasedValue, '24%');
      expect(semantics.properties.enabled, isTrue);
      expect(semantics.properties.onIncrease, isNotNull);
      expect(semantics.properties.onDecrease, isNotNull);
      expect(
        semantics.properties.validationResult,
        SemanticsValidationResult.invalid,
      );
      semantics.properties.onIncrease!();
      await tester.pump();
      expect(changes.last, <double>[26]);
      semantics = _sliderSemantics(tester);
      expect(semantics.properties.value, '26%');
      semantics.properties.onDecrease!();
      await tester.pump();
      expect(changes.last, <double>[25]);

      await tester.pumpWidget(
        _host(
          SeedSlider(
            key: const ValueKey<String>('semantics_disabled'),
            min: 0,
            max: 100,
            defaultValues: const <double>[50],
            disabled: true,
            semanticLabel: 'Disabled value',
          ),
        ),
      );
      final Semantics disabled = _sliderSemantics(tester);
      expect(disabled.properties.label, 'Disabled value');
      expect(disabled.properties.value, '50');
      expect(disabled.properties.enabled, isFalse);
      expect(disabled.properties.onIncrease, isNull);
      expect(disabled.properties.onDecrease, isNull);
      handle.dispose();
    });
  });

  group('SeedSlider value indicator and customization', () {
    testWidgets('hover and active trigger modes control indicator visibility',
        (WidgetTester tester) async {
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await tester.pumpWidget(
        _host(
          const SeedSlider(
            min: 0,
            max: 100,
            defaultValues: <double>[50],
            valueIndicatorTrigger: SeedSliderValueIndicatorTrigger.active,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final Offset thumbCenter = tester.getCenter(find.byKey(_thumbKey(0)));
      await mouse.moveTo(thumbCenter);
      await tester.pumpAndSettle();
      expect(_indicatorOpacity(tester, 0), 0);

      final TestGesture touch = await tester.startGesture(thumbCenter);
      await tester.pumpAndSettle();
      expect(_indicatorOpacity(tester, 0), 1);
      await touch.up();
      await tester.pumpAndSettle();
      expect(_indicatorOpacity(tester, 0), 0);
      await mouse.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _host(
          const SeedSlider(
            key: ValueKey<String>('hover_indicator'),
            min: 0,
            max: 100,
            defaultValues: <double>[50],
            valueIndicatorTrigger: SeedSliderValueIndicatorTrigger.hover,
          ),
        ),
      );
      await mouse.moveTo(thumbCenter);
      await tester.pumpAndSettle();
      expect(_indicatorOpacity(tester, 0), 1);
      await mouse.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      expect(_indicatorOpacity(tester, 0), 0);

      await tester.pumpWidget(
        _host(
          const SeedSlider(
            key: ValueKey<String>('auto_indicator'),
            min: 0,
            max: 100,
            defaultValues: <double>[50],
          ),
        ),
      );
      await mouse.moveTo(thumbCenter);
      await tester.pumpAndSettle();
      expect(_indicatorOpacity(tester, 0), 1);
    });

    testWidgets(
        'indicator clamps within bounds and supports custom label or hiding',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSlider(
            min: 0,
            max: 100,
            defaultValues: <double>[0],
          ),
        ),
      );
      Rect root = _rootRect(tester);
      Rect bubble = tester.getRect(find.byKey(_indicatorKey(0)));
      expect(bubble.left, greaterThanOrEqualTo(root.left - 0.001));
      expect(bubble.right, lessThanOrEqualTo(root.right + 0.001));

      await tester.pumpWidget(
        _host(
          const SeedSlider(
            key: ValueKey<String>('indicator_end'),
            min: 0,
            max: 100,
            defaultValues: <double>[100],
          ),
        ),
      );
      root = _rootRect(tester);
      bubble = tester.getRect(find.byKey(_indicatorKey(0)));
      expect(bubble.left, greaterThanOrEqualTo(root.left - 0.001));
      expect(bubble.right, lessThanOrEqualTo(root.right + 0.001));

      await tester.pumpWidget(
        _host(
          SeedSlider(
            key: const ValueKey<String>('indicator_custom'),
            min: 0,
            max: 1000,
            defaultValues: const <double>[200],
            getValueIndicatorLabel: (double value, int index) =>
                Text('Thumb $index: ${value.round()}'),
          ),
        ),
      );
      expect(
        find.descendant(
          of: find.byKey(_indicatorKey(0)),
          matching: find.text('Thumb 0: 200'),
        ),
        findsOneWidget,
      );

      await tester.pumpWidget(
        _host(
          const SeedSlider(
            key: ValueKey<String>('indicator_hidden'),
            min: 0,
            max: 100,
            defaultValues: <double>[50],
            hideValueIndicator: true,
          ),
        ),
      );
      expect(find.byKey(_indicatorKey(0)), findsNothing);
    });

    testWidgets(
        'hideRange removes the active range while keeping track and thumb',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedSlider(
            min: 0,
            max: 100,
            defaultValues: <double>[60],
            hideRange: true,
          ),
        ),
      );
      expect(find.byKey(_trackKey), findsOneWidget);
      expect(find.byKey(_rangeKey), findsNothing);
      expect(find.byKey(_thumbKey(0)), findsOneWidget);
      expect(_thumbCenterX(tester, 0), closeTo(178, 0.000001));
    });
  });
}
