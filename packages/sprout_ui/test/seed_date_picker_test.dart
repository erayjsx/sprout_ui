import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

final DateTime _today = DateTime(2026, 7, 30);

DateTime _d(int year, int month, int day) => DateTime(year, month, day);

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
  double width = 358,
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
              child: SizedBox(width: width, child: child),
            ),
          ),
        );
      },
    ),
  );
}

Finder _cell(DateTime date) {
  return find.byKey(
    ValueKey<String>('seed-date-picker-cell-${seedDateKey(date)}'),
  );
}

Finder _allCells() {
  return find.byWidgetPredicate((Widget widget) {
    final Key? key = widget.key;
    return key is ValueKey<String> &&
        key.value.startsWith('seed-date-picker-cell-');
  });
}

Finder _surfaceWithLabel(String label) {
  return find.byWidgetPredicate(
    (Widget widget) =>
        widget is SeedPressSurface && widget.semanticLabel == label,
  );
}

SeedPressSurface _surfaceOfLabel(WidgetTester tester, String label) {
  return tester.widget<SeedPressSurface>(_surfaceWithLabel(label).first);
}

BoxDecoration _cellVisualDecoration(WidgetTester tester, DateTime date) {
  final Iterable<AnimatedContainer> containers = tester
      .widgetList<AnimatedContainer>(
    find.descendant(
      of: _cell(date),
      matching: find.byType(AnimatedContainer),
    ),
  )
      .where((AnimatedContainer container) {
    final Decoration? decoration = container.decoration;
    return decoration is BoxDecoration && decoration.shape == BoxShape.circle;
  });
  return containers.first.decoration! as BoxDecoration;
}

Text _dayText(WidgetTester tester, DateTime date) {
  return tester.widget<Text>(
    find
        .descendant(
          of: _cell(date),
          matching: find.byType(Text),
        )
        .first,
  );
}

