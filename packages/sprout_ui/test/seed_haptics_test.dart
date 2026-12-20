import 'package:flutter/services.dart' show MethodCall, SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: SeedTheme.light(),
    home: Scaffold(body: Center(child: child)),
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

void main() {
  group('SeedHaptics', () {
    testWidgets('maps source presets to platform feedback and honors enabled',
        (WidgetTester tester) async {
      final List<String?> events = _recordHaptics(tester);
      await SeedHaptics.tap();
      await SeedHaptics.selection();
      await SeedHaptics.success();
      await SeedHaptics.error();
      expect(events, <String?>[
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.successNotification',
        'HapticFeedbackType.errorNotification',
      ]);

      SeedHaptics.enabled = false;
      await SeedHaptics.tap();
      await SeedHaptics.selection();
      await SeedHaptics.success();
      await SeedHaptics.error();
      expect(events.length, 4);
    });

    testWidgets('press surfaces emit tap haptics only while interactive',
        (WidgetTester tester) async {
      final List<String?> events = _recordHaptics(tester);
      int taps = 0;
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SeedButton(
                label: 'Tap',
                onPressed: () => taps++,
              ),
              const SizedBox(height: 12),
              const SeedButton(label: 'Disabled', onPressed: null),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Tap'));
      await tester.pump();
      expect(taps, 1);
      expect(events, <String?>['HapticFeedbackType.lightImpact']);

      await tester.tap(find.text('Disabled'), warnIfMissed: false);
      await tester.pump();
      expect(taps, 1);
      expect(events.length, 1);
    });

    testWidgets('checkbox, switch and radio emit selection haptics on tap',
        (WidgetTester tester) async {
      final List<String?> events = _recordHaptics(tester);
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SeedCheckbox(label: 'Checkbox', onChanged: (_) {}),
              const SizedBox(height: 12),
              SeedSwitch(label: 'Switch', onCheckedChange: (_) {}),
              const SizedBox(height: 12),
              SeedRadioGroup(
                defaultValue: 'a',
                onValueChange: (_) {},
                children: <Widget>[
                  SeedRadio(
                    value: 'a',
                    label: 'Radio A',
                    onChanged: (_) {},
                  ),
                  SeedRadio(
                    value: 'b',
                    label: 'Radio B',
                    onChanged: (_) {},
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Checkbox'));
      await tester.pump();
      await tester.tap(find.text('Switch'));
      await tester.pump();
      await tester.tap(find.text('Radio B'));
      await tester.pump();
      expect(events, <String?>[
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.selectionClick',
      ]);

      await tester.tap(find.text('Radio A'), warnIfMissed: false);
      await tester.pump();
      expect(events.length, 4);
    });

    testWidgets('disabled selection controls do not emit haptics',
        (WidgetTester tester) async {
      final List<String?> events = _recordHaptics(tester);
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: const <Widget>[
              SeedCheckbox(label: 'Disabled checkbox', enabled: false),
              SizedBox(height: 12),
              SeedSwitch(label: 'Disabled switch', disabled: true),
              SizedBox(height: 12),
              SeedRadio(
                value: 'a',
                label: 'Disabled radio',
                disabled: true,
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Disabled checkbox'), warnIfMissed: false);
      await tester.tap(find.text('Disabled switch'), warnIfMissed: false);
      await tester.tap(find.text('Disabled radio'), warnIfMissed: false);
      await tester.pump();
      expect(events, isEmpty);
    });

    testWidgets('callout link emits tap haptic', (WidgetTester tester) async {
      final List<String?> events = _recordHaptics(tester);
      int linkTaps = 0;
      await tester.pumpWidget(
        _host(
          SeedCallout(
            description: 'Read the docs.',
            linkLabel: 'Learn more',
            onLinkPressed: () => linkTaps++,
          ),
        ),
      );
      await tester.tap(find.text('Learn more'));
      await tester.pump();
      expect(linkTaps, 1);
      expect(events, <String?>['HapticFeedbackType.lightImpact']);
    });

    testWidgets('text field focus tap and clear action emit tap haptics',
        (WidgetTester tester) async {
      final List<String?> events = _recordHaptics(tester);
      final TextEditingController controller =
          TextEditingController(text: 'Hello');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          SeedTextField(
            controller: controller,
            showClearButton: true,
            onTap: () {},
          ),
        ),
      );
      await tester.tap(find.byType(SeedTextField));
      await tester.pump();
      expect(events, <String?>['HapticFeedbackType.lightImpact']);

      await tester.tap(find.byIcon(Icons.cancel));
      await tester.pump();
      expect(events, <String?>[
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.lightImpact',
      ]);
    });
  });
}
