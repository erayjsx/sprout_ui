import 'package:flutter/services.dart' show MethodCall, SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

const ValueKey<String> _indicatorKey =
    ValueKey<String>('seed_wheel_picker_selection_indicator');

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

List<String> _columnLabels(WidgetTester tester) {
  return tester
      .widgetList<Semantics>(find.byType(Semantics))
      .where((Semantics semantics) =>
          semantics.properties.label != null &&
          semantics.properties.value != null &&
          semantics.properties.value!.isNotEmpty)
      .map((Semantics semantics) => semantics.properties.label!)
      .toList();
}

Semantics _rootSemantics(WidgetTester tester, String label) {
  return tester.widgetList<Semantics>(find.byType(Semantics)).firstWhere(
      (Semantics semantics) =>
          semantics.properties.label == label &&
          semantics.properties.value == null);
}

Future<void> _step(
  WidgetTester tester,
  String label,
  int delta, {
  int times = 1,
}) async {
  for (int index = 0; index < times; index++) {
    final Semantics semantics = _columnSemantics(tester, label);
    if (delta > 0) {
      semantics.properties.onIncrease!();
    } else {
      semantics.properties.onDecrease!();
    }
    await tester.pumpAndSettle();
  }
  await tester.pump();
}

void main() {
  group('SeedTimePicker', () {
    testWidgets('renders Korean defaults, metrics and 12-hour semantics',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedTimePicker()));

      expect(tester.getSize(find.byType(SeedTimePicker)), const Size(358, 220));
      expect(
        tester.getSize(find.byKey(_indicatorKey)),
        const Size(326, 44),
      );
      final DecoratedBox indicatorBox =
          tester.widget<DecoratedBox>(find.byKey(_indicatorKey));
      expect(
        (indicatorBox.decoration as BoxDecoration).color,
        SeedColors.light.bgNeutralWeak,
      );
      expect(
        (indicatorBox.decoration as BoxDecoration).borderRadius,
        BorderRadius.circular(8),
      );

      final Semantics root = _rootSemantics(tester, '시간 선택');
      expect(root.properties.enabled, isTrue);
      expect(_columnLabels(tester), <String>['오전/오후', '시', '분']);
      expect(_columnSemantics(tester, '오전/오후').properties.value, '오전');
      expect(_columnSemantics(tester, '시').properties.value, '12');
      expect(_columnSemantics(tester, '분').properties.value, '00');
      expect(find.text('오전'), findsOneWidget);
      expect(find.text('오후'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('00'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.text('\uC624\uC804'))
            .style
            ?.fontFeatures
            ?.contains(const FontFeature.tabularFigures()),
        isTrue,
      );
      expect(
        tester
            .widget<Text>(find.text('12'))
            .style
            ?.fontFeatures
            ?.contains(const FontFeature.tabularFigures()),
        isTrue,
      );
    });

    testWidgets('localizes labels and column order by locale',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedTimePicker(locale: 'en-US')));
      expect(
        tester.widgetList<Semantics>(find.byType(Semantics)).where(
            (Semantics semantics) =>
                semantics.properties.label == 'Select time' &&
                semantics.properties.value == null),
        isNotEmpty,
      );
      expect(_columnLabels(tester), <String>['Hour', 'Minute', 'AM/PM']);
      expect(_columnSemantics(tester, 'Hour').properties.value, '12');
      expect(_columnSemantics(tester, 'Minute').properties.value, '00');
      expect(_columnSemantics(tester, 'AM/PM').properties.value, 'AM');
      expect(find.text('AM'), findsOneWidget);
      expect(find.text('PM'), findsOneWidget);

      await tester.pumpWidget(_host(const SeedTimePicker(locale: 'ja-JP')));
      expect(
        tester.widgetList<Semantics>(find.byType(Semantics)).where(
            (Semantics semantics) =>
                semantics.properties.label == '時刻を選択' &&
                semantics.properties.value == null),
        isNotEmpty,
      );
      expect(_columnLabels(tester), <String>['午前/午後', '時', '分']);
      expect(_columnSemantics(tester, '午前/午後').properties.value, '午前');
    });

    testWidgets('overrides root and column semantic labels',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedTimePicker(
            locale: 'en-US',
            semanticLabel: 'Appointment time',
            periodSemanticLabel: 'Period',
            hourSemanticLabel: 'Hours',
            minuteSemanticLabel: 'Minutes',
          ),
        ),
      );
      expect(_rootSemantics(tester, 'Appointment time'), isNotNull);
      expect(_columnLabels(tester), <String>['Hours', 'Minutes', 'Period']);
    });

    testWidgets('uncontrolled value normalizes default and minute step',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedTimePicker(
            key: ValueKey<String>('initial'),
            locale: 'en-US',
            defaultValue: TimeOfDay(hour: 10, minute: 13),
          ),
        ),
      );
      expect(_columnSemantics(tester, 'Hour').properties.value, '10');
      expect(_columnSemantics(tester, 'Minute').properties.value, '15');
      expect(_columnSemantics(tester, 'AM/PM').properties.value, 'AM');

      await tester.pumpWidget(
        _host(
          const SeedTimePicker(
            key: ValueKey<String>('step10'),
            locale: 'en-US',
            minuteStep: 10,
            defaultValue: TimeOfDay(hour: 10, minute: 13),
          ),
        ),
      );
      expect(_columnSemantics(tester, 'Minute').properties.value, '10');

      await tester.pumpWidget(
        _host(
          const SeedTimePicker(
            key: ValueKey<String>('wrap'),
            locale: 'en-US',
            defaultValue: TimeOfDay(hour: 23, minute: 59),
          ),
        ),
      );
      expect(_columnSemantics(tester, 'Hour').properties.value, '12');
      expect(_columnSemantics(tester, 'Minute').properties.value, '00');
      expect(_columnSemantics(tester, 'AM/PM').properties.value, 'AM');
    });

    testWidgets('re-normalizes uncontrolled value when minute step changes',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedTimePicker(
            locale: 'en-US',
            defaultValue: TimeOfDay(hour: 10, minute: 15),
          ),
        ),
      );
      expect(_columnSemantics(tester, 'Minute').properties.value, '15');

      await tester.pumpWidget(
        _host(
          const SeedTimePicker(
            locale: 'en-US',
            minuteStep: 30,
            defaultValue: TimeOfDay(hour: 10, minute: 15),
          ),
        ),
      );
      expect(_columnSemantics(tester, 'Minute').properties.value, '30');
    });

    testWidgets('controlled value rounds display without emitting change',
        (WidgetTester tester) async {
      final List<TimeOfDay> values = <TimeOfDay>[];
      await tester.pumpWidget(
        _host(
          SeedTimePicker(
            locale: 'en-US',
            value: const TimeOfDay(hour: 9, minute: 13),
            minuteStep: 5,
            onValueChange: values.add,
          ),
        ),
      );
      expect(_columnSemantics(tester, 'Hour').properties.value, '9');
      expect(_columnSemantics(tester, 'Minute').properties.value, '15');
      expect(values, isEmpty);
    });

    testWidgets('controlled value updates externally and ignores stale parent',
        (WidgetTester tester) async {
      final List<TimeOfDay> values = <TimeOfDay>[];
      await tester.pumpWidget(
        _host(
          SeedTimePicker(
            locale: 'en-US',
            value: const TimeOfDay(hour: 9, minute: 0),
            onValueChange: values.add,
          ),
        ),
      );
      expect(_columnSemantics(tester, 'Hour').properties.value, '9');
      expect(_columnSemantics(tester, 'Minute').properties.value, '00');
      expect(_columnSemantics(tester, 'AM/PM').properties.value, 'AM');

      await tester.pumpWidget(
        _host(
          SeedTimePicker(
            locale: 'en-US',
            value: const TimeOfDay(hour: 13, minute: 45),
            onValueChange: values.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_columnSemantics(tester, 'Hour').properties.value, '1');
      expect(_columnSemantics(tester, 'Minute').properties.value, '45');
      expect(_columnSemantics(tester, 'AM/PM').properties.value, 'PM');

      await _step(tester, 'Hour', 1);
      expect(values, <TimeOfDay>[const TimeOfDay(hour: 14, minute: 45)]);
      expect(_columnSemantics(tester, 'Hour').properties.value, '1');
      expect(_columnSemantics(tester, 'AM/PM').properties.value, 'PM');
    });

    testWidgets('hour selection crosses period and emits haptic once',
        (WidgetTester tester) async {
      final List<String?> events = _recordHaptics();
      final List<TimeOfDay> values = <TimeOfDay>[];
      await tester.pumpWidget(
        _host(
          SeedTimePicker(
            locale: 'en-US',
            defaultValue: const TimeOfDay(hour: 11, minute: 5),
            onValueChange: values.add,
          ),
        ),
      );
      expect(_columnSemantics(tester, 'AM/PM').properties.value, 'AM');
      await _step(tester, 'Hour', 1);
      expect(values, <TimeOfDay>[const TimeOfDay(hour: 12, minute: 5)]);
      expect(_columnSemantics(tester, 'AM/PM').properties.value, 'PM');
      expect(_columnSemantics(tester, 'Hour').properties.value, '12');
      expect(events, <String?>['HapticFeedbackType.selectionClick']);

      await _step(tester, 'Hour', 1);
      expect(values.last, const TimeOfDay(hour: 13, minute: 5));
      expect(_columnSemantics(tester, 'Hour').properties.value, '1');
      expect(events.length, 2);

      await _step(tester, 'Hour', -1);
      expect(values.last, const TimeOfDay(hour: 12, minute: 5));
      expect(_columnSemantics(tester, 'Hour').properties.value, '12');
      await _step(tester, 'Hour', -1);
      expect(values.last, const TimeOfDay(hour: 11, minute: 5));
      expect(_columnSemantics(tester, 'AM/PM').properties.value, 'AM');
    });

    testWidgets('midnight and noon boundaries update period correctly',
        (WidgetTester tester) async {
      final List<TimeOfDay> values = <TimeOfDay>[];
      await tester.pumpWidget(
        _host(
          SeedTimePicker(
            locale: 'en-US',
            defaultValue: const TimeOfDay(hour: 0, minute: 5),
            onValueChange: values.add,
          ),
        ),
      );
      expect(_columnSemantics(tester, 'AM/PM').properties.value, 'AM');
      expect(_columnSemantics(tester, 'Hour').properties.value, '12');
      await _step(tester, 'Hour', -1);
      expect(values, <TimeOfDay>[const TimeOfDay(hour: 23, minute: 5)]);
      expect(_columnSemantics(tester, 'AM/PM').properties.value, 'PM');
      expect(_columnSemantics(tester, 'Hour').properties.value, '11');

      await tester.pumpWidget(
        _host(
          SeedTimePicker(
            key: const ValueKey<String>('noon'),
            locale: 'en-US',
            defaultValue: const TimeOfDay(hour: 12, minute: 5),
            onValueChange: values.add,
          ),
        ),
      );
      await _step(tester, 'Hour', -1);
      expect(values.last, const TimeOfDay(hour: 11, minute: 5));
      expect(_columnSemantics(tester, 'AM/PM').properties.value, 'AM');
    });

    testWidgets('period and minute columns preserve hour and minute rules',
        (WidgetTester tester) async {
      final List<TimeOfDay> values = <TimeOfDay>[];
      await tester.pumpWidget(
        _host(
          SeedTimePicker(
            locale: 'en-US',
            defaultValue: const TimeOfDay(hour: 10, minute: 5),
            onValueChange: values.add,
          ),
        ),
      );
      await tester.tap(find.text('PM'));
      await tester.pumpAndSettle();
      await tester.pump();
      expect(values.last, const TimeOfDay(hour: 22, minute: 5));
      expect(_columnSemantics(tester, 'AM/PM').properties.value, 'PM');

      await _step(tester, 'Minute', 1, times: 1);
      expect(values.last, const TimeOfDay(hour: 22, minute: 10));
      await _step(tester, 'Minute', -1, times: 2);
      expect(values.last, const TimeOfDay(hour: 22, minute: 0));
      await _step(tester, 'Minute', -1, times: 1);
      expect(values.last, const TimeOfDay(hour: 22, minute: 55));
    });

    testWidgets('24-hour format hides period and uses 0-23 hour range',
        (WidgetTester tester) async {
      final List<TimeOfDay> values = <TimeOfDay>[];
      await tester.pumpWidget(
        _host(
          SeedTimePicker(
            locale: 'en-US',
            use24HourFormat: true,
            defaultValue: const TimeOfDay(hour: 0, minute: 30),
            onValueChange: values.add,
          ),
        ),
      );
      expect(_columnLabels(tester), <String>['Hour', 'Minute']);
      expect(_columnSemantics(tester, 'Hour').properties.value, '0');
      expect(_columnSemantics(tester, 'Minute').properties.value, '30');

      await _step(tester, 'Hour', -1);
      expect(values, isEmpty);
      await _step(tester, 'Hour', 1);
      expect(values, <TimeOfDay>[const TimeOfDay(hour: 1, minute: 30)]);
      await _step(tester, 'Hour', 1);
      expect(values.last, const TimeOfDay(hour: 2, minute: 30));

      await tester.pumpWidget(
        _host(
          SeedTimePicker(
            key: const ValueKey<String>('afternoon'),
            locale: 'en-US',
            use24HourFormat: true,
            defaultValue: const TimeOfDay(hour: 13, minute: 45),
            onValueChange: values.add,
          ),
        ),
      );
      expect(_columnSemantics(tester, 'Hour').properties.value, '13');
      expect(_columnSemantics(tester, 'Minute').properties.value, '45');
    });

    testWidgets('min and max constraints clamp values and selections',
        (WidgetTester tester) async {
      final List<TimeOfDay> values = <TimeOfDay>[];
      await tester.pumpWidget(
        _host(
          SeedTimePicker(
            key: const ValueKey<String>('min'),
            locale: 'en-US',
            use24HourFormat: true,
            minTime: const TimeOfDay(hour: 9, minute: 0),
            maxTime: const TimeOfDay(hour: 17, minute: 0),
            defaultValue: const TimeOfDay(hour: 8, minute: 0),
            onValueChange: values.add,
          ),
        ),
      );
      expect(_columnSemantics(tester, 'Hour').properties.value, '9');
      expect(_columnSemantics(tester, 'Minute').properties.value, '00');

      await tester.pumpWidget(
        _host(
          SeedTimePicker(
            key: const ValueKey<String>('max'),
            locale: 'en-US',
            use24HourFormat: true,
            minTime: const TimeOfDay(hour: 9, minute: 0),
            maxTime: const TimeOfDay(hour: 17, minute: 0),
            defaultValue: const TimeOfDay(hour: 18, minute: 0),
            onValueChange: values.add,
          ),
        ),
      );
      expect(_columnSemantics(tester, 'Hour').properties.value, '17');

      await tester.pumpWidget(
        _host(
          SeedTimePicker(
            key: const ValueKey<String>('edge'),
            locale: 'en-US',
            use24HourFormat: true,
            minTime: const TimeOfDay(hour: 9, minute: 0),
            maxTime: const TimeOfDay(hour: 17, minute: 0),
            defaultValue: const TimeOfDay(hour: 16, minute: 0),
            onValueChange: values.add,
          ),
        ),
      );
      await _step(tester, 'Hour', 1);
      expect(values, <TimeOfDay>[const TimeOfDay(hour: 17, minute: 0)]);
      await _step(tester, 'Hour', 1);
      expect(values.length, 1);
      expect(_columnSemantics(tester, 'Hour').properties.value, '17');
    });

    testWidgets('min and max clamp 12-hour period display',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedTimePicker(
            locale: 'en-US',
            minTime: const TimeOfDay(hour: 13, minute: 0),
            maxTime: const TimeOfDay(hour: 15, minute: 0),
            defaultValue: const TimeOfDay(hour: 9, minute: 0),
          ),
        ),
      );
      expect(_columnSemantics(tester, 'AM/PM').properties.value, 'PM');
      expect(_columnSemantics(tester, 'Hour').properties.value, '1');
      expect(_columnSemantics(tester, 'Minute').properties.value, '00');
    });

    testWidgets('disabled blocks focus, semantics actions and haptics',
        (WidgetTester tester) async {
      final List<String?> events = _recordHaptics();
      final List<TimeOfDay> values = <TimeOfDay>[];
      await tester.pumpWidget(
        _host(
          SeedTimePicker(
            locale: 'en-US',
            disabled: true,
            defaultValue: const TimeOfDay(hour: 10, minute: 30),
            onValueChange: values.add,
          ),
        ),
      );
      final Semantics root = _rootSemantics(tester, 'Select time');
      expect(root.properties.enabled, isFalse);
      final Semantics hour = _columnSemantics(tester, 'Hour');
      expect(hour.properties.enabled, isFalse);
      expect(hour.properties.onIncrease, isNull);
      expect(hour.properties.onDecrease, isNull);
      await tester.tap(find.text('11'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(values, isEmpty);
      expect(events, isEmpty);
      expect(hour.properties.value, '10');
    });

    testWidgets('reduced motion commits wheel change immediately',
        (WidgetTester tester) async {
      final List<TimeOfDay> values = <TimeOfDay>[];
      await tester.pumpWidget(
        _host(
          SeedTimePicker(
            locale: 'en-US',
            defaultValue: const TimeOfDay(hour: 10, minute: 0),
            onValueChange: values.add,
          ),
          disableAnimations: true,
        ),
      );
      final Semantics hour = _columnSemantics(tester, 'Hour');
      hour.properties.onIncrease!();
      await tester.pump();
      expect(values, <TimeOfDay>[const TimeOfDay(hour: 11, minute: 0)]);
      expect(_columnSemantics(tester, 'Hour').properties.value, '11');
    });

    testWidgets('uses dark theme tokens', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedTimePicker(locale: 'en-US'),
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
    });

    testWidgets('validates configuration', (WidgetTester tester) async {
      expect(
        () => SeedTimePicker(minuteStep: 3),
        throwsAssertionError,
      );
      expect(
        () => SeedTimePicker(width: 0),
        throwsAssertionError,
      );
    });
  });
}
