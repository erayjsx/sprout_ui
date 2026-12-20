import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import '../example/lib/main.dart';

void main() {
  testWidgets('showcase scrolls through all sections without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SeedUiExampleApp());
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);

    for (int step = 0; step < 40; step++) {
      final Finder scroll = find.byType(Scrollable).first;
      await tester.drag(scroll, const Offset(0, -520));
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.takeException(), isNull);
      if (find.text('Scroll fog').evaluate().isNotEmpty) {
        break;
      }
    }

    expect(find.text('Scroll fog'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -520));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
  });

  testWidgets('showcase help bubble opens below the compact anchor',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SeedUiExampleApp());
    await tester.pump(const Duration(milliseconds: 200));

    for (int step = 0; step < 40; step++) {
      if (find.text('Help anchor').evaluate().isNotEmpty) {
        break;
      }
      await tester.drag(
        find.byType(Scrollable).first,
        const Offset(0, -520),
      );
      await tester.pump(const Duration(milliseconds: 150));
    }

    expect(find.text('Help anchor'), findsOneWidget);
    await tester.ensureVisible(find.text('Help anchor'));
    await tester.pump();
    await tester.tap(find.text('Help anchor'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Help title'), findsOneWidget);
    final Rect anchorRect = tester.getRect(find.text('Help anchor'));
    final Rect titleRect = tester.getRect(find.text('Help title'));
    expect(titleRect.top, greaterThan(anchorRect.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('showcase opens date picker sheet from input button',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SeedUiExampleApp());
    await tester.pump(const Duration(milliseconds: 200));

    for (int step = 0; step < 40; step++) {
      if (find.text('Select a date').evaluate().isNotEmpty) {
        break;
      }
      await tester.drag(
        find.byType(Scrollable).first,
        const Offset(0, -520),
      );
      await tester.pump(const Duration(milliseconds: 150));
    }

    expect(find.text('Select a date'), findsOneWidget);
    await tester.tap(find.text('Select a date'), warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Select date'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Select date'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
