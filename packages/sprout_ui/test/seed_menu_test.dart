import 'dart:ui' show PointerDeviceKind, SemanticsRole;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget body, {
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
          child: Scaffold(body: body),
        );
      },
    ),
  );
}

Material _menuMaterial(WidgetTester tester) {
  final Iterable<Material> materials = tester.widgetList<Material>(
    find.byType(Material),
  );
  for (final Material material in materials) {
    if (material.shape is RoundedRectangleBorder &&
        material.color != null &&
        material.clipBehavior == Clip.antiAlias &&
        (material.color == SeedColors.light.bgLayerFloating ||
            material.color == SeedColors.dark.bgLayerFloating)) {
      return material;
    }
  }
  throw StateError('Menu material not found');
}

SeedPressSurface _itemSurface(WidgetTester tester, String label) {
  final Finder finder = find
      .ancestor(
        of: find.text(label),
        matching: find.byType(SeedPressSurface),
      )
      .first;
  return tester.widget<SeedPressSurface>(finder);
}

Finder _itemSurfaceFinder(WidgetTester tester, String label) {
  return find
      .ancestor(
        of: find.text(label),
        matching: find.byType(SeedPressSurface),
      )
      .first;
}

Color? _surfaceColor(WidgetTester tester, Finder surfaceFinder) {
  final AnimatedContainer container = tester.widget<AnimatedContainer>(
    find
        .descendant(of: surfaceFinder, matching: find.byType(AnimatedContainer))
        .first,
  );
  final Decoration? decoration = container.decoration;
  return decoration is BoxDecoration ? decoration.color : null;
}

List<Transform> _surfaceTransforms(WidgetTester tester, Finder surfaceFinder) {
  return tester
      .widgetList<Transform>(
        find.descendant(of: surfaceFinder, matching: find.byType(Transform)),
      )
      .toList();
}

