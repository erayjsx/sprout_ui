import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:seed_ui/seed_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
  double width = 800,
  bool disableAnimations = false,
}) {
  final ThemeData resolvedTheme = theme ?? SeedTheme.light();
  return MaterialApp(
    key: ValueKey<Brightness>(resolvedTheme.brightness),
    debugShowCheckedModeBanner: false,
    theme: resolvedTheme,
    themeAnimationDuration: Duration.zero,
    home: Builder(
      builder: (BuildContext context) {
        final MediaQueryData media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(disableAnimations: disableAnimations),
          child: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: width, child: child),
            ),
          ),
        );
      },
    ),
  );
}

const SeedProgressBoardComponent _singleComponent = SeedProgressBoardComponent(
  id: 'action-button',
  name: 'Action Button',
  url: 'seed.design/action-button',
  platforms: <SeedProgressBoardPlatform, SeedProgressBoardPlatformState>{
    SeedProgressBoardPlatform.figma: SeedProgressBoardPlatformState(
      status: SeedProgressBoardStatus.ready,
      url: 'figma.design/action-button',
      note: 'Figma note',
    ),
    SeedProgressBoardPlatform.react: SeedProgressBoardPlatformState(
      status: SeedProgressBoardStatus.inProgress,
      url: 'react.design/action-button',
      note: '작업 중',
    ),
    SeedProgressBoardPlatform.lynx: SeedProgressBoardPlatformState(
      status: SeedProgressBoardStatus.notReady,
    ),
    SeedProgressBoardPlatform.ios: SeedProgressBoardPlatformState(
      status: SeedProgressBoardStatus.deprecated,
    ),
    SeedProgressBoardPlatform.android: SeedProgressBoardPlatformState(
      status: SeedProgressBoardStatus.notPlanned,
    ),
  },
);

const SeedProgressBoardComponent _partialComponent = SeedProgressBoardComponent(
  id: 'checkbox',
  name: 'Checkbox',
  platforms: <SeedProgressBoardPlatform, SeedProgressBoardPlatformState>{
    SeedProgressBoardPlatform.figma: SeedProgressBoardPlatformState(
      status: SeedProgressBoardStatus.ready,
    ),
    SeedProgressBoardPlatform.react: SeedProgressBoardPlatformState(
      status: SeedProgressBoardStatus.ready,
    ),
    SeedProgressBoardPlatform.ios: SeedProgressBoardPlatformState(
      status: SeedProgressBoardStatus.notReady,
    ),
  },
);

List<SeedBadge> _badges(WidgetTester tester) {
  return tester.widgetList<SeedBadge>(find.byType(SeedBadge)).toList();
}

Color? _badgeBackground(WidgetTester tester, int index) {
  final Finder badgeFinder = find.byType(SeedBadge).at(index);
  final Container container = tester.widget<Container>(
    find.descendant(of: badgeFinder, matching: find.byType(Container)).first,
  );
  final BoxDecoration decoration = container.decoration! as BoxDecoration;
  return decoration.color;
}

