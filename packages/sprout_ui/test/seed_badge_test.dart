import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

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
          child: Scaffold(body: Center(child: child)),
        );
      },
    ),
  );
}

Container rootContainer(WidgetTester tester) {
  final Finder finder = find.byWidgetPredicate(
    (Widget widget) => widget is Container && widget.decoration != null,
  );
  return tester.widget<Container>(finder);
}

BoxDecoration badgeDecoration(WidgetTester tester) {
  return rootContainer(tester).decoration! as BoxDecoration;
}

BoxBorder? badgeBorder(WidgetTester tester) {
  final Container root = rootContainer(tester);
  final BoxDecoration? foreground = root.foregroundDecoration as BoxDecoration?;
  return foreground?.border;
}

final List<(SeedBadgeTone, SeedBadgeVariant, Color?, Color, BoxBorder?)> cases =
    <(SeedBadgeTone, SeedBadgeVariant, Color?, Color, BoxBorder?)>[
  (
    SeedBadgeTone.neutral,
    SeedBadgeVariant.weak,
    SeedColors.light.bgNeutralWeak,
    SeedColors.light.fgNeutralMuted,
    null
  ),
  (
    SeedBadgeTone.neutral,
    SeedBadgeVariant.solid,
    SeedColors.light.palette.gray800,
    SeedColors.light.fgOnNeutralSolid,
    null
  ),
  (
    SeedBadgeTone.neutral,
    SeedBadgeVariant.outline,
    null,
    SeedColors.light.fgNeutralMuted,
    Border.all(color: SeedColors.light.strokeNeutralWeak, width: 1)
  ),
  (
    SeedBadgeTone.brand,
    SeedBadgeVariant.weak,
    SeedColors.light.bgBrandWeak,
    SeedColors.light.fgBrandContrast,
    null
  ),
  (
    SeedBadgeTone.brand,
    SeedBadgeVariant.solid,
    SeedColors.light.bgBrandSolid,
    SeedColors.light.fgOnBrandSolid,
    null
  ),
  (
    SeedBadgeTone.brand,
    SeedBadgeVariant.outline,
    null,
    SeedColors.light.fgBrand,
    Border.all(color: SeedColors.light.strokeBrandWeak, width: 1)
  ),
  (
    SeedBadgeTone.informative,
    SeedBadgeVariant.weak,
    SeedColors.light.bgInformativeWeak,
    SeedColors.light.fgInformativeContrast,
    null
  ),
  (
    SeedBadgeTone.informative,
    SeedBadgeVariant.solid,
    SeedColors.light.bgInformativeSolid,
    SeedColors.light.fgOnInformativeSolid,
    null
  ),
  (
    SeedBadgeTone.informative,
    SeedBadgeVariant.outline,
    null,
    SeedColors.light.fgInformative,
    Border.all(color: SeedColors.light.strokeInformativeWeak, width: 1)
  ),
  (
    SeedBadgeTone.positive,
    SeedBadgeVariant.weak,
    SeedColors.light.bgPositiveWeak,
    SeedColors.light.fgPositiveContrast,
    null
  ),
  (
    SeedBadgeTone.positive,
    SeedBadgeVariant.solid,
    SeedColors.light.bgPositiveSolid,
    SeedColors.light.fgOnPositiveSolid,
    null
  ),
  (
    SeedBadgeTone.positive,
    SeedBadgeVariant.outline,
    null,
    SeedColors.light.fgPositive,
    Border.all(color: SeedColors.light.strokePositiveWeak, width: 1)
  ),
  (
    SeedBadgeTone.warning,
    SeedBadgeVariant.weak,
    SeedColors.light.bgWarningWeak,
    SeedColors.light.fgWarningContrast,
    null
  ),
  (
    SeedBadgeTone.warning,
    SeedBadgeVariant.solid,
    SeedColors.light.bgWarningSolid,
    SeedColors.light.fgOnWarningSolid,
    null
  ),
  (
    SeedBadgeTone.warning,
    SeedBadgeVariant.outline,
    null,
    SeedColors.light.fgWarning,
    Border.all(color: SeedColors.light.strokeWarningWeak, width: 1)
  ),
  (
    SeedBadgeTone.critical,
    SeedBadgeVariant.weak,
    SeedColors.light.bgCriticalWeak,
    SeedColors.light.fgCriticalContrast,
    null
  ),
  (
    SeedBadgeTone.critical,
    SeedBadgeVariant.solid,
    SeedColors.light.bgCriticalSolid,
    SeedColors.light.fgOnCriticalSolid,
    null
  ),
  (
    SeedBadgeTone.critical,
    SeedBadgeVariant.outline,
    null,
    SeedColors.light.fgCritical,
    Border.all(color: SeedColors.light.strokeCriticalWeak, width: 1)
  ),
];

