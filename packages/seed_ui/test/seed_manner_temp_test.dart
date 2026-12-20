import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:seed_ui/seed_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    themeAnimationDuration: Duration.zero,
    theme: theme ?? SeedTheme.light(),
    home: Scaffold(
      body: Center(child: child),
    ),
  );
}

Container _badgeContainer(WidgetTester tester) {
  final Finder finder = find.descendant(
    of: find.byType(SeedMannerTempBadge),
    matching: find.byWidgetPredicate(
      (Widget widget) => widget is Container && widget.decoration != null,
    ),
  );
  return tester.widget<Container>(finder);
}

void main() {
  group('seedMannerTempToLevel', () {
    test('maps source boundaries to ten levels', () {
      const List<(double, SeedMannerTempLevel)> cases =
          <(double, SeedMannerTempLevel)>[
        (double.negativeInfinity, SeedMannerTempLevel.l1),
        (12.5, SeedMannerTempLevel.l1),
        (29.999, SeedMannerTempLevel.l1),
        (30, SeedMannerTempLevel.l2),
        (35.999, SeedMannerTempLevel.l2),
        (36, SeedMannerTempLevel.l3),
        (36.499, SeedMannerTempLevel.l3),
        (36.5, SeedMannerTempLevel.l4),
        (36.999, SeedMannerTempLevel.l4),
        (37, SeedMannerTempLevel.l5),
        (39.999, SeedMannerTempLevel.l5),
        (40, SeedMannerTempLevel.l6),
        (44.999, SeedMannerTempLevel.l6),
        (45, SeedMannerTempLevel.l7),
        (54.999, SeedMannerTempLevel.l7),
        (55, SeedMannerTempLevel.l8),
        (64.999, SeedMannerTempLevel.l8),
        (65, SeedMannerTempLevel.l9),
        (79.999, SeedMannerTempLevel.l9),
        (80, SeedMannerTempLevel.l10),
        (double.infinity, SeedMannerTempLevel.l10),
      ];
      for (final (double temperature, SeedMannerTempLevel level) in cases) {
        expect(
          seedMannerTempToLevel(temperature),
          level,
          reason: '$temperature',
        );
      }
      expect(
        () => seedMannerTempToLevel(double.nan),
        throwsArgumentError,
      );
    });

    test('resolves source colors for every level in light and dark themes', () {
      final List<(Color, Color)> lightColors = <(Color, Color)>[
        (SeedColors.light.mannerTempL1Text, SeedColors.light.mannerTempL1Bg),
        (SeedColors.light.mannerTempL2Text, SeedColors.light.mannerTempL2Bg),
        (SeedColors.light.mannerTempL3Text, SeedColors.light.mannerTempL3Bg),
        (SeedColors.light.mannerTempL4Text, SeedColors.light.mannerTempL4Bg),
        (SeedColors.light.mannerTempL5Text, SeedColors.light.mannerTempL5Bg),
        (SeedColors.light.mannerTempL6Text, SeedColors.light.mannerTempL6Bg),
        (SeedColors.light.mannerTempL7Text, SeedColors.light.mannerTempL7Bg),
        (SeedColors.light.mannerTempL8Text, SeedColors.light.mannerTempL8Bg),
        (SeedColors.light.mannerTempL9Text, SeedColors.light.mannerTempL9Bg),
        (SeedColors.light.mannerTempL10Text, SeedColors.light.mannerTempL10Bg),
      ];
      final List<(Color, Color)> darkColors = <(Color, Color)>[
        (SeedColors.dark.mannerTempL1Text, SeedColors.dark.mannerTempL1Bg),
        (SeedColors.dark.mannerTempL2Text, SeedColors.dark.mannerTempL2Bg),
        (SeedColors.dark.mannerTempL3Text, SeedColors.dark.mannerTempL3Bg),
        (SeedColors.dark.mannerTempL4Text, SeedColors.dark.mannerTempL4Bg),
        (SeedColors.dark.mannerTempL5Text, SeedColors.dark.mannerTempL5Bg),
        (SeedColors.dark.mannerTempL6Text, SeedColors.dark.mannerTempL6Bg),
        (SeedColors.dark.mannerTempL7Text, SeedColors.dark.mannerTempL7Bg),
        (SeedColors.dark.mannerTempL8Text, SeedColors.dark.mannerTempL8Bg),
        (SeedColors.dark.mannerTempL9Text, SeedColors.dark.mannerTempL9Bg),
        (SeedColors.dark.mannerTempL10Text, SeedColors.dark.mannerTempL10Bg),
      ];
      for (final SeedMannerTempLevel level in SeedMannerTempLevel.values) {
        expect(
          level.textColor(SeedColors.light),
          lightColors[level.index].$1,
          reason: level.name,
        );
        expect(
          level.backgroundColor(SeedColors.light),
          lightColors[level.index].$2,
          reason: level.name,
        );
        expect(
          level.textColor(SeedColors.dark),
          darkColors[level.index].$1,
          reason: level.name,
        );
        expect(
          level.backgroundColor(SeedColors.dark),
          darkColors[level.index].$2,
          reason: level.name,
        );
      }
    });
  });

  group('SeedMannerTemp', () {
    testWidgets('renders source typography, label, and emote with source box',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedMannerTemp(temperature: 36.5)),
      );
      expect(find.text('36.5°C'), findsOneWidget);
      final Text text = tester.widget<Text>(find.text('36.5°C'));
      expect(text.style?.fontSize, 16);
      expect(text.style?.height, closeTo(22 / 16, 0.000001));
      expect(text.style?.fontWeight, FontWeight.w700);
      expect(
        text.style?.color,
        SeedColors.light.mannerTempL4Text,
      );
      expect(find.byIcon(Icons.sentiment_neutral), findsOneWidget);
      expect(
        tester.getSize(find.byIcon(Icons.sentiment_neutral)),
        const Size(32, 32),
      );
      final IconTheme iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.sentiment_neutral),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(iconTheme.data.size, 32);
      expect(iconTheme.data.color, SeedColors.light.mannerTempL4Text);
      expect(tester.getSize(find.byType(SeedMannerTemp)).height, 24);
      final double textWidth = tester.getSize(find.text('36.5°C')).width;
      expect(
        tester.getSize(find.byType(SeedMannerTemp)).width,
        closeTo(textWidth + 4 + 24, 0.01),
      );
    });

    testWidgets('formats integer and fractional temperatures', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_host(const SeedMannerTemp(temperature: 30)));
      expect(find.text('30°C'), findsOneWidget);
      await tester.pumpWidget(_host(const SeedMannerTemp(temperature: 36.0)));
      expect(find.text('36°C'), findsOneWidget);
      await tester.pumpWidget(_host(const SeedMannerTemp(temperature: -1.5)));
      expect(find.text('-1.5°C'), findsOneWidget);
      await tester.pumpWidget(_host(const SeedMannerTemp(temperature: 80)));
      expect(find.text('80°C'), findsOneWidget);
    });

    testWidgets('uses the level override and hides emote when requested', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const SeedMannerTemp(
            temperature: 12.5,
            level: SeedMannerTempLevel.l10,
            showEmote: false,
          ),
        ),
      );
      expect(find.text('12.5°C'), findsOneWidget);
      final Text text = tester.widget<Text>(find.text('12.5°C'));
      expect(text.style?.color, SeedColors.light.mannerTempL10Text);
      expect(find.byType(Icon), findsNothing);
      expect(
        tester.getSize(find.byType(SeedMannerTemp)).width,
        closeTo(tester.getSize(find.text('12.5°C')).width, 0.01),
      );
    });

    testWidgets('supports custom emote and dark theme tokens', (
      WidgetTester tester,
    ) async {
      const Key emoteKey = ValueKey<String>('custom-emote');
      await tester.pumpWidget(
        _host(
          const SeedMannerTemp(
            temperature: 80,
            emote: SizedBox(key: emoteKey, width: 16, height: 16),
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(find.byKey(emoteKey), findsOneWidget);
      expect(find.byIcon(Icons.sentiment_very_satisfied), findsNothing);
      final Text text = tester.widget<Text>(find.text('80°C'));
      expect(text.style?.color, SeedColors.dark.mannerTempL10Text);
      final IconTheme iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
                of: find.byKey(emoteKey), matching: find.byType(IconTheme))
            .first,
      );
      expect(iconTheme.data.color, SeedColors.dark.mannerTempL10Text);
    });

    testWidgets('exposes semantics for default and custom labels', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const SeedMannerTemp(temperature: 36.5)),
      );
      expect(find.bySemanticsLabel('36.5°C'), findsOneWidget);
      await tester.pumpWidget(
        _host(
          const SeedMannerTemp(
            temperature: 36.5,
            semanticLabel: '판매자 매너온도 36.5도',
          ),
        ),
      );
      expect(find.bySemanticsLabel('판매자 매너온도 36.5도'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('SeedMannerTempBadge', () {
    testWidgets('renders source defaults and badge metrics', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(const SeedMannerTempBadge(temperature: 12.5)),
      );
      expect(find.text('12.5°C'), findsOneWidget);
      final Text text = tester.widget<Text>(find.text('12.5°C'));
      expect(text.style?.fontSize, 11);
      expect(text.style?.height, closeTo(15 / 11, 0.000001));
      expect(text.style?.fontWeight, FontWeight.w700);
      expect(text.style?.color, SeedColors.light.mannerTempL1Text);
      expect(text.textAlign, TextAlign.start);
      final Container root = _badgeContainer(tester);
      expect(root.constraints!.minHeight, 20);
      expect(
        root.padding,
        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      );
      final BoxDecoration decoration = root.decoration! as BoxDecoration;
      expect(decoration.color, SeedColors.light.mannerTempL1Bg);
      expect(decoration.borderRadius, BorderRadius.circular(9999));
      expect(tester.getSize(find.byType(SeedMannerTempBadge)).height, 20);
      expect(
        tester.getSize(find.byType(SeedMannerTempBadge)).width,
        closeTo(tester.getSize(find.text('12.5°C')).width + 12, 0.01),
      );
    });

    testWidgets('renders every level with source light and dark colors', (
      WidgetTester tester,
    ) async {
      final List<(Color, Color)> lightColors = <(Color, Color)>[
        (SeedColors.light.mannerTempL1Text, SeedColors.light.mannerTempL1Bg),
        (SeedColors.light.mannerTempL2Text, SeedColors.light.mannerTempL2Bg),
        (SeedColors.light.mannerTempL3Text, SeedColors.light.mannerTempL3Bg),
        (SeedColors.light.mannerTempL4Text, SeedColors.light.mannerTempL4Bg),
        (SeedColors.light.mannerTempL5Text, SeedColors.light.mannerTempL5Bg),
        (SeedColors.light.mannerTempL6Text, SeedColors.light.mannerTempL6Bg),
        (SeedColors.light.mannerTempL7Text, SeedColors.light.mannerTempL7Bg),
        (SeedColors.light.mannerTempL8Text, SeedColors.light.mannerTempL8Bg),
        (SeedColors.light.mannerTempL9Text, SeedColors.light.mannerTempL9Bg),
        (SeedColors.light.mannerTempL10Text, SeedColors.light.mannerTempL10Bg),
      ];
      final List<(Color, Color)> darkColors = <(Color, Color)>[
        (SeedColors.dark.mannerTempL1Text, SeedColors.dark.mannerTempL1Bg),
        (SeedColors.dark.mannerTempL2Text, SeedColors.dark.mannerTempL2Bg),
        (SeedColors.dark.mannerTempL3Text, SeedColors.dark.mannerTempL3Bg),
        (SeedColors.dark.mannerTempL4Text, SeedColors.dark.mannerTempL4Bg),
        (SeedColors.dark.mannerTempL5Text, SeedColors.dark.mannerTempL5Bg),
        (SeedColors.dark.mannerTempL6Text, SeedColors.dark.mannerTempL6Bg),
        (SeedColors.dark.mannerTempL7Text, SeedColors.dark.mannerTempL7Bg),
        (SeedColors.dark.mannerTempL8Text, SeedColors.dark.mannerTempL8Bg),
        (SeedColors.dark.mannerTempL9Text, SeedColors.dark.mannerTempL9Bg),
        (SeedColors.dark.mannerTempL10Text, SeedColors.dark.mannerTempL10Bg),
      ];
      for (final SeedMannerTempLevel level in SeedMannerTempLevel.values) {
        await tester.pumpWidget(
          _host(
            SeedMannerTempBadge(
              temperature: 20,
              level: level,
            ),
          ),
        );
        final (Color lightText, Color lightBg) = lightColors[level.index];
        final BoxDecoration lightDecoration =
            _badgeContainer(tester).decoration! as BoxDecoration;
        expect(lightDecoration.color, lightBg, reason: level.name);
        expect(
          tester.widget<Text>(find.text('20°C')).style?.color,
          lightText,
          reason: level.name,
        );

        await tester.pumpWidget(
          _host(
            SeedMannerTempBadge(
              key: ValueKey<String>('dark-${level.name}'),
              temperature: 20,
              level: level,
            ),
            theme: SeedTheme.dark(),
          ),
        );
        await tester.pumpAndSettle();
        final (Color darkText, Color darkBg) = darkColors[level.index];
        final BoxDecoration darkDecoration =
            _badgeContainer(tester).decoration! as BoxDecoration;
        expect(darkDecoration.color, darkBg, reason: level.name);
        expect(
          tester.widget<Text>(find.text('20°C')).style?.color,
          darkText,
          reason: level.name,
        );
      }
    });

    testWidgets('exposes semantics and explicit level override', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const SeedMannerTempBadge(temperature: 65)),
      );
      expect(find.text('65°C'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('65°C')).style?.color,
        SeedColors.light.mannerTempL9Text,
      );
      expect(find.bySemanticsLabel('65°C'), findsOneWidget);
      await tester.pumpWidget(
        _host(
          const SeedMannerTempBadge(
            temperature: 65,
            level: SeedMannerTempLevel.l2,
            semanticLabel: '매너온도 65도',
          ),
        ),
      );
      expect(
        tester.widget<Text>(find.text('65°C')).style?.color,
        SeedColors.light.mannerTempL2Text,
      );
      expect(find.bySemanticsLabel('매너온도 65도'), findsOneWidget);
      semantics.dispose();
    });
  });
}
