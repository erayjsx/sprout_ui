import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
}) {
  return MaterialApp(
    key: UniqueKey(),
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );
}

ColoredBox _backgroundOf(WidgetTester tester) {
  return tester.widget<ColoredBox>(
    find.descendant(
      of: find.byType(SeedIdentityPlaceholder),
      matching: find.byType(ColoredBox),
    ),
  );
}

CustomPaint _paintOf(WidgetTester tester) {
  return tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(SeedIdentityPlaceholder),
      matching: find.byType(CustomPaint),
    ),
  );
}

void main() {
  group('SeedIdentityPlaceholder', () {
    testWidgets('fills parent with source colors and default semantics',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 80,
            height: 80,
            child: SeedIdentityPlaceholder(),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(SeedIdentityPlaceholder)),
        const Size(80, 80),
      );
      expect(_backgroundOf(tester).color, SeedColors.light.palette.gray500);
      expect(find.bySemanticsLabel('Identity placeholder'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('renders person and business with source default identity',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 120,
            height: 80,
            child: SeedIdentityPlaceholder(),
          ),
        ),
      );
      final SeedIdentityPlaceholder defaultWidget =
          tester.widget<SeedIdentityPlaceholder>(
        find.byType(SeedIdentityPlaceholder),
      );
      expect(
        defaultWidget.identity,
        SeedIdentityPlaceholderIdentity.person,
      );
      expect(defaultWidget.decorative, isFalse);
      final CustomPainter personPainter = _paintOf(tester).painter!;
      expect(personPainter.shouldRepaint(personPainter), isFalse);
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 120,
            height: 80,
            child: SeedIdentityPlaceholder(
              identity: SeedIdentityPlaceholderIdentity.business,
            ),
          ),
        ),
      );
      final CustomPainter businessPainter = _paintOf(tester).painter!;
      expect(personPainter.shouldRepaint(businessPainter), isTrue);
      expect(businessPainter.shouldRepaint(businessPainter), isFalse);
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 120,
            height: 80,
            child: SeedIdentityPlaceholder(
              identity: SeedIdentityPlaceholderIdentity.person,
            ),
          ),
        ),
      );
      final CustomPainter secondPersonPainter = _paintOf(tester).painter!;
      expect(businessPainter.shouldRepaint(secondPersonPainter), isTrue);
      expect(personPainter.shouldRepaint(secondPersonPainter), isFalse);
    });

    testWidgets('uses source light and dark palette semantics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 60,
            height: 60,
            child: SeedIdentityPlaceholder(),
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(_backgroundOf(tester).color, SeedColors.dark.palette.gray500);
      final CustomPainter darkPainter = _paintOf(tester).painter!;

      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 60,
            height: 60,
            child: SeedIdentityPlaceholder(),
          ),
        ),
      );
      expect(_backgroundOf(tester).color, SeedColors.light.palette.gray500);
      final CustomPainter lightPainter = _paintOf(tester).painter!;
      expect(darkPainter.shouldRepaint(lightPainter), isFalse);
    });

    testWidgets('supports size color overrides and decorative semantics',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const SeedIdentityPlaceholder(
            width: 64,
            height: 48,
            decorative: true,
            backgroundColor: Color(0xFF112233),
            imageColor: Color(0xFF445566),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(SeedIdentityPlaceholder)),
        const Size(64, 48),
      );
      expect(_backgroundOf(tester).color, const Color(0xFF112233));
      expect(find.bySemanticsLabel('Identity placeholder'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(SeedIdentityPlaceholder),
          matching: find.byType(ExcludeSemantics),
        ),
        findsOneWidget,
      );
      final CustomPainter customPainter = _paintOf(tester).painter!;
      await tester.pumpWidget(
        _host(
          const SeedIdentityPlaceholder(
            width: 64,
            height: 48,
            decorative: true,
            backgroundColor: Color(0xFF112233),
            imageColor: Color(0xFF778899),
          ),
        ),
      );
      final CustomPainter changedPainter = _paintOf(tester).painter!;
      expect(customPainter.shouldRepaint(changedPainter), isTrue);
      await tester.pumpWidget(
        _host(
          const SeedIdentityPlaceholder(
            width: 64,
            height: 48,
            decorative: true,
            backgroundColor: Color(0xFF112233),
            imageColor: Color(0xFF778899),
          ),
        ),
      );
      expect(
        changedPainter.shouldRepaint(_paintOf(tester).painter!),
        isFalse,
      );
      handle.dispose();
    });

    testWidgets('supports custom semantic labels', (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 60,
            height: 60,
            child: SeedIdentityPlaceholder(semanticLabel: 'Profile picture'),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Profile picture'), findsOneWidget);
      expect(find.bySemanticsLabel('Identity placeholder'), findsNothing);
      handle.dispose();
    });
  });
}