void main() {
  group('SeedProgressBoard', () {
    test('exposes source platform labels and status mappings', () {
      expect(
        SeedProgressBoardPlatform.values
            .map((SeedProgressBoardPlatform platform) => platform.label)
            .toList(),
        <String>['Figma', 'React', 'Lynx', 'iOS', 'Android'],
      );
      expect(
        SeedProgressBoardStatus.values
            .map((SeedProgressBoardStatus status) => status.label)
            .toList(),
        <String>[
          'Done',
          'In Progress',
          'Not Ready',
          'Deprecated',
          'Not Planned',
        ],
      );
      expect(
        SeedProgressBoardStatus.values
            .map((SeedProgressBoardStatus status) => status.tone)
            .toList(),
        <SeedBadgeTone>[
          SeedBadgeTone.positive,
          SeedBadgeTone.warning,
          SeedBadgeTone.neutral,
          SeedBadgeTone.neutral,
          SeedBadgeTone.neutral,
        ],
      );
    });

    testWidgets('renders header columns and source status badges',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedProgressBoard(components: <SeedProgressBoardComponent>[
            _singleComponent,
          ]),
        ),
      );
      expect(find.text('Component'), findsOneWidget);
      for (final String label in <String>[
        'Figma',
        'React',
        'Lynx',
        'iOS',
        'Android',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('Action Button'), findsOneWidget);
      final Text header = tester.widget<Text>(find.text('Component'));
      expect(header.style?.fontSize, 14);
      expect(header.style?.height, closeTo(19 / 14, 0.000001));
      expect(header.style?.fontWeight, FontWeight.w500);
      expect(header.style?.color, SeedColors.light.fgNeutral);
      double lastX = -1;
      for (final String label in <String>[
        'Component',
        'Figma',
        'React',
        'Lynx',
        'iOS',
        'Android',
      ]) {
        final double x = tester.getTopLeft(find.text(label)).dx;
        expect(x, greaterThan(lastX), reason: label);
        lastX = x;
      }
      final List<SeedBadge> badges = _badges(tester);
      expect(badges.length, 5);
      expect(
        badges.map((SeedBadge badge) => badge.label).toList(),
        <String>[
          'Done',
          'In Progress',
          'Not Ready',
          'Deprecated',
          'Not Planned',
        ],
      );
      expect(
        badges.map((SeedBadge badge) => badge.tone).toList(),
        <SeedBadgeTone>[
          SeedBadgeTone.positive,
          SeedBadgeTone.warning,
          SeedBadgeTone.neutral,
          SeedBadgeTone.neutral,
          SeedBadgeTone.neutral,
        ],
      );
      for (final SeedBadge badge in badges) {
        expect(badge.variant, SeedBadgeVariant.weak);
        expect(badge.size, SeedBadgeSize.large);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders table border and cell metrics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedProgressBoard(components: <SeedProgressBoardComponent>[
            _singleComponent,
          ]),
        ),
      );
      final SeedColors colors = SeedColors.light;
      final Iterable<AnimatedContainer> containers =
          tester.widgetList<AnimatedContainer>(
        find.descendant(
          of: find.byType(SeedProgressBoard),
          matching: find.byType(AnimatedContainer),
        ),
      );
      int headerCells = 0;
      int rowCells = 0;
      bool foundStickyHeader = false;
      bool foundBorder = false;
      for (final AnimatedContainer container in containers) {
        final Decoration? decoration = container.decoration;
        if (decoration is BoxDecoration) {
          final BoxBorder? border = decoration.border;
          if (border is Border &&
              border.bottom.color == colors.strokeNeutralMuted &&
              border.bottom.width == 1) {
            foundBorder = true;
          }
          if (container.constraints?.maxHeight == 39) {
            headerCells++;
            if (container.alignment == Alignment.centerLeft &&
                decoration.color == colors.bgLayer) {
              foundStickyHeader = true;
            }
          }
          if (container.constraints?.maxHeight == 48) {
            rowCells++;
          }
        }
      }
      expect(headerCells, 6);
      expect(rowCells, 2);
      expect(foundStickyHeader, isTrue);
      expect(foundBorder, isTrue);
    });

    testWidgets('renders partial platform data and plain component names',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedProgressBoard(components: <SeedProgressBoardComponent>[
            _partialComponent,
          ]),
        ),
      );
      expect(find.text('Checkbox'), findsOneWidget);
      final Text name = tester.widget<Text>(find.text('Checkbox'));
      expect(name.style?.color, SeedColors.light.fgNeutral);
      expect(name.style?.fontWeight, FontWeight.w500);
      final List<SeedBadge> badges = _badges(tester);
      expect(badges.length, 3);
      expect(
        badges.map((SeedBadge badge) => badge.label).toList(),
        <String>['Done', 'Done', 'Not Ready'],
      );
      expect(find.byIcon(Icons.arrow_forward), findsNothing);
      expect(find.byType(Tooltip), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('supports custom platform subset', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedProgressBoard(
            components: <SeedProgressBoardComponent>[_singleComponent],
            platforms: <SeedProgressBoardPlatform>[
              SeedProgressBoardPlatform.figma,
              SeedProgressBoardPlatform.ios,
            ],
          ),
        ),
      );
      expect(find.text('Figma'), findsOneWidget);
      expect(find.text('iOS'), findsOneWidget);
      expect(find.text('React'), findsNothing);
      expect(find.text('Lynx'), findsNothing);
      expect(find.text('Android'), findsNothing);
      expect(_badges(tester).map((SeedBadge badge) => badge.label).toList(),
          <String>['Done', 'Deprecated']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows empty state message and semantics',
        (WidgetTester tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const SeedProgressBoard(
            components: <SeedProgressBoardComponent>[],
            semanticLabel: '진행 보드',
          ),
        ),
      );
      expect(find.text('컴포넌트 데이터가 없습니다.'), findsOneWidget);
      expect(find.byType(SeedBadge), findsNothing);
      expect(find.bySemanticsLabel('진행 보드'), findsOneWidget);
      await tester.pumpWidget(
        _host(
          const SeedProgressBoard(
            components: <SeedProgressBoardComponent>[],
            emptyMessage: '비어 있음',
          ),
        ),
      );
      expect(find.text('비어 있음'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('handles hover styling and link callbacks',
        (WidgetTester tester) async {
      final List<String> tappedUrls = <String>[];
      await tester.pumpWidget(
        _host(
          SeedProgressBoard(
            components: const <SeedProgressBoardComponent>[_singleComponent],
            onUrlTap: tappedUrls.add,
          ),
        ),
      );
      expect(find.byIcon(Icons.arrow_forward), findsNWidgets(2));
      final List<AnimatedOpacity> initialOpacity = tester
          .widgetList<AnimatedOpacity>(find.byType(AnimatedOpacity))
          .toList();
      expect(initialOpacity.every((AnimatedOpacity item) => item.opacity == 0),
          isTrue);
      final Text initialName = tester.widget<Text>(find.text('Action Button'));
      expect(initialName.style?.color, SeedColors.light.fgBrand);
      expect(initialName.style?.decoration, TextDecoration.none);

      final TestGesture gesture = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.text('Action Button')));
      await tester.pumpAndSettle();
      final Text hoveredName = tester.widget<Text>(find.text('Action Button'));
      expect(hoveredName.style?.decoration, TextDecoration.underline);
      final Iterable<AnimatedOpacity> hoveredOpacity =
          tester.widgetList<AnimatedOpacity>(find.byType(AnimatedOpacity));
      expect(hoveredOpacity.every((AnimatedOpacity item) => item.opacity == 1),
          isTrue);
      int hoveredCells = 0;
      for (final AnimatedContainer container in tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))) {
        final Decoration? decoration = container.decoration;
        if (decoration is BoxDecoration &&
            decoration.color == SeedColors.light.bgNeutralWeak) {
          hoveredCells++;
        }
      }
      expect(hoveredCells, greaterThanOrEqualTo(2));

      await tester.tap(find.text('Action Button'));
      await tester.pump();
      expect(tappedUrls.last, 'seed.design/action-button');
      await tester.tap(find.text('In Progress'));
      await tester.pump();
      expect(tappedUrls.last, 'react.design/action-button');
      await tester.tap(find.text('Done'));
      await tester.pump();
      expect(tappedUrls.last, 'figma.design/action-button');
    });

    testWidgets('exposes tap actions on link semantics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedProgressBoard(
            components: const <SeedProgressBoardComponent>[_singleComponent],
            onUrlTap: (_) {},
          ),
        ),
      );
      final List<Semantics> semantics =
          tester.widgetList<Semantics>(find.byType(Semantics)).toList();
      final Semantics nameLink = semantics.firstWhere(
        (Semantics item) =>
            item.properties.link == true &&
            item.properties.label == 'Action Button',
      );
      expect(nameLink.properties.onTap, isNotNull);
      final Semantics statusLink = semantics.firstWhere(
        (Semantics item) =>
            item.properties.link == true && item.properties.label == 'Done',
      );
      expect(statusLink.properties.onTap, isNotNull);
    });

    testWidgets('shows note tooltip and note semantics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedProgressBoard(components: <SeedProgressBoardComponent>[
            _singleComponent,
          ]),
        ),
      );
      expect(find.byType(Tooltip), findsNWidgets(2));
      final List<Tooltip> tooltips =
          tester.widgetList<Tooltip>(find.byType(Tooltip)).toList();
      expect(
        tooltips.map((Tooltip tooltip) => tooltip.message).toList(),
        <String>['Figma note', '작업 중'],
      );
      final Iterable<Semantics> semantics = tester.widgetList<Semantics>(
        find.descendant(
          of: find.byType(SeedProgressBoard),
          matching: find.byType(Semantics),
        ),
      );
      expect(
        semantics.any((Semantics item) =>
            item.properties.label == '비고 보기' && item.properties.button == true),
        isTrue,
      );
      expect(find.byIcon(Icons.info_outline), findsNWidgets(2));
      for (final Icon icon
          in tester.widgetList<Icon>(find.byIcon(Icons.info_outline))) {
        expect(icon.size, 16);
        expect(icon.color, SeedColors.light.fgNeutralMuted);
      }
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse
          .moveTo(tester.getCenter(find.byIcon(Icons.info_outline).first));
      await tester.pump();
      expect(
        tester.widget<Icon>(find.byIcon(Icons.info_outline).first).color,
        SeedColors.light.fgNeutral,
      );
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(
        tester.widget<Icon>(find.byIcon(Icons.info_outline).first).color,
        SeedColors.light.fgNeutralMuted,
      );
    });

    testWidgets('scrolls platform columns while first column stays sticky',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedProgressBoard(components: <SeedProgressBoardComponent>[
            _singleComponent,
          ]),
          width: 320,
        ),
      );
      expect(tester.takeException(), isNull);
      final Finder scrollFinder = find.byType(SingleChildScrollView);
      expect(scrollFinder, findsOneWidget);
      final SingleChildScrollView scroll =
          tester.widget<SingleChildScrollView>(scrollFinder);
      expect(scroll.scrollDirection, Axis.horizontal);
      final Offset nameBefore = tester.getTopLeft(find.text('Action Button'));
      final Offset figmaBefore = tester.getTopLeft(find.text('Figma'));
      await tester.drag(scrollFinder, const Offset(-120, 0));
      await tester.pumpAndSettle();
      final Offset nameAfter = tester.getTopLeft(find.text('Action Button'));
      final Offset figmaAfter = tester.getTopLeft(find.text('Figma'));
      expect(nameAfter.dx, closeTo(nameBefore.dx, 0.001));
      expect(figmaAfter.dx, lessThan(figmaBefore.dx));
      expect(tester.takeException(), isNull);
    });

    testWidgets('applies dark theme colors and semantic headers',
        (WidgetTester tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const SeedProgressBoard(
            components: <SeedProgressBoardComponent>[_singleComponent],
            semanticLabel: '진행 상황',
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedColors colors = SeedColors.dark;
      final Text header = tester.widget<Text>(find.text('Component'));
      expect(header.style?.color, colors.fgNeutral);
      final Text name = tester.widget<Text>(find.text('Action Button'));
      expect(name.style?.color, colors.fgBrand);
      expect(_badgeBackground(tester, 0), colors.bgPositiveWeak);
      expect(find.bySemanticsLabel('진행 상황'), findsOneWidget);
      final Iterable<Semantics> headerSemantics = tester.widgetList<Semantics>(
        find.descendant(
          of: find.byType(SeedProgressBoard),
          matching: find.byType(Semantics),
        ),
      );
      expect(
        headerSemantics
            .where(
              (Semantics item) => item.properties.header == true,
            )
            .length,
        6,
      );
      final Iterable<Semantics> linkSemantics = tester.widgetList<Semantics>(
        find.descendant(
          of: find.byType(SeedProgressBoard),
          matching: find.byType(Semantics),
        ),
      );
      expect(
        linkSemantics.any((Semantics item) =>
            item.properties.link == true &&
            item.properties.label == 'Action Button'),
        isTrue,
      );
      semantics.dispose();
    });

    testWidgets('handles missing url callback and reduced motion',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedProgressBoard(
            components: <SeedProgressBoardComponent>[_singleComponent],
          ),
          disableAnimations: true,
        ),
      );
      final List<AnimatedOpacity> opacity = tester
          .widgetList<AnimatedOpacity>(find.byType(AnimatedOpacity))
          .toList();
      expect(
        opacity.every((AnimatedOpacity item) => item.duration == Duration.zero),
        isTrue,
      );
      final List<AnimatedContainer> containers = tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .toList();
      expect(
        containers.every(
          (AnimatedContainer item) => item.duration == Duration.zero,
        ),
        isTrue,
      );
      await tester.tap(find.text('Action Button'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