void main() {
  group('SeedBadge', () {
    test('rejects prefix together with action', () {
      expect(
        () => SeedBadge(
          label: 'X',
          prefix: const SizedBox(),
          action: const SizedBox(),
        ),
        throwsAssertionError,
      );
    });

    testWidgets('renders the label with source defaults',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedBadge(label: 'New')));
      expect(find.text('New'), findsOneWidget);
      final Text label = tester.widget<Text>(find.text('New'));
      expect(label.style?.fontSize, 11);
      expect(label.style?.height, closeTo(15 / 11, 0.000001));
      expect(label.style?.fontWeight, FontWeight.w700);
      expect(label.style?.color, SeedColors.light.fgOnNeutralSolid);
      final BoxDecoration box = badgeDecoration(tester);
      expect(box.color, SeedColors.light.palette.gray800);
      expect(badgeBorder(tester), isNull);
      expect(box.borderRadius, BorderRadius.circular(4));
      final Container root = rootContainer(tester);
      expect(root.constraints!.minHeight, 20);
      expect(
        root.padding,
        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      );
    });

    testWidgets('renders every size with source metrics',
        (WidgetTester tester) async {
      for (final SeedBadgeSize size in SeedBadgeSize.values) {
        await tester.pumpWidget(_host(SeedBadge(label: size.name, size: size)));
        final Container root = rootContainer(tester);
        expect(
          root.constraints!.minHeight,
          size == SeedBadgeSize.medium ? 20 : 24,
          reason: size.name,
        );
        expect(
          root.padding,
          size == SeedBadgeSize.medium
              ? const EdgeInsets.symmetric(horizontal: 6, vertical: 2)
              : const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          reason: size.name,
        );
        final BoxDecoration box = badgeDecoration(tester);
        expect(
          box.borderRadius,
          BorderRadius.circular(size == SeedBadgeSize.medium ? 4 : 6),
          reason: size.name,
        );
        final Text label = tester.widget<Text>(find.text(size.name));
        expect(
          label.style?.fontSize,
          size == SeedBadgeSize.medium ? 11 : 12,
          reason: size.name,
        );
        if (size == SeedBadgeSize.medium) {
          expect(label.style?.height, closeTo(15 / 11, 0.000001),
              reason: size.name);
        } else {
          expect(label.style?.height, closeTo(16 / 12, 0.000001),
              reason: size.name);
        }
      }
    });

    testWidgets('renders every tone and variant with source colors',
        (WidgetTester tester) async {
      for (final entry in cases) {
        await tester.pumpWidget(
          _host(SeedBadge(label: 'X', tone: entry.$1, variant: entry.$2)),
        );
        final BoxDecoration box = badgeDecoration(tester);
        expect(box.color, entry.$3, reason: '${entry.$1}-${entry.$2}');
        expect(badgeBorder(tester), entry.$5,
            reason: '${entry.$1}-${entry.$2}');
        final Text label = tester.widget<Text>(find.text('X'));
        expect(label.style?.color, entry.$4, reason: '${entry.$1}-${entry.$2}');
        expect(
          label.style?.fontWeight,
          entry.$2 == SeedBadgeVariant.weak ? FontWeight.w500 : FontWeight.w700,
          reason: '${entry.$1}-${entry.$2}',
        );
      }
    });

    testWidgets('renders the prefix before the label',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(SeedBadge(label: 'New', prefix: const Icon(Icons.add, size: 12))),
      );
      expect(tester.getSize(find.byType(Icon)), const Size(12, 12));
      final List<IconTheme> iconThemes = tester
          .widgetList<IconTheme>(
            find.ancestor(
                of: find.byType(Icon), matching: find.byType(IconTheme)),
          )
          .toList();
      expect(iconThemes, isNotEmpty);
      expect(
        iconThemes.map((IconTheme theme) => theme.data.color),
        contains(SeedColors.light.fgOnNeutralSolid),
      );
      final double iconRight = tester.getTopRight(find.byType(Icon)).dx;
      final double labelLeft = tester.getTopLeft(find.text('New')).dx;
      expect(labelLeft - iconRight, closeTo(2, 0.01));
      await tester.pumpWidget(
        _host(
          SeedBadge(
            label: 'New',
            size: SeedBadgeSize.large,
            prefix: const Icon(Icons.add, size: 14),
          ),
        ),
      );
      expect(tester.getSize(find.byType(Icon)), const Size(14, 14));
    });

    testWidgets('sizes prefix and action icons from slot metrics by default',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedBadge(
            label: 'New',
            prefix: Icon(Icons.star_outline),
          ),
        ),
      );
      expect(tester.getSize(find.byType(Icon)), const Size(12, 12));
      final IconTheme prefixTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byType(Icon),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(prefixTheme.data.size, 12);
      expect(prefixTheme.data.color, SeedColors.light.fgOnNeutralSolid);
      expect(
        tester.getTopLeft(find.text('New')).dx -
            tester.getTopRight(find.byType(Icon)).dx,
        closeTo(2, 0.01),
      );

      await tester.pumpWidget(
        _host(
          const SeedBadge(
            label: 'Large',
            size: SeedBadgeSize.large,
            prefix: Icon(Icons.star_outline),
          ),
        ),
      );
      expect(tester.getSize(find.byType(Icon)), const Size(14, 14));
      expect(
        tester.getTopLeft(find.text('Large')).dx -
            tester.getTopRight(find.byType(Icon)).dx,
        closeTo(2, 0.01),
      );

      await tester.pumpWidget(
        _host(
          SeedBadge(
            label: 'Help',
            action: const Icon(Icons.help),
            onAction: () {},
          ),
        ),
      );
      expect(tester.getSize(find.byType(Icon)), const Size(12, 12));
      final IconTheme actionTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byType(Icon),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(actionTheme.data.size, 12);
      expect(
        tester.getTopLeft(find.byType(Icon)).dx -
            tester.getTopRight(find.text('Help')).dx,
        closeTo(2, 0.01),
      );
    });

    testWidgets('renders the action after the label',
        (WidgetTester tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          SeedBadge(
            label: 'New',
            action: const Icon(Icons.help, size: 12),
            onAction: () => taps++,
          ),
        ),
      );
      final SeedPressSurface surface =
          tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
      expect(surface.minWidth, 12);
      expect(surface.minHeight, 12);
      expect(surface.isButton, isTrue);
      expect(surface.onTap, isNotNull);
      await tester.tap(find.byType(Icon));
      await tester.pump();
      expect(taps, 1);
      final double labelRight = tester.getTopRight(find.text('New')).dx;
      final double actionLeft = tester.getTopLeft(find.byType(Icon)).dx;
      expect(actionLeft - labelRight, closeTo(2, 0.01));
    });

    testWidgets('uses dark theme tokens', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedBadge(
            label: 'New',
            tone: SeedBadgeTone.brand,
            variant: SeedBadgeVariant.weak,
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final BoxDecoration box = badgeDecoration(tester);
      expect(box.color, SeedColors.dark.bgBrandWeak);
      final Text label = tester.widget<Text>(find.text('New'));
      expect(label.style?.color, SeedColors.dark.fgBrandContrast);
    });
  });
}
