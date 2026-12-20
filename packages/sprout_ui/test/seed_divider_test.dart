import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );
}

Container dividerContainer(WidgetTester tester) {
  final Finder finder = find.descendant(
    of: find.byType(SeedDivider),
    matching: find.byWidgetPredicate(
      (Widget widget) => widget is Container && widget.decoration != null,
    ),
  );
  return tester.widget<Container>(finder);
}

Color dividerColor(WidgetTester tester) {
  return (dividerContainer(tester).decoration! as BoxDecoration).color!;
}

void main() {
  group('SeedDivider', () {
    testWidgets('renders a horizontal semantic divider with source defaults',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[SeedDivider()],
            ),
          ),
        ),
      );
      final Container root = dividerContainer(tester);
      expect(root.margin, isNull);
      expect(dividerColor(tester), SeedColors.light.strokeNeutralMuted);
      expect(dividerColor(tester), const Color(0x10000000));
      expect(tester.getSize(find.byType(SeedDivider)), const Size(200, 1));
      expect(
        find.descendant(
          of: find.byType(SeedDivider),
          matching: find.byType(ExcludeSemantics),
        ),
        findsNothing,
      );
      expect(
        tester.getSemantics(find.byType(SeedDivider)).label,
        isEmpty,
      );
      handle.dispose();
    });

    testWidgets('renders vertical orientation filling stretched height',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 100,
            height: 40,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SeedDivider(orientation: SeedDividerOrientation.vertical)
              ],
            ),
          ),
        ),
      );
      final Container root = dividerContainer(tester);
      expect(root.margin, isNull);
      expect(dividerColor(tester), SeedColors.light.strokeNeutralMuted);
      expect(tester.getSize(find.byType(SeedDivider)), const Size(1, 40));
    });

    testWidgets('supports thickness and custom color overrides',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SeedDivider(
                  thickness: 4,
                  color: Color(0xFF85B8FD),
                ),
              ],
            ),
          ),
        ),
      );
      expect(dividerColor(tester), const Color(0xFF85B8FD));
      expect(dividerColor(tester), SeedPalette.light.blue500);
      expect(tester.getSize(find.byType(SeedDivider)), const Size(200, 4));

      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 100,
            height: 40,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SeedDivider(
                  orientation: SeedDividerOrientation.vertical,
                  thickness: 2,
                  color: Color(0xFFFE928D),
                ),
              ],
            ),
          ),
        ),
      );
      expect(dividerColor(tester), const Color(0xFFFE928D));
      expect(dividerColor(tester), SeedPalette.light.red500);
      expect(tester.getSize(find.byType(SeedDivider)), const Size(2, 40));
    });

    testWidgets('supports neutral subtle tone in light and dark themes',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SeedDivider(tone: SeedDividerTone.neutralSubtle),
              ],
            ),
          ),
        ),
      );
      expect(dividerColor(tester), SeedColors.light.strokeNeutralSubtle);
      expect(dividerColor(tester), const Color(0x0C000000));

      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SeedDivider(tone: SeedDividerTone.neutralSubtle),
              ],
            ),
          ),
          theme: SeedTheme.dark(),
        ),
      );
      await tester.pumpAndSettle();
      expect(dividerColor(tester), SeedColors.dark.strokeNeutralSubtle);
      expect(dividerColor(tester), const Color(0x0DFFFFFF));

      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[SeedDivider()],
            ),
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(dividerColor(tester), SeedColors.dark.strokeNeutralMuted);
      expect(dividerColor(tester), const Color(0x17FFFFFF));
    });

    testWidgets('applies 16px inset margins to horizontal and vertical lines',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[SeedDivider(inset: true)],
            ),
          ),
        ),
      );
      Container root = dividerContainer(tester);
      expect(
        root.margin,
        const EdgeInsets.symmetric(horizontal: 16),
      );
      expect(tester.getSize(find.byType(SeedDivider)), const Size(200, 1));
      final Finder box = find.descendant(
        of: find.byType(SeedDivider),
        matching: find.byType(DecoratedBox),
      );
      expect(tester.getSize(box), const Size(168, 1));

      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 100,
            height: 72,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SeedDivider(
                  orientation: SeedDividerOrientation.vertical,
                  inset: true,
                ),
              ],
            ),
          ),
        ),
      );
      root = dividerContainer(tester);
      expect(
        root.margin,
        const EdgeInsets.symmetric(vertical: 16),
      );
      expect(tester.getSize(find.byType(SeedDivider)), const Size(1, 72));
      final Finder verticalBox = find.descendant(
        of: find.byType(SeedDivider),
        matching: find.byType(DecoratedBox),
      );
      expect(tester.getSize(verticalBox), const Size(1, 40));
    });

    testWidgets('supports decorative exclusion and semantic labels',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SeedDivider(semanticLabel: 'Section break'),
              ],
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(SeedDivider)).label,
        'Section break',
      );

      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SeedDivider(decorative: true, semanticLabel: 'Hidden'),
              ],
            ),
          ),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(SeedDivider),
          matching: find.byType(ExcludeSemantics),
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Hidden'), findsNothing);
      handle.dispose();
    });
  });
}
