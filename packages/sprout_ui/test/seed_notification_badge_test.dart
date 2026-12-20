import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
  double textScale = 1,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(body: Center(child: child)),
        );
      },
    ),
  );
}

void main() {
  group('SeedNotificationBadge', () {
    test('validates label, count, and size constraints', () {
      expect(
        () => SeedNotificationBadge(label: '12345'),
        throwsAssertionError,
      );
      expect(
        () => SeedNotificationBadge(label: '1', count: 1),
        throwsAssertionError,
      );
      expect(
        () => SeedNotificationBadge(count: -1),
        throwsAssertionError,
      );
      expect(
        () => SeedNotificationBadge(count: 1, maxCount: 0),
        throwsAssertionError,
      );
      expect(
        () => SeedNotificationBadge(),
        throwsAssertionError,
      );
    });

    testWidgets('renders large badge with source metrics and label style',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedNotificationBadge(label: '12')));
      final Finder textFinder = find.text('12');
      expect(textFinder, findsOneWidget);
      final Text text = tester.widget<Text>(textFinder);
      expect(text.style?.fontSize, 11);
      expect(text.style?.height, closeTo(15 / 11, 0.000001));
      expect(text.style?.fontWeight, FontWeight.w700);
      expect(text.style?.color, SeedColors.light.fgOnBrandSolid);
      expect(text.textScaler, TextScaler.noScaling);
      final Container container = tester.widget<Container>(
        find.byWidgetPredicate(
          (Widget widget) => widget is Container && widget.decoration != null,
        ),
      );
      expect(container.constraints?.minWidth, 18);
      expect(container.constraints?.minHeight, 18);
      expect(
        container.padding,
        const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
      );
      final BoxDecoration decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, SeedColors.light.bgBrandSolid);
      expect(decoration.borderRadius, BorderRadius.circular(9999));
      expect(tester.getSize(find.byType(SeedNotificationBadge)).height, 18);
    });

    testWidgets('single digit keeps minimum width and larger count expands',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedNotificationBadge(label: '1')));
      final Size single = tester.getSize(find.byType(SeedNotificationBadge));
      expect(single.height, 18);
      expect(single.width, greaterThanOrEqualTo(18));
      await tester.pumpWidget(_host(const SeedNotificationBadge(label: '123')));
      final Size wider = tester.getSize(find.byType(SeedNotificationBadge));
      expect(wider.height, 18);
      expect(wider.width, greaterThan(single.width));
    });

    testWidgets('renders small dot without label', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedNotificationBadge(
            size: SeedNotificationBadgeSize.small,
            semanticLabel: 'New notifications',
          ),
        ),
      );
      expect(find.text('New notifications'), findsNothing);
      final Finder dotFinder = find.byType(SeedNotificationBadge);
      expect(tester.getSize(dotFinder), const Size(6, 6));
      final DecoratedBox box = tester.widget<DecoratedBox>(
        find.descendant(of: dotFinder, matching: find.byType(DecoratedBox)),
      );
      final BoxDecoration decoration = box.decoration as BoxDecoration;
      expect(decoration.color, SeedColors.light.bgBrandSolid);
      expect(decoration.borderRadius, BorderRadius.circular(9999));
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics &&
              widget.properties.label == 'New notifications',
        ),
        findsOneWidget,
      );
    });

    testWidgets('formats count, hides zero, and applies maxCount overflow',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedNotificationBadge(count: 0)));
      expect(find.text('0'), findsNothing);
      expect(find.byType(Text), findsNothing);
      expect(tester.getSize(find.byType(SeedNotificationBadge)), Size.zero);

      await tester.pumpWidget(_host(const SeedNotificationBadge(count: 7)));
      expect(find.text('7'), findsOneWidget);

      await tester.pumpWidget(_host(const SeedNotificationBadge(count: 99)));
      expect(find.text('99'), findsOneWidget);

      await tester.pumpWidget(
        _host(const SeedNotificationBadge(count: 120, maxCount: 99)),
      );
      expect(find.text('99+'), findsOneWidget);

      await tester.pumpWidget(_host(const SeedNotificationBadge(count: 1000)));
      expect(find.text('999+'), findsOneWidget);
    });

    testWidgets('keeps static font size regardless of text scale',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedNotificationBadge(label: '9'),
          textScale: 2,
        ),
      );
      final Text text = tester.widget<Text>(find.text('9'));
      expect(text.textScaler, TextScaler.noScaling);
      final Size size = tester.getSize(find.byType(SeedNotificationBadge));
      expect(size.height, 18);
      expect(size.width, greaterThanOrEqualTo(18));
    });

    testWidgets('uses dark theme tokens and custom semantic label',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedNotificationBadge(
            label: '5',
            semanticLabel: 'Five unread notifications',
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final Container container = tester.widget<Container>(
        find.byWidgetPredicate(
          (Widget widget) => widget is Container && widget.decoration != null,
        ),
      );
      final BoxDecoration decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, SeedColors.dark.bgBrandSolid);
      expect(
        tester.widget<Text>(find.text('5')).style?.color,
        SeedColors.dark.fgOnBrandSolid,
      );
      final Finder semanticsFinder = find.byWidgetPredicate(
        (Widget widget) =>
            widget is Semantics &&
            widget.properties.label == 'Five unread notifications' &&
            widget.excludeSemantics == true,
      );
      expect(semanticsFinder, findsOneWidget);
      expect(tester.getSemantics(semanticsFinder).label,
          'Five unread notifications');
    });
  });
}