void main() {
  group('SeedDatePicker', () {
    testWidgets('renders source-backed month calendar and tokens',
        (WidgetTester tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            today: _today,
            defaultValue: _d(2026, 7, 15),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final SeedColors colors = SeedColors.light;
      expect(find.text('2026년 7월'), findsOneWidget);
      expect(find.text('일'), findsOneWidget);
      expect(find.text('월'), findsOneWidget);
      expect(find.text('화'), findsOneWidget);
      expect(find.text('수'), findsOneWidget);
      expect(find.text('목'), findsOneWidget);
      expect(find.text('금'), findsOneWidget);
      expect(find.text('토'), findsOneWidget);
      expect(_allCells(), findsNWidgets(31));
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is ColoredBox && widget.color == colors.bgLayerFloating,
        ),
        findsOneWidget,
      );
      final Text header = tester.widget<Text>(find.text('2026년 7월'));
      expect(header.style?.fontSize, 16);
      expect(header.style?.height, closeTo(22 / 16, 0.000001));
      expect(header.style?.fontWeight, FontWeight.w700);
      expect(header.style?.color, colors.fgNeutral);
      final Text weekday = tester.widget<Text>(find.text('일'));
      expect(weekday.style?.fontSize, 14);
      expect(weekday.style?.height, closeTo(19 / 14, 0.000001));
      expect(weekday.style?.fontWeight, FontWeight.w500);
      expect(weekday.style?.color, colors.fgNeutralSubtle);
      final Text selectedText = _dayText(tester, _d(2026, 7, 15));
      expect(selectedText.style?.fontSize, 16);
      expect(selectedText.style?.height, closeTo(22 / 16, 0.000001));
      expect(selectedText.style?.fontWeight, FontWeight.w500);
      expect(selectedText.style?.color, colors.fgOnNeutralSolid);
      expect(
        _cellVisualDecoration(tester, _d(2026, 7, 15)).color,
        colors.bgNeutralSolid,
      );
      expect(_dayText(tester, _d(2026, 7, 30)).style?.color,
          colors.fgNeutralMuted);
      expect(
        _cellVisualDecoration(tester, _d(2026, 7, 30)).color,
        colors.bgNeutralWeak,
      );
      expect(
        _cellVisualDecoration(tester, _d(2026, 7, 16)).color,
        colors.bgTransparent,
      );
      final SeedPressSurface headerSurface =
          _surfaceOfLabel(tester, '2026년 7월');
      expect(headerSurface.isButton, isTrue);
      expect(headerSurface.onTap, isNotNull);
      expect(headerSurface.minHeight, 48);
      expect(headerSurface.padding, const EdgeInsets.symmetric(horizontal: 4));
      expect(headerSurface.borderRadius, BorderRadius.circular(8));
      final SeedPressSurface previousSurface = _surfaceOfLabel(tester, '이전 달');
      final SeedPressSurface nextSurface = _surfaceOfLabel(tester, '다음 달');
      expect(previousSurface.isButton, isTrue);
      expect(nextSurface.isButton, isTrue);
      expect(previousSurface.enabled, isTrue);
      expect(nextSurface.enabled, isTrue);
      expect(find.bySemanticsLabel('날짜 선택'), findsOneWidget);
      expect(find.bySemanticsLabel('2026년 7월 15일 수요일'), findsOneWidget);
      expect(find.bySemanticsLabel('일요일'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('supports uncontrolled and controlled single selection',
        (WidgetTester tester) async {
      DateTime? selected;
      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            today: _today,
            defaultViewDate: _d(2026, 7, 1),
            onValueChange: (DateTime date) => selected = date,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _cellVisualDecoration(tester, _d(2026, 7, 15)).color,
        SeedColors.light.bgTransparent,
      );
      await tester.tap(_cell(_d(2026, 7, 15)));
      await tester.pumpAndSettle();
      expect(selected, _d(2026, 7, 15));
      expect(_dayText(tester, _d(2026, 7, 15)).style?.color,
          SeedColors.light.fgOnNeutralSolid);
      expect(
        _cellVisualDecoration(tester, _d(2026, 7, 15)).color,
        SeedColors.light.bgNeutralSolid,
      );
      selected = null;
      await tester.tap(_cell(_d(2026, 7, 16)));
      await tester.pumpAndSettle();
      expect(selected, _d(2026, 7, 16));
      expect(_dayText(tester, _d(2026, 7, 15)).style?.color,
          SeedColors.light.fgNeutralMuted);
      expect(_dayText(tester, _d(2026, 7, 16)).style?.color,
          SeedColors.light.fgOnNeutralSolid);
      selected = null;
      await tester.tap(_cell(_d(2026, 7, 16)));
      await tester.pumpAndSettle();
      expect(selected, isNull);

      DateTime? controlledSelected;
      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            today: _today,
            value: _d(2026, 7, 10),
            onValueChange: (DateTime date) => controlledSelected = date,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _cellVisualDecoration(tester, _d(2026, 7, 10)).color,
        SeedColors.light.bgNeutralSolid,
      );
      await tester.tap(_cell(_d(2026, 7, 15)));
      await tester.pumpAndSettle();
      expect(controlledSelected, _d(2026, 7, 15));
      expect(
        _cellVisualDecoration(tester, _d(2026, 7, 10)).color,
        SeedColors.light.bgNeutralSolid,
      );
      expect(
        _cellVisualDecoration(tester, _d(2026, 7, 15)).color,
        SeedColors.light.bgTransparent,
      );
      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            today: _today,
            value: _d(2026, 7, 15),
            onValueChange: (DateTime date) => controlledSelected = date,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _cellVisualDecoration(tester, _d(2026, 7, 15)).color,
        SeedColors.light.bgNeutralSolid,
      );
    });

    testWidgets('supports keyboard focus navigation and selection',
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
      final List<DateTime> selected = <DateTime>[];
      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            today: _today,
            defaultViewDate: _d(2026, 7, 1),
            focusNode: focusNode,
            onValueChange: selected.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);
      BoxDecoration decoration = _cellVisualDecoration(tester, _d(2026, 7, 1));
      expect(decoration.border, isNotNull);
      expect((decoration.border! as Border).top.color,
          SeedColors.light.strokeFocusRing);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      decoration = _cellVisualDecoration(tester, _d(2026, 7, 2));
      expect(decoration.border, isNotNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(
        (_cellVisualDecoration(tester, _d(2026, 7, 9)).border! as Border)
            .top
            .color,
        SeedColors.light.strokeFocusRing,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(selected, <DateTime>[_d(2026, 7, 9)]);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pumpAndSettle();
      expect(find.text('2026년 8월'), findsOneWidget);
      expect(
        (_cellVisualDecoration(tester, _d(2026, 8, 9)).border! as Border)
            .top
            .color,
        SeedColors.light.strokeFocusRing,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(selected, <DateTime>[_d(2026, 7, 9), _d(2026, 8, 9)]);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pumpAndSettle();
      final DateTime augustNine = _d(2026, 8, 9);
      final DateTime weekStart = augustNine.subtract(
        Duration(days: augustNine.weekday % 7),
      );
      expect(
        (_cellVisualDecoration(tester, weekStart).border! as Border).top.color,
        SeedColors.light.strokeFocusRing,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      final DateTime weekEnd = weekStart.add(const Duration(days: 6));
      expect(
        (_cellVisualDecoration(tester, weekEnd).border! as Border).top.color,
        SeedColors.light.strokeFocusRing,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(selected.last, weekEnd);
      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(
        _cellVisualDecoration(tester, weekEnd).border,
        isNull,
      );
    });

    testWidgets('pointer selection hides focus ring until keyboard navigation',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            today: _today,
            defaultViewDate: _d(2026, 7, 1),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(_cell(_d(2026, 7, 15)));
      await tester.pumpAndSettle();
      expect(
        _cellVisualDecoration(tester, _d(2026, 7, 15)).border,
        isNull,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      final BoxDecoration decoration =
          _cellVisualDecoration(tester, _d(2026, 7, 16));
      expect(decoration.border, isNotNull);
      expect(
        (decoration.border! as Border).top.color,
        SeedColors.light.strokeFocusRing,
      );
    });

    testWidgets('respects minDate and maxDate constraints and navigation',
        (WidgetTester tester) async {
      final List<DateTime> selected = <DateTime>[];
      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            today: _today,
            defaultViewDate: _d(2026, 7, 1),
            minDate: _d(2026, 6, 10),
            maxDate: _d(2026, 8, 20),
            onValueChange: selected.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('2026년 7월'), findsOneWidget);
      await tester.tap(_surfaceWithLabel('이전 달'));
      await tester.pumpAndSettle();
      expect(find.text('2026년 6월'), findsOneWidget);
      final SeedPressSurface junePrevious = _surfaceOfLabel(tester, '이전 달');
      expect(junePrevious.enabled, isFalse);
      expect(junePrevious.onTap, isNull);
      await tester.tap(_surfaceWithLabel('이전 달'));
      await tester.pumpAndSettle();
      expect(find.text('2026년 6월'), findsOneWidget);
      final Text juneFifth = _dayText(tester, _d(2026, 6, 5));
      expect(juneFifth.style?.color, SeedColors.light.fgDisabled);
      expect(juneFifth.style?.decoration, TextDecoration.lineThrough);
      await tester.tap(_cell(_d(2026, 6, 5)), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(selected, isEmpty);
      await tester.tap(_cell(_d(2026, 6, 10)));
      await tester.pumpAndSettle();
      expect(selected, <DateTime>[_d(2026, 6, 10)]);
      await tester.tap(_surfaceWithLabel('다음 달'));
      await tester.pumpAndSettle();
      expect(find.text('2026년 7월'), findsOneWidget);
      await tester.tap(_surfaceWithLabel('다음 달'));
      await tester.pumpAndSettle();
      expect(find.text('2026년 8월'), findsOneWidget);
      final SeedPressSurface augustNext = _surfaceOfLabel(tester, '다음 달');
      expect(augustNext.enabled, isFalse);
      final Text augustTwentyFifth = _dayText(tester, _d(2026, 8, 25));
      expect(augustTwentyFifth.style?.color, SeedColors.light.fgDisabled);
      expect(augustTwentyFifth.style?.decoration, TextDecoration.lineThrough);
      await tester.tap(_cell(_d(2026, 8, 25)), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(selected, <DateTime>[_d(2026, 6, 10)]);
      await tester.tap(_cell(_d(2026, 8, 20)));
      await tester.pumpAndSettle();
      expect(selected, <DateTime>[_d(2026, 6, 10), _d(2026, 8, 20)]);
    });

    testWidgets('rejects minDate after maxDate', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            today: _today,
            minDate: _d(2026, 8, 20),
            maxDate: _d(2026, 8, 10),
          ),
        ),
      );
      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('disables specific dates and supports readOnly and disabled',
        (WidgetTester tester) async {
      final List<DateTime> selected = <DateTime>[];
      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            today: _today,
            defaultViewDate: _d(2026, 7, 1),
            disabledDates: <DateTime>[_d(2026, 7, 10)],
            dateEnabled: (DateTime date) => date.day != 13,
            onValueChange: selected.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final DateTime date in <DateTime>[
        _d(2026, 7, 10),
        _d(2026, 7, 13),
      ]) {
        final Text text = _dayText(tester, date);
        expect(text.style?.color, SeedColors.light.fgDisabled);
        expect(text.style?.decoration, TextDecoration.lineThrough);
        expect(
          tester
              .widget<SeedPressSurface>(
                find.descendant(
                  of: _cell(date),
                  matching: find.byType(SeedPressSurface),
                ),
              )
              .onTap,
          isNull,
        );
        await tester.tap(_cell(date), warnIfMissed: false);
        await tester.pumpAndSettle();
      }
      expect(selected, isEmpty);
      expect(_dayText(tester, _d(2026, 7, 11)).style?.decoration, isNull);
      await tester.tap(_cell(_d(2026, 7, 11)));
      await tester.pumpAndSettle();
      expect(selected, <DateTime>[_d(2026, 7, 11)]);

      selected.clear();
      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            key: const ValueKey<String>('read-only'),
            today: _today,
            defaultViewDate: _d(2026, 7, 1),
            readOnly: true,
            onValueChange: selected.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(_cell(_d(2026, 7, 15)), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(selected, isEmpty);
      await tester.tap(_surfaceWithLabel('다음 달'));
      await tester.pumpAndSettle();
      expect(find.text('2026년 8월'), findsOneWidget);

      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            key: const ValueKey<String>('disabled'),
            today: _today,
            defaultViewDate: _d(2026, 7, 1),
            disabled: true,
            onValueChange: selected.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_surfaceOfLabel(tester, '2026년 7월').onTap, isNull);
      expect(_surfaceOfLabel(tester, '이전 달').enabled, isFalse);
      expect(_surfaceOfLabel(tester, '다음 달').enabled, isFalse);
      expect(_dayText(tester, _d(2026, 7, 15)).style?.color,
          SeedColors.light.fgDisabled);
      expect(
        tester
            .widget<SeedPressSurface>(
              find.descendant(
                of: _cell(_d(2026, 7, 15)),
                matching: find.byType(SeedPressSurface),
              ),
            )
            .onTap,
        isNull,
      );
      await tester.tap(_cell(_d(2026, 7, 15)), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(selected, isEmpty);
    });

    testWidgets('renders range selection, bands, and read-only start',
        (WidgetTester tester) async {
      SeedDateRange? range;
      await tester.pumpWidget(
        _host(
          SeedDateRangePicker(
            today: _today,
            defaultViewDate: _d(2026, 7, 1),
            onValueChange: (SeedDateRange value) => range = value,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(_cell(_d(2026, 7, 10)));
      await tester.pumpAndSettle();
      expect(range, SeedDateRange(start: _d(2026, 7, 10)));
      expect(
        _cellVisualDecoration(tester, _d(2026, 7, 10)).color,
        SeedColors.light.bgNeutralSolid,
      );
      await tester.tap(_cell(_d(2026, 7, 13)));
      await tester.pumpAndSettle();
      expect(
        range,
        SeedDateRange(start: _d(2026, 7, 10), end: _d(2026, 7, 13)),
      );
      expect(
        _cellVisualDecoration(tester, _d(2026, 7, 10)).color,
        SeedColors.light.bgNeutralSolid,
      );
      expect(
        _cellVisualDecoration(tester, _d(2026, 7, 13)).color,
        SeedColors.light.bgNeutralSolid,
      );
      expect(
        _cellVisualDecoration(tester, _d(2026, 7, 11)).color,
        SeedColors.light.bgTransparent,
      );
      expect(_dayText(tester, _d(2026, 7, 11)).style?.color,
          SeedColors.light.fgNeutralMuted);
      expect(
        find.descendant(
          of: _cell(_d(2026, 7, 11)),
          matching: find.byWidgetPredicate(
            (Widget widget) =>
                widget is ColoredBox &&
                widget.color == SeedColors.light.bgNeutralWeak,
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _cell(_d(2026, 7, 10)),
          matching: find.byType(FractionallySizedBox),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _cell(_d(2026, 7, 13)),
          matching: find.byType(FractionallySizedBox),
        ),
        findsOneWidget,
      );
      await tester.tap(_cell(_d(2026, 7, 12)));
      await tester.pumpAndSettle();
      expect(range, SeedDateRange(start: _d(2026, 7, 12)));
      await tester.tap(_cell(_d(2026, 7, 11)));
      await tester.pumpAndSettle();
      expect(range, SeedDateRange(start: _d(2026, 7, 11)));
      await tester.tap(_cell(_d(2026, 7, 15)));
      await tester.pumpAndSettle();
      expect(
        range,
        SeedDateRange(start: _d(2026, 7, 11), end: _d(2026, 7, 15)),
      );

      range = null;
      final SemanticsHandle semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          SeedDateRangePicker(
            key: const ValueKey<String>('range-read-only'),
            today: _today,
            defaultViewDate: _d(2026, 7, 1),
            rangeStartReadOnly: true,
            defaultValue: SeedDateRange(
              start: _d(2026, 7, 7),
              end: _d(2026, 7, 9),
            ),
            onValueChange: (SeedDateRange value) => range = value,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _cellVisualDecoration(tester, _d(2026, 7, 7)).color,
        SeedColors.light.palette.gray600,
      );
      expect(
        find.byKey(
          ValueKey<String>('seed-date-picker-cell-2026-07-07'),
        ),
        findsOneWidget,
      );
      final String readOnlyLabel = tester
          .getSemantics(
            find.byKey(
              const ValueKey<String>(
                'seed-date-picker-cell-2026-07-07',
              ),
            ),
          )
          .label;
      expect(readOnlyLabel, contains('읽기 전용 시작일'));
      await tester.tap(_cell(_d(2026, 7, 5)), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(range, isNull);
      await tester.tap(_cell(_d(2026, 7, 7)), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(range, isNull);
      await tester.tap(_cell(_d(2026, 7, 12)));
      await tester.pumpAndSettle();
      expect(
        range,
        SeedDateRange(start: _d(2026, 7, 7), end: _d(2026, 7, 12)),
      );
      semantics.dispose();
      expect(
        () => SeedDateRangePicker(rangeStartReadOnly: true),
        throwsAssertionError,
      );
    });

    testWidgets('supports week, twoWeeks, and twoMonths visible ranges',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            today: _today,
            defaultViewDate: _d(2026, 7, 30),
            visibleRange: SeedDatePickerVisibleRange.week,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('2026년 8월'), findsOneWidget);
      expect(_allCells(), findsNWidgets(7));
      expect(_cell(_d(2026, 7, 26)), findsOneWidget);
      expect(_cell(_d(2026, 8, 1)), findsOneWidget);
      expect(_surfaceWithLabel('이전 주'), findsOneWidget);
      expect(_surfaceWithLabel('다음 주'), findsOneWidget);
      await tester.tap(_surfaceWithLabel('다음 주'));
      await tester.pumpAndSettle();
      expect(_allCells(), findsNWidgets(7));
      expect(_cell(_d(2026, 8, 2)), findsOneWidget);
      expect(_cell(_d(2026, 8, 8)), findsOneWidget);
      await tester.tap(_surfaceWithLabel('이전 주'));
      await tester.pumpAndSettle();
      expect(_cell(_d(2026, 7, 26)), findsOneWidget);
      final double firstWeekdayX = tester.getCenter(find.text('일')).dx;
      final double secondWeekdayX = tester.getCenter(find.text('월')).dx;
      expect(firstWeekdayX, lessThan(secondWeekdayX));

      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            key: const ValueKey<String>('two-weeks'),
            today: _today,
            defaultViewDate: _d(2026, 7, 26),
            visibleRange: SeedDatePickerVisibleRange.twoWeeks,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('2026년 7월'), findsOneWidget);
      expect(_allCells(), findsNWidgets(14));
      expect(_surfaceWithLabel('이전 2주'), findsOneWidget);
      expect(_surfaceWithLabel('다음 2주'), findsOneWidget);
      await tester.tap(_surfaceWithLabel('다음 2주'));
      await tester.pumpAndSettle();
      expect(find.text('2026년 8월'), findsOneWidget);
      expect(_cell(_d(2026, 8, 9)), findsOneWidget);
      expect(_cell(_d(2026, 8, 22)), findsOneWidget);

      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            key: const ValueKey<String>('two-months'),
            today: _today,
            defaultViewDate: _d(2026, 7, 1),
            visibleRange: SeedDatePickerVisibleRange.twoMonths,
          ),
          width: 720,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('2026년 7월'), findsOneWidget);
      expect(find.text('2026년 8월'), findsOneWidget);
      expect(_allCells(), findsNWidgets(62));
      expect(_surfaceWithLabel('이전 달'), findsOneWidget);
      expect(_surfaceWithLabel('다음 달'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is SeedPressSurface && widget.semanticLabel == '2026년 7월',
        ),
        findsNothing,
      );
      await tester.tap(_surfaceWithLabel('다음 달'));
      await tester.pumpAndSettle();
      expect(find.text('2026년 8월'), findsOneWidget);
      expect(find.text('2026년 9월'), findsOneWidget);
      expect(_allCells(), findsNWidgets(61));
    });

    testWidgets('opens month and year wheel and closes with Escape',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            today: _today,
            defaultViewDate: _d(2026, 7, 1),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(_surfaceWithLabel('2026년 7월'));
      await tester.pumpAndSettle();
      expect(find.byType(ListWheelScrollView), findsNWidgets(2));
      expect(_cell(_d(2026, 7, 15)), findsNothing);
      expect(find.text('2026년'), findsOneWidget);
      expect(find.text('7월'), findsOneWidget);
      final double wheelHeight =
          tester.getSize(find.byType(ListWheelScrollView).first).height;
      expect(wheelHeight, 308);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(ListWheelScrollView), findsNothing);
      expect(_cell(_d(2026, 7, 15)), findsOneWidget);
      expect(find.text('2026년 7월'), findsOneWidget);

      await tester.tap(_surfaceWithLabel('2026년 7월'));
      await tester.pumpAndSettle();
      await tester.drag(
        find.byType(ListWheelScrollView).at(1),
        const Offset(0, -44),
      );
      await tester.pumpAndSettle();
      await tester.tap(_surfaceWithLabel('2026년 7월'));
      await tester.pumpAndSettle();
      expect(find.byType(ListWheelScrollView), findsNothing);
      expect(find.text('2026년 8월'), findsOneWidget);
      expect(_cell(_d(2026, 8, 15)), findsOneWidget);
    });

    testWidgets('opens week wheel as overlay and closes on outside tap',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            today: _today,
            defaultViewDate: _d(2026, 7, 26),
            visibleRange: SeedDatePickerVisibleRange.week,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(_surfaceWithLabel('2026년 8월'));
      await tester.pumpAndSettle();
      expect(find.byType(ListWheelScrollView), findsNWidgets(2));
      expect(_allCells(), findsNWidgets(7));
      expect(
        tester.getSize(find.byType(ListWheelScrollView).first).height,
        180,
      );
      await tester.tapAt(tester.getCenter(_cell(_d(2026, 8, 1))));
      await tester.pumpAndSettle();
      expect(find.byType(ListWheelScrollView), findsNothing);
      expect(_allCells(), findsNWidgets(7));
    });

    testWidgets('formats locale, week start, labels, and semantics',
        (WidgetTester tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            today: _today,
            defaultViewDate: _d(2026, 7, 1),
            locale: 'en-US',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('July 2026'), findsOneWidget);
      expect(find.text('Sun'), findsOneWidget);
      expect(find.text('Sat'), findsOneWidget);
      expect(find.bySemanticsLabel('Select date'), findsOneWidget);
      expect(_surfaceWithLabel('Previous month'), findsOneWidget);
      expect(_surfaceWithLabel('Next month'), findsOneWidget);
      expect(find.bySemanticsLabel('Thursday, July 30, 2026'), findsOneWidget);
      final double sundayX = tester.getCenter(find.text('Sun')).dx;
      final double mondayX = tester.getCenter(find.text('Mon')).dx;
      expect(sundayX, lessThan(mondayX));

      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            key: const ValueKey<String>('en-gb'),
            today: _today,
            defaultViewDate: _d(2026, 7, 1),
            locale: 'en-GB',
          ),
        ),
      );
      await tester.pumpAndSettle();
      final double mondayGbX = tester.getCenter(find.text('Mon')).dx;
      final double sundayGbX = tester.getCenter(find.text('Sun')).dx;
      expect(mondayGbX, lessThan(sundayGbX));

      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            key: const ValueKey<String>('ko-custom'),
            today: _today,
            defaultViewDate: _d(2026, 7, 1),
            locale: 'ko-KR',
            weekStartsOn: 1,
            labels: const SeedDatePickerLabels(
              root: '예약 날짜 선택',
              previousMonth: '이전',
              nextMonth: '다음',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('예약 날짜 선택'), findsOneWidget);
      expect(_surfaceWithLabel('이전'), findsOneWidget);
      expect(_surfaceWithLabel('다음'), findsOneWidget);
      expect(
        tester.getCenter(find.text('월')).dx,
        lessThan(tester.getCenter(find.text('일')).dx),
      );
      expect(find.bySemanticsLabel('2026년 7월 15일 수요일'), findsOneWidget);
      semantics.dispose();
      expect(
        () => SeedDatePicker(today: _today, weekStartsOn: 7),
        throwsAssertionError,
      );
    });

    testWidgets('uses dark theme tokens across the calendar',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            key: const ValueKey<String>('dark'),
            today: _today,
            defaultValue: _d(2026, 7, 15),
          ),
          theme: SeedTheme.dark(),
        ),
      );
      await tester.pumpAndSettle();
      final SeedColors colors = SeedColors.dark;
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is ColoredBox && widget.color == colors.bgLayerFloating,
        ),
        findsOneWidget,
      );
      expect(tester.widget<Text>(find.text('2026년 7월')).style?.color,
          colors.fgNeutral);
      expect(tester.widget<Text>(find.text('일')).style?.color,
          colors.fgNeutralSubtle);
      expect(_dayText(tester, _d(2026, 7, 15)).style?.color,
          colors.fgOnNeutralSolid);
      expect(_cellVisualDecoration(tester, _d(2026, 7, 15)).color,
          colors.bgNeutralSolid);
      expect(_dayText(tester, _d(2026, 7, 16)).style?.color,
          colors.fgNeutralMuted);
      expect(_cellVisualDecoration(tester, _d(2026, 7, 30)).color,
          colors.bgNeutralWeak);
    });

    testWidgets('supports custom cell supplement and content builders',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            today: _today,
            defaultViewDate: _d(2026, 7, 1),
            cellSupplementBuilder: (
              BuildContext context,
              SeedDatePickerCellData data,
            ) {
              return Text(
                data.date.day == 15 ? '12만원' : '예약 가능',
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: _cell(_d(2026, 7, 15)),
          matching: find.text('15'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _cell(_d(2026, 7, 15)),
          matching: find.text('12만원'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _cell(_d(2026, 7, 30)),
          matching: find.text('예약 가능'),
        ),
        findsOneWidget,
      );

      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            key: const ValueKey<String>('cell-builder'),
            today: _today,
            defaultViewDate: _d(2026, 7, 1),
            cellBuilder: (
              BuildContext context,
              SeedDatePickerCellData data,
            ) {
              return Text('D${data.date.day}');
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: _cell(_d(2026, 7, 15)),
          matching: find.text('15'),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: _cell(_d(2026, 7, 15)),
          matching: find.text('D15'),
        ),
        findsOneWidget,
      );
      expect(
        () => SeedDatePicker(
          today: _today,
          cellBuilder: (BuildContext context, SeedDatePickerCellData data) =>
              const SizedBox.shrink(),
          cellSupplementBuilder:
              (BuildContext context, SeedDatePickerCellData data) =>
                  const SizedBox.shrink(),
        ),
        throwsAssertionError,
      );
    });

    testWidgets('handles reduced motion while navigating months',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedDatePicker(
            today: _today,
            defaultViewDate: _d(2026, 7, 1),
          ),
          disableAnimations: true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(_surfaceWithLabel('다음 달'));
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('2026년 8월'), findsOneWidget);
      expect(_cell(_d(2026, 8, 15)), findsOneWidget);
    });
  });

  group('showSeedDatePicker', () {
    testWidgets('returns selected date and cancel returns null',
        (WidgetTester tester) async {
      DateTime? result;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (BuildContext context) {
              return SeedButton(
                label: 'Open',
                onPressed: () async {
                  result = await showSeedDatePicker(
                    context: context,
                    today: _today,
                    initialViewDate: _d(2026, 7, 1),
                    locale: 'ko-KR',
                  );
                },
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(SeedDialog), findsOneWidget);
      expect(find.byType(SeedDatePicker), findsOneWidget);
      SeedPressSurface confirmSurface = tester.widget<SeedPressSurface>(
        find
            .ancestor(
              of: find.text('선택'),
              matching: find.byType(SeedPressSurface),
            )
            .first,
      );
      expect(confirmSurface.enabled, isFalse);
      await tester.tap(_cell(_d(2026, 7, 15)));
      await tester.pumpAndSettle();
      confirmSurface = tester.widget<SeedPressSurface>(
        find
            .ancestor(
              of: find.text('선택'),
              matching: find.byType(SeedPressSurface),
            )
            .first,
      );
      expect(confirmSurface.enabled, isTrue);
      await tester.tap(find.text('선택'));
      await tester.pumpAndSettle();
      expect(result, _d(2026, 7, 15));
      expect(find.byType(SeedDialog), findsNothing);

      result = _d(2026, 1, 1);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
      expect(result, isNull);
      expect(find.byType(SeedDialog), findsNothing);
    });

    testWidgets('range dialog confirms only complete range',
        (WidgetTester tester) async {
      SeedDateRange? result;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (BuildContext context) {
              return SeedButton(
                label: 'Open range',
                onPressed: () async {
                  result = await showSeedDateRangePicker(
                    context: context,
                    today: _today,
                    initialViewDate: _d(2026, 7, 1),
                  );
                },
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('Open range'));
      await tester.pumpAndSettle();
      expect(find.byType(SeedDateRangePicker), findsOneWidget);
      SeedPressSurface confirmSurface = tester.widget<SeedPressSurface>(
        find
            .ancestor(
              of: find.text('선택'),
              matching: find.byType(SeedPressSurface),
            )
            .first,
      );
      expect(confirmSurface.enabled, isFalse);
      await tester.tap(_cell(_d(2026, 7, 10)));
      await tester.pumpAndSettle();
      confirmSurface = tester.widget<SeedPressSurface>(
        find
            .ancestor(
              of: find.text('선택'),
              matching: find.byType(SeedPressSurface),
            )
            .first,
      );
      expect(confirmSurface.enabled, isFalse);
      await tester.tap(_cell(_d(2026, 7, 13)));
      await tester.pumpAndSettle();
      confirmSurface = tester.widget<SeedPressSurface>(
        find
            .ancestor(
              of: find.text('선택'),
              matching: find.byType(SeedPressSurface),
            )
            .first,
      );
      expect(confirmSurface.enabled, isTrue);
      await tester.tap(find.text('선택'));
      await tester.pumpAndSettle();
      expect(
          result, SeedDateRange(start: _d(2026, 7, 10), end: _d(2026, 7, 13)));
    });
  });

  group('showSeedDatePickerSheet', () {
    testWidgets('opens as a bottom sheet and confirms selected date',
        (WidgetTester tester) async {
      DateTime? result;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (BuildContext context) {
              return SeedButton(
                label: 'Open sheet',
                onPressed: () async {
                  result = await showSeedDatePickerSheet(
                    context: context,
                    title: 'Pick a date',
                    description: 'Choose a day',
                    today: _today,
                    initialViewDate: _d(2026, 7, 1),
                    locale: 'en-US',
                    confirmLabel: 'Select',
                    cancelLabel: 'Cancel',
                  );
                },
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open sheet'));
      await tester.pumpAndSettle();
      expect(find.byType(SeedDatePicker), findsOneWidget);
      expect(find.text('Pick a date'), findsOneWidget);
      expect(find.text('Choose a day'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      SeedPressSurface confirmSurface = tester.widget<SeedPressSurface>(
        find
            .ancestor(
              of: find.text('Select'),
              matching: find.byType(SeedPressSurface),
            )
            .first,
      );
      expect(confirmSurface.enabled, isFalse);

      await tester.tap(_cell(_d(2026, 7, 15)));
      await tester.pumpAndSettle();
      confirmSurface = tester.widget<SeedPressSurface>(
        find
            .ancestor(
              of: find.text('Select'),
              matching: find.byType(SeedPressSurface),
            )
            .first,
      );
      expect(confirmSurface.enabled, isTrue);

      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();
      expect(result, _d(2026, 7, 15));
      expect(find.byType(SeedDatePicker), findsNothing);
    });

    testWidgets('supports initial date and cancel returns null',
        (WidgetTester tester) async {
      DateTime? result = _d(2026, 1, 1);
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (BuildContext context) {
              return SeedButton(
                label: 'Open sheet',
                onPressed: () async {
                  result = await showSeedDatePickerSheet(
                    context: context,
                    initialDate: _d(2026, 7, 10),
                    initialViewDate: _d(2026, 7, 1),
                    today: _today,
                    confirmLabel: 'Apply',
                    cancelLabel: 'Dismiss',
                  );
                },
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open sheet'));
      await tester.pumpAndSettle();
      final SeedPressSurface confirmSurface = tester.widget<SeedPressSurface>(
        find
            .ancestor(
              of: find.text('Apply'),
              matching: find.byType(SeedPressSurface),
            )
            .first,
      );
      expect(confirmSurface.enabled, isTrue);
      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();
      expect(result, isNull);
      expect(find.byType(SeedDatePicker), findsNothing);
    });

    testWidgets('range sheet confirms only complete range',
        (WidgetTester tester) async {
      SeedDateRange? result;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (BuildContext context) {
              return SeedButton(
                label: 'Open range sheet',
                onPressed: () async {
                  result = await showSeedDateRangePickerSheet(
                    context: context,
                    title: 'Choose dates',
                    initialViewDate: _d(2026, 7, 1),
                    today: _today,
                    confirmLabel: 'Select',
                    cancelLabel: 'Cancel',
                  );
                },
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open range sheet'));
      await tester.pumpAndSettle();
      expect(find.byType(SeedDateRangePicker), findsOneWidget);
      SeedPressSurface confirmSurface = tester.widget<SeedPressSurface>(
        find
            .ancestor(
              of: find.text('Select'),
              matching: find.byType(SeedPressSurface),
            )
            .first,
      );
      expect(confirmSurface.enabled, isFalse);

      await tester.tap(_cell(_d(2026, 7, 10)));
      await tester.pumpAndSettle();
      confirmSurface = tester.widget<SeedPressSurface>(
        find
            .ancestor(
              of: find.text('Select'),
              matching: find.byType(SeedPressSurface),
            )
            .first,
      );
      expect(confirmSurface.enabled, isFalse);

      await tester.tap(_cell(_d(2026, 7, 13)));
      await tester.pumpAndSettle();
      confirmSurface = tester.widget<SeedPressSurface>(
        find
            .ancestor(
              of: find.text('Select'),
              matching: find.byType(SeedPressSurface),
            )
            .first,
      );
      expect(confirmSurface.enabled, isTrue);
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();
      expect(
        result,
        SeedDateRange(start: _d(2026, 7, 10), end: _d(2026, 7, 13)),
      );
    });
  });
}