void main() {
  group('SeedMenu presentation', () {
    testWidgets('renders source-backed surface, groups, dividers, and items',
        (WidgetTester tester) async {
      final List<(bool, SeedMenuOpenChangeReason)> changes =
          <(bool, SeedMenuOpenChangeReason)>[];
      int addTaps = 0;
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              semanticLabel: 'Actions menu',
              triggerSemanticLabel: 'Open actions',
              trigger: const Text('Open'),
              onOpenChange: (bool open, SeedMenuOpenChangeReason reason) {
                changes.add((open, reason));
              },
              groups: <Widget>[
                SeedMenuGroup(
                  label: '작업',
                  children: <Widget>[
                    SeedMenuItem(
                      label: '추가',
                      description: '내 라이브러리에 추가합니다',
                      prefixIcon: const Icon(Icons.add),
                      suffixIcon: const Icon(Icons.chevron_right),
                      selected: true,
                      semanticLabel: 'Add item',
                      onTap: () => addTaps++,
                    ),
                    const SeedMenuItem(
                      label: '삭제',
                      tone: SeedMenuTone.critical,
                      prefixIcon: Icon(Icons.delete_outline),
                    ),
                    const SeedMenuItem(
                      label: '수정',
                      description: '현재 항목을 수정합니다',
                      prefixIcon: Icon(Icons.edit),
                      enabled: false,
                    ),
                  ],
                ),
                const SeedMenuGroup(
                  children: <Widget>[
                    SeedMenuItem(label: '공유'),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('추가'), findsNothing);
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics && widget.properties.expanded == true,
        ),
        findsNothing,
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(changes, <(bool, SeedMenuOpenChangeReason)>[
        (true, SeedMenuOpenChangeReason.trigger),
      ]);
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics && widget.properties.expanded == true,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics &&
              widget.properties.label == 'Actions menu' &&
              widget.properties.role == SemanticsRole.menu,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics &&
              widget.properties.label == 'Open actions' &&
              widget.properties.button == true,
        ),
        findsOneWidget,
      );

      final Material material = _menuMaterial(tester);
      expect(material.color, SeedColors.light.bgLayerFloating);
      expect(material.clipBehavior, Clip.antiAlias);
      final RoundedRectangleBorder shape =
          material.shape! as RoundedRectangleBorder;
      expect(
        shape.borderRadius,
        BorderRadius.circular(SeedRadii.standard.r5),
      );
      expect(tester.getSize(find.byWidget(material)).width, 240);

      final DecoratedBox shadowBox = tester.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.byWidget(material),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final BoxDecoration shadowDecoration =
          shadowBox.decoration as BoxDecoration;
      expect(shadowDecoration.borderRadius,
          BorderRadius.circular(SeedRadii.standard.r5));
      expect(shadowDecoration.boxShadow, hasLength(1));
      final BoxShadow shadow = shadowDecoration.boxShadow!.single;
      expect(shadow.color, const Color(0x1F000000));
      expect(shadow.offset, const Offset(0, 4));
      expect(shadow.blurRadius, 16);
      expect(shadow.spreadRadius, 0);

      final SingleChildScrollView scroll = tester.widget<SingleChildScrollView>(
        find
            .descendant(
              of: find.byWidget(material),
              matching: find.byType(SingleChildScrollView),
            )
            .first,
      );
      expect(scroll.padding, const EdgeInsets.symmetric(vertical: 8));

      final Text groupLabel = tester.widget<Text>(find.text('작업'));
      expect(groupLabel.style?.fontSize, 14);
      expect(groupLabel.style?.height, closeTo(19 / 14, 0.000001));
      expect(groupLabel.style?.fontWeight, FontWeight.w500);
      expect(groupLabel.style?.color, SeedColors.light.fgNeutralSubtle);
      final Padding groupLabelPadding = tester.widget<Padding>(
        find
            .ancestor(of: find.text('작업'), matching: find.byType(Padding))
            .first,
      );
      expect(
        groupLabelPadding.padding,
        const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics && widget.properties.label == '작업',
        ),
        findsOneWidget,
      );

      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is ColoredBox &&
              widget.color == SeedColors.light.strokeNeutralMuted,
        ),
        findsOneWidget,
      );
      final SizedBox divider = tester.widget<SizedBox>(
        find
            .ancestor(
              of: find.byWidgetPredicate(
                (Widget widget) =>
                    widget is ColoredBox &&
                    widget.color == SeedColors.light.strokeNeutralMuted,
              ),
              matching: find.byType(SizedBox),
            )
            .first,
      );
      expect(divider.height, 1);
      final Padding dividerPadding = tester.widget<Padding>(
        find
            .ancestor(
              of: find.byWidgetPredicate(
                (Widget widget) =>
                    widget is ColoredBox &&
                    widget.color == SeedColors.light.strokeNeutralMuted,
              ),
              matching: find.byType(Padding),
            )
            .first,
      );
      expect(
        dividerPadding.padding,
        const EdgeInsets.symmetric(horizontal: 16),
      );

      final Text addLabel = tester.widget<Text>(find.text('추가'));
      expect(addLabel.style?.fontSize, 16);
      expect(addLabel.style?.height, closeTo(22 / 16, 0.000001));
      expect(addLabel.style?.fontWeight, FontWeight.w400);
      expect(addLabel.style?.color, SeedColors.light.fgNeutral);

      final Text addDescription =
          tester.widget<Text>(find.text('내 라이브러리에 추가합니다'));
      expect(addDescription.style?.fontSize, 13);
      expect(addDescription.style?.height, closeTo(18 / 13, 0.000001));
      expect(addDescription.style?.fontWeight, FontWeight.w400);
      expect(addDescription.style?.color, SeedColors.light.fgNeutralSubtle);

      final SeedPressSurface addSurface = _itemSurface(tester, '추가');
      expect(addSurface.backgroundColor, SeedColors.light.bgTransparent);
      expect(
        addSurface.pressedBackgroundColor,
        SeedColors.light.bgTransparentPressed,
      );
      expect(
        addSurface.borderRadius,
        BorderRadius.circular(SeedRadii.standard.r3),
      );
      expect(
        addSurface.padding,
        const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      );
      expect(addSurface.isButton, isTrue);
      expect(addSurface.cursor, SystemMouseCursors.click);
      final Padding outerItemPadding = tester.widget<Padding>(
        find
            .ancestor(
              of: _itemSurfaceFinder(tester, '추가'),
              matching: find.byType(Padding),
            )
            .first,
      );
      expect(
        outerItemPadding.padding,
        const EdgeInsets.symmetric(horizontal: 8),
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics &&
              widget.properties.selected == true &&
              widget.properties.label == 'Add item' &&
              widget.properties.button == true,
        ),
        findsNothing,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics && widget.properties.selected == true,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics &&
              widget.properties.label == 'Add item' &&
              widget.properties.button == true,
        ),
        findsOneWidget,
      );

      expect(
        tester.getSize(find
            .ancestor(
              of: find.byIcon(Icons.add),
              matching: find.byType(SizedBox),
            )
            .first),
        const Size(22, 22),
      );
      final IconTheme prefixTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.add),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(prefixTheme.data.size, 22);
      expect(prefixTheme.data.color, SeedColors.light.fgNeutral);
      expect(
        tester.getSize(find
            .ancestor(
              of: find.byIcon(Icons.chevron_right),
              matching: find.byType(SizedBox),
            )
            .first),
        const Size(18, 18),
      );
      final IconTheme suffixTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.chevron_right),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(suffixTheme.data.size, 18);
      expect(suffixTheme.data.color, SeedColors.light.fgNeutral);

      expect(
        tester.widget<Text>(find.text('삭제')).style?.color,
        SeedColors.light.fgCritical,
      );
      expect(
        tester
            .widget<IconTheme>(
              find
                  .ancestor(
                    of: find.byIcon(Icons.delete_outline),
                    matching: find.byType(IconTheme),
                  )
                  .first,
            )
            .data
            .color,
        SeedColors.light.fgCritical,
      );

      final SeedPressSurface disabledSurface = _itemSurface(tester, '수정');
      expect(disabledSurface.enabled, isFalse);
      expect(disabledSurface.onTap, isNull);
      expect(disabledSurface.cursor, SystemMouseCursors.forbidden);
      expect(
        tester.widget<Text>(find.text('수정')).style?.color,
        SeedColors.light.fgDisabled,
      );
      expect(
        tester.widget<Text>(find.text('현재 항목을 수정합니다')).style?.color,
        SeedColors.light.fgDisabled,
      );

      expect(
        tester.getSize(find.text('추가')).height,
        greaterThan(0),
      );
      expect(
        find.ancestor(
          of: find.text('공유'),
          matching: find.byType(SeedMenuGroup),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('추가'));
      await tester.pumpAndSettle();
      expect(addTaps, 1);
      expect(find.text('추가'), findsNothing);
      expect(changes.last, (false, SeedMenuOpenChangeReason.itemClick));
    });

    testWidgets('renders small size metrics and responsive breakpoint',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              size: SeedMenuSize.small,
              trigger: const Text('Open small'),
              groups: const <Widget>[
                SeedMenuGroup(
                  label: '작업',
                  children: <Widget>[
                    SeedMenuItem(
                      label: '추가',
                      description: '설명',
                      prefixIcon: Icon(Icons.add),
                      suffixIcon: Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open small'));
      await tester.pumpAndSettle();

      final Material material = _menuMaterial(tester);
      expect(tester.getSize(find.byWidget(material)).width, 200);
      final Text groupLabel = tester.widget<Text>(find.text('작업'));
      expect(groupLabel.style?.fontSize, 13);
      expect(groupLabel.style?.height, closeTo(18 / 13, 0.000001));
      expect(groupLabel.style?.fontWeight, FontWeight.w400);
      final Padding labelPadding = tester.widget<Padding>(
        find
            .ancestor(of: find.text('작업'), matching: find.byType(Padding))
            .first,
      );
      expect(
        labelPadding.padding,
        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      );
      final Text itemLabel = tester.widget<Text>(find.text('추가'));
      expect(itemLabel.style?.fontSize, 14);
      expect(itemLabel.style?.height, closeTo(19 / 14, 0.000001));
      final Text description = tester.widget<Text>(find.text('설명'));
      expect(description.style?.fontSize, 12);
      expect(description.style?.height, closeTo(16 / 12, 0.000001));
      final SeedPressSurface surface = _itemSurface(tester, '추가');
      expect(
        surface.padding,
        const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      );
      final IconTheme prefixTheme = tester.widget<IconTheme>(
        find
            .ancestor(
                of: find.byIcon(Icons.add), matching: find.byType(IconTheme))
            .first,
      );
      expect(prefixTheme.data.size, 18);
      final IconTheme suffixTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.chevron_right),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(suffixTheme.data.size, 16);

      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              key: const ValueKey<String>('responsive'),
              size: SeedMenuSize.responsive,
              trigger: const Text('Open responsive'),
              groups: const <Widget>[
                SeedMenuGroup(
                  children: <Widget>[SeedMenuItem(label: 'Menu item')],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Open responsive'));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byWidget(_menuMaterial(tester))).width, 200);

      tester.view.physicalSize = const Size(1200, 900);
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              key: const ValueKey<String>('responsive-2'),
              size: SeedMenuSize.responsive,
              trigger: const Text('Open responsive small'),
              groups: const <Widget>[
                SeedMenuGroup(
                  children: <Widget>[SeedMenuItem(label: 'Menu item')],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Open responsive small'));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byWidget(_menuMaterial(tester))).width, 240);
    });

    testWidgets('uses dark theme tokens', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              trigger: const Text('Dark open'),
              groups: const <Widget>[
                SeedMenuGroup(
                  label: '작업',
                  children: <Widget>[
                    SeedMenuItem(label: '일반'),
                    SeedMenuItem(label: '삭제', tone: SeedMenuTone.critical),
                  ],
                ),
              ],
            ),
          ),
          theme: SeedTheme.dark(),
        ),
      );
      await tester.tap(find.text('Dark open'));
      await tester.pumpAndSettle();
      final Material material = _menuMaterial(tester);
      expect(material.color, SeedColors.dark.bgLayerFloating);
      final DecoratedBox shadowBox = tester.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.byWidget(material),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(
        (shadowBox.decoration as BoxDecoration).boxShadow!.single.color,
        const Color(0xCC000000),
      );
      expect(
        tester.widget<Text>(find.text('작업')).style?.color,
        SeedColors.dark.fgNeutralSubtle,
      );
      expect(
        tester.widget<Text>(find.text('일반')).style?.color,
        SeedColors.dark.fgNeutral,
      );
      expect(
        tester.widget<Text>(find.text('삭제')).style?.color,
        SeedColors.dark.fgCritical,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is ColoredBox &&
              widget.color == SeedColors.dark.strokeNeutralMuted,
        ),
        findsNothing,
      );
    });

    testWidgets('item press scales content and hover uses pressed background',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              trigger: const Text('Press open'),
              groups: <Widget>[
                SeedMenuGroup(
                  children: <Widget>[
                    SeedMenuItem(label: 'Press item', onTap: () => taps++),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Press open'));
      await tester.pumpAndSettle();
      final Finder surfaceFinder = _itemSurfaceFinder(tester, 'Press item');
      expect(
          _surfaceColor(tester, surfaceFinder), SeedColors.light.bgTransparent);

      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(surfaceFinder));
      await tester.pumpAndSettle();
      expect(_surfaceColor(tester, surfaceFinder),
          SeedColors.light.bgTransparentPressed);
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(
          _surfaceColor(tester, surfaceFinder), SeedColors.light.bgTransparent);

      final TestGesture gesture =
          await tester.startGesture(tester.getCenter(surfaceFinder));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pumpAndSettle();
      expect(_surfaceColor(tester, surfaceFinder),
          SeedColors.light.bgTransparentPressed);
      final List<Transform> transforms =
          _surfaceTransforms(tester, surfaceFinder);
      expect(transforms.last.transform.storage[0], lessThan(1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(find.text('Press item'), findsNothing);
    });

    testWidgets('does not scale item content when animations are disabled',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              trigger: const Text('Still open'),
              groups: <Widget>[
                SeedMenuGroup(
                  children: <Widget>[
                    SeedMenuItem(label: 'Still item', onTap: () {}),
                  ],
                ),
              ],
            ),
          ),
          disableAnimations: true,
        ),
      );
      await tester.tap(find.text('Still open'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Still item'), findsOneWidget);
      final Finder surfaceFinder = _itemSurfaceFinder(tester, 'Still item');
      expect(
          _surfaceColor(tester, surfaceFinder), SeedColors.light.bgTransparent);
      final TestGesture gesture =
          await tester.startGesture(tester.getCenter(surfaceFinder));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_surfaceColor(tester, surfaceFinder),
          SeedColors.light.bgTransparentPressed);
      for (final Transform transform
          in _surfaceTransforms(tester, surfaceFinder)) {
        expect(transform.transform.storage[0], closeTo(1, 0.0001));
      }
      await gesture.cancel();
      await tester.pumpAndSettle();
    });
  });

  group('SeedMenu interaction', () {
    testWidgets(
        'supports uncontrolled trigger toggle, outside dismiss, and escape',
        (WidgetTester tester) async {
      final List<(bool, SeedMenuOpenChangeReason)> changes =
          <(bool, SeedMenuOpenChangeReason)>[];
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              trigger: const Text('Toggle'),
              onOpenChange: (bool open, SeedMenuOpenChangeReason reason) {
                changes.add((open, reason));
              },
              groups: <Widget>[
                SeedMenuGroup(
                  children: <Widget>[
                    SeedMenuItem(label: 'One', onTap: () {}),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Toggle'));
      await tester.pumpAndSettle();
      expect(find.text('One'), findsOneWidget);
      expect(changes.last, (true, SeedMenuOpenChangeReason.trigger));

      await tester.tap(find.text('Toggle'));
      await tester.pumpAndSettle();
      expect(find.text('One'), findsNothing);
      expect(changes.last, (false, SeedMenuOpenChangeReason.trigger));

      await tester.tap(find.text('Toggle'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('One'), findsNothing);
      expect(changes.last, (false, SeedMenuOpenChangeReason.interactOutside));

      await tester.tap(find.text('Toggle'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('One'), findsNothing);
      expect(changes.last, (false, SeedMenuOpenChangeReason.escapeKeyDown));
    });

    testWidgets('supports controlled open state and honors rejected changes',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              trigger: const Text('Controlled'),
              open: false,
              onOpenChange: (bool open, SeedMenuOpenChangeReason reason) {},
              groups: const <Widget>[
                SeedMenuGroup(
                  children: <Widget>[SeedMenuItem(label: 'Hidden')],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Controlled'));
      await tester.pumpAndSettle();
      expect(find.text('Hidden'), findsNothing);

      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              trigger: const Text('Controlled'),
              open: true,
              onOpenChange: (bool open, SeedMenuOpenChangeReason reason) {},
              groups: const <Widget>[
                SeedMenuGroup(
                  children: <Widget>[SeedMenuItem(label: 'Shown')],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Shown'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('Shown'), findsOneWidget);
    });

    testWidgets('supports closeOnOutsidePress and closeOnEscape options',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              trigger: const Text('Sticky'),
              closeOnOutsidePress: false,
              closeOnEscape: false,
              groups: const <Widget>[
                SeedMenuGroup(
                  children: <Widget>[SeedMenuItem(label: 'Sticky item')],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Sticky'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('Sticky item'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Sticky item'), findsOneWidget);
    });

    testWidgets('navigates enabled items with keyboard and skips disabled',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              trigger: const Text('Keys'),
              groups: const <Widget>[
                SeedMenuGroup(
                  children: <Widget>[
                    SeedMenuItem(label: 'Disabled first', enabled: false),
                    SeedMenuItem(label: 'First'),
                    SeedMenuItem(label: 'Second'),
                    SeedMenuItem(label: 'Disabled middle', enabled: false),
                    SeedMenuItem(label: 'Third'),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Keys'));
      await tester.pumpAndSettle();
      bool focused(String label) {
        final SeedPressSurface surface = _itemSurface(tester, label);
        return surface.focusNode?.hasFocus ?? false;
      }

      expect(focused('First'), isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(focused('First'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(focused('Second'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(focused('Third'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(focused('First'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(focused('Third'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(focused('First'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(focused('Third'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('First'), findsNothing);
    });

    testWidgets('keyboard trigger opens and focuses first or last item',
        (WidgetTester tester) async {
      final List<(LogicalKeyboardKey, String, String)> cases =
          <(LogicalKeyboardKey, String, String)>[
        (LogicalKeyboardKey.arrowDown, 'First', 'keyboard_down'),
        (LogicalKeyboardKey.arrowUp, 'Third', 'keyboard_up'),
        (LogicalKeyboardKey.enter, 'First', 'keyboard_enter'),
        (LogicalKeyboardKey.space, 'First', 'keyboard_space'),
      ];
      for (final (LogicalKeyboardKey key, String expectedLabel, String id)
          in cases) {
        await tester.pumpWidget(
          _host(
            Center(
              child: SeedMenu(
                key: ValueKey<String>(id),
                trigger: const Text('Keyboard open'),
                groups: const <Widget>[
                  SeedMenuGroup(
                    children: <Widget>[
                      SeedMenuItem(label: 'First'),
                      SeedMenuItem(label: 'Second'),
                      SeedMenuItem(label: 'Third'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        final SeedPressSurface triggerSurface = tester.widget<SeedPressSurface>(
          find
              .ancestor(
                of: find.text('Keyboard open'),
                matching: find.byType(SeedPressSurface),
              )
              .first,
        );
        triggerSurface.focusNode!.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(find.text(expectedLabel), findsOneWidget, reason: id);
        expect(
          _itemSurface(tester, expectedLabel).focusNode?.hasFocus,
          isTrue,
          reason: id,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text(expectedLabel), findsNothing, reason: id);
      }
    });

    testWidgets('pointer open and item selection hides trigger focus ring',
        (WidgetTester tester) async {
      final FocusHighlightStrategy previous =
          FocusManager.instance.highlightStrategy;
      addTearDown(() {
        FocusManager.instance.highlightStrategy = previous;
      });
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              trigger: const Text('Pointer open'),
              groups: const <Widget>[
                SeedMenuGroup(
                  children: <Widget>[
                    SeedMenuItem(label: 'Apple'),
                    SeedMenuItem(label: 'Banana'),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Pointer open'));
      await tester.pumpAndSettle();
      expect(find.text('Apple'), findsOneWidget);
      await tester.tap(find.text('Apple'));
      await tester.pumpAndSettle();
      expect(find.text('Apple'), findsNothing);
      final Finder trigger = find
          .ancestor(
            of: find.text('Pointer open'),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      expect(
        tester
            .widgetList<CustomPaint>(
          find.descendant(
            of: trigger,
            matching: find.byType(CustomPaint),
          ),
        )
            .where((CustomPaint paint) {
          final CustomPainter? painter = paint.foregroundPainter;
          return painter != null &&
              painter.runtimeType.toString().contains('SeedFocusRingPainter');
        }),
        isEmpty,
      );
    });

    testWidgets('mouse open keeps focus off items and supports typeahead',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              trigger: const Text('Typeahead open'),
              groups: const <Widget>[
                SeedMenuGroup(
                  children: <Widget>[
                    SeedMenuItem(label: 'Apple'),
                    SeedMenuItem(label: 'Banana'),
                    SeedMenuItem(label: 'Cherry'),
                    SeedMenuItem(label: 'Résumé'),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Typeahead open'));
      await tester.pumpAndSettle();
      expect(_itemSurface(tester, 'Apple').focusNode?.hasFocus, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyB, character: 'b');
      await tester.pump();
      expect(_itemSurface(tester, 'Banana').focusNode?.hasFocus, isTrue);
      await tester.pump(const Duration(milliseconds: 800));
      await tester.sendKeyEvent(LogicalKeyboardKey.keyR, character: 'r');
      await tester.pump();
      expect(_itemSurface(tester, 'Résumé').focusNode?.hasFocus, isTrue);
    });

    testWidgets(
        'outside press dismisses without blocking the underlying button',
        (WidgetTester tester) async {
      int outsideTaps = 0;
      final List<SeedMenuOpenChangeReason> reasons =
          <SeedMenuOpenChangeReason>[];
      await tester.pumpWidget(
        _host(
          Stack(
            children: <Widget>[
              Positioned(
                left: 20,
                top: 20,
                child: SeedMenu(
                  trigger: const Text('Non modal'),
                  onOpenChange: (
                    bool open,
                    SeedMenuOpenChangeReason reason,
                  ) {
                    reasons.add(reason);
                  },
                  groups: <Widget>[
                    SeedMenuGroup(
                      children: <Widget>[
                        SeedMenuItem(label: 'Modal item', onTap: () {}),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 20,
                bottom: 20,
                child: SeedButton(
                  label: 'Outside button',
                  variant: SeedButtonVariant.neutralWeak,
                  onPressed: () => outsideTaps++,
                ),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Non modal'));
      await tester.pumpAndSettle();
      expect(find.text('Modal item'), findsOneWidget);
      await tester.tap(find.text('Outside button'));
      await tester.pumpAndSettle();
      expect(outsideTaps, 1);
      expect(find.text('Modal item'), findsNothing);
      expect(reasons.last, SeedMenuOpenChangeReason.interactOutside);
    });

    testWidgets('disabled items ignore taps and selected exposes semantics',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              trigger: const Text('Semantics open'),
              groups: <Widget>[
                SeedMenuGroup(
                  children: <Widget>[
                    SeedMenuItem(
                      label: 'Disabled',
                      enabled: false,
                      onTap: () => taps++,
                    ),
                    SeedMenuItem(
                      label: 'Selected',
                      selected: true,
                      onTap: () => taps++,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Semantics open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Disabled'));
      await tester.pumpAndSettle();
      expect(taps, 0);
      expect(find.text('Disabled'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics && widget.properties.selected == true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('disabled trigger does not open the menu',
        (WidgetTester tester) async {
      int changes = 0;
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              trigger: const Text('Disabled trigger'),
              enabled: false,
              onOpenChange: (bool open, SeedMenuOpenChangeReason reason) {
                changes++;
              },
              groups: const <Widget>[
                SeedMenuGroup(
                  children: <Widget>[SeedMenuItem(label: 'Never')],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Disabled trigger'));
      await tester.pumpAndSettle();
      expect(find.text('Never'), findsNothing);
      expect(changes, 0);
    });
  });

  group('SeedMenu positioning and helpers', () {
    testWidgets('places menu below trigger centered by default',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 100, top: 100),
              child: SeedMenu(
                trigger: const SizedBox(
                  width: 80,
                  height: 36,
                  child: Text('Open'),
                ),
                groups: const <Widget>[
                  SeedMenuGroup(
                    children: <Widget>[SeedMenuItem(label: 'Item')],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final Rect triggerRect = tester.getRect(find.byType(SeedMenu));
      final Rect menuRect =
          tester.getRect(find.byWidget(_menuMaterial(tester)));
      expect(menuRect.top, closeTo(triggerRect.bottom + 8, 0.01));
      expect(menuRect.center.dx, closeTo(triggerRect.center.dx, 0.01));
    });

    testWidgets('aligns start and end placements against the trigger',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 100, top: 100),
              child: SeedMenu(
                placement: SeedMenuPlacement.bottomStart,
                trigger: const SizedBox(
                  width: 80,
                  height: 36,
                  child: Text('Start'),
                ),
                groups: const <Widget>[
                  SeedMenuGroup(
                    children: <Widget>[SeedMenuItem(label: 'Item')],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      final Rect triggerRect = tester.getRect(find.byType(SeedMenu));
      final Rect menuRect =
          tester.getRect(find.byWidget(_menuMaterial(tester)));
      expect(menuRect.left, closeTo(triggerRect.left, 0.01));
      expect(menuRect.top, closeTo(triggerRect.bottom + 8, 0.01));

      await tester.pumpWidget(
        _host(
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 300, top: 100),
              child: SeedMenu(
                key: const ValueKey<String>('end'),
                placement: SeedMenuPlacement.bottomEnd,
                trigger: const SizedBox(
                  width: 80,
                  height: 36,
                  child: Text('End'),
                ),
                groups: const <Widget>[
                  SeedMenuGroup(
                    children: <Widget>[SeedMenuItem(label: 'Item')],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('End'));
      await tester.pumpAndSettle();
      final Rect endTrigger = tester.getRect(find.byType(SeedMenu));
      final Rect endMenu = tester.getRect(find.byWidget(_menuMaterial(tester)));
      expect(endMenu.right, closeTo(endTrigger.right, 0.01));
    });

    testWidgets('flips to top when bottom space is insufficient',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          Stack(
            children: <Widget>[
              Positioned(
                left: 100,
                top: 540,
                child: SeedMenu(
                  trigger: const SizedBox(
                    width: 80,
                    height: 36,
                    child: Text('Bottom edge'),
                  ),
                  groups: const <Widget>[
                    SeedMenuGroup(
                      children: <Widget>[
                        SeedMenuItem(label: 'First'),
                        SeedMenuItem(label: 'Second'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Bottom edge'));
      await tester.pumpAndSettle();
      final Rect triggerRect = tester.getRect(find.byType(SeedMenu));
      final Rect menuRect =
          tester.getRect(find.byWidget(_menuMaterial(tester)));
      expect(triggerRect.top, closeTo(540, 0.01));
      expect(menuRect.bottom, closeTo(triggerRect.top - 8, 0.01));
      expect(menuRect.top, greaterThanOrEqualTo(8));
    });

    testWidgets('shifts menu inside viewport margins and matches trigger width',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          Stack(
            children: <Widget>[
              Positioned(
                left: 700,
                top: 100,
                child: SeedMenu(
                  placement: SeedMenuPlacement.bottomStart,
                  trigger: const SizedBox(
                    width: 80,
                    height: 36,
                    child: Text('Right edge'),
                  ),
                  groups: const <Widget>[
                    SeedMenuGroup(
                      children: <Widget>[SeedMenuItem(label: 'Item')],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Right edge'));
      await tester.pumpAndSettle();
      final Rect menuRect =
          tester.getRect(find.byWidget(_menuMaterial(tester)));
      expect(menuRect.right, closeTo(800 - 8, 0.01));
      expect(menuRect.left, closeTo(800 - 8 - 240, 0.01));

      await tester.pumpWidget(
        _host(
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 100, top: 100),
              child: SeedMenu(
                key: const ValueKey<String>('match'),
                matchReferenceWidth: true,
                trigger: const SizedBox(
                  width: 320,
                  height: 36,
                  child: Text('Wide trigger'),
                ),
                groups: const <Widget>[
                  SeedMenuGroup(
                    children: <Widget>[SeedMenuItem(label: 'Item')],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Wide trigger'));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byWidget(_menuMaterial(tester))).width,
        320,
      );
    });

    testWidgets('caps height at source maxHeight and scrolls overflow items',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              trigger: const Text('Long menu'),
              groups: <Widget>[
                SeedMenuGroup(
                  children: List<Widget>.generate(
                    30,
                    (int index) => SeedMenuItem(
                      label: 'Menu item ${index + 1}',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Long menu'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final Finder materialFinder = find.byWidget(_menuMaterial(tester));
      expect(tester.getSize(materialFinder).height, 480);
      final Finder scrollFinder = find.descendant(
        of: materialFinder,
        matching: find.byType(SingleChildScrollView),
      );
      expect(scrollFinder, findsOneWidget);
      final double firstTopBefore =
          tester.getTopLeft(find.text('Menu item 1')).dy;
      await tester.drag(scrollFinder, const Offset(0, -300));
      await tester.pump();
      expect(
        tester.getTopLeft(find.text('Menu item 1')).dy,
        lessThan(firstTopBefore),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('supports custom maxHeight', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedMenu(
              maxHeight: 200,
              trigger: const Text('Short menu'),
              groups: <Widget>[
                SeedMenuGroup(
                  children: List<Widget>.generate(
                    12,
                    (int index) => SeedMenuItem(label: 'Row ${index + 1}'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Short menu'));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byWidget(_menuMaterial(tester))).height, 200);
    });

    testWidgets('showSeedMenu resolves selected item value and dismisses',
        (WidgetTester tester) async {
      final GlobalKey<_ShowMenuHostState> key = GlobalKey<_ShowMenuHostState>();
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SeedTheme.light(),
          home: _ShowMenuHost(key: key),
        ),
      );

      await tester.tap(find.text('Show menu'));
      await tester.pumpAndSettle();
      expect(find.text('Pick me'), findsOneWidget);
      expect(_menuMaterial(tester).color, SeedColors.light.bgLayerFloating);
      expect(tester.getSize(find.byWidget(_menuMaterial(tester))).width, 240);
      final Future<String?> pickFuture = key.currentState!.future!;
      await tester.tap(find.text('Pick me'));
      await tester.pumpAndSettle();
      expect(await pickFuture, 'picked');
      expect(key.currentState!.taps, 1);
      expect(find.text('Pick me'), findsNothing);

      await tester.tap(find.text('Show menu'));
      await tester.pumpAndSettle();
      final Future<String?> outsideFuture = key.currentState!.future!;
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(await outsideFuture, isNull);

      await tester.tap(find.text('Show menu'));
      await tester.pumpAndSettle();
      final Future<String?> escapeFuture = key.currentState!.future!;
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(await escapeFuture, isNull);
    });
  });
}

class _ShowMenuHost extends StatefulWidget {
  const _ShowMenuHost({super.key});

  @override
  State<_ShowMenuHost> createState() => _ShowMenuHostState();
}

class _ShowMenuHostState extends State<_ShowMenuHost> {
  Future<String?>? future;
  int taps = 0;

  void _open(BuildContext anchorContext) {
    setState(() {
      future = showSeedMenu<String>(
        context: anchorContext,
        semanticLabel: 'Seed menu',
        groups: <Widget>[
          SeedMenuGroup(
            children: <Widget>[
              SeedMenuItem(
                label: 'Pick me',
                value: 'picked',
                onTap: () => taps++,
              ),
              const SeedMenuItem(label: 'Cancel'),
            ],
          ),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Builder(
          builder: (BuildContext anchorContext) {
            return SeedButton(
              label: 'Show menu',
              variant: SeedButtonVariant.neutralSolid,
              onPressed: () => _open(anchorContext),
            );
          },
        ),
      ),
    );
  }
}
