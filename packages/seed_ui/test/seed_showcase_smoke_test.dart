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
}
