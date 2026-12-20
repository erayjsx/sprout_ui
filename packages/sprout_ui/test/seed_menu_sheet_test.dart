import 'dart:ui' show PointerDeviceKind;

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
          child: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          ),
        );
      },
    ),
  );
}

Material _sheetMaterial(WidgetTester tester, Finder content) {
  final Iterable<Material> materials = tester.widgetList<Material>(
    find.ancestor(of: content, matching: find.byType(Material)),
  );
  for (final Material material in materials) {
    if (material.shape is RoundedRectangleBorder && material.color != null) {
      return material;
    }
  }
  throw StateError('Menu sheet Material not found');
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

SeedPressSurface _closeSurface(WidgetTester tester, String label) {
  final Finder finder = find
      .ancestor(
        of: find.text(label),
        matching: find.byType(SeedPressSurface),
      )
      .first;
  return tester.widget<SeedPressSurface>(finder);
}

Color? _surfaceColor(WidgetTester tester, Finder surfaceFinder) {
  final AnimatedContainer container = tester.widget<AnimatedContainer>(
    find
        .descendant(
          of: surfaceFinder,
          matching: find.byType(AnimatedContainer),
        )
        .first,
  );
  final Decoration? decoration = container.decoration;
  return decoration is BoxDecoration ? decoration.color : null;
}

List<Transform> _surfaceTransforms(WidgetTester tester, Finder surfaceFinder) {
  return tester
      .widgetList<Transform>(
        find.descendant(
          of: surfaceFinder,
          matching: find.byType(Transform),
        ),
      )
      .toList();
}

class _MenuSheetHost extends StatefulWidget {
  const _MenuSheetHost({
    super.key,
    this.isDismissible = true,
    this.enableDrag = true,
    this.useBuilder = false,
    this.showHandle = false,
  });

  final bool isDismissible;
  final bool enableDrag;
  final bool useBuilder;
  final bool showHandle;

  @override
  State<_MenuSheetHost> createState() => _MenuSheetHostState();
}

class _MenuSheetHostState extends State<_MenuSheetHost> {
  Future<String?>? result;
  int closeCalls = 0;

  void _open() {
    final WidgetBuilder? builder = widget.useBuilder
        ? (BuildContext sheetContext) {
            return SeedMenuSheet(
              title: 'Built menu title',
              closeButtonLabel: 'Close',
              groups: <Widget>[
                SeedMenuSheetGroup(
                  children: <Widget>[
                    SeedMenuSheetItem(
                      label: 'Built action',
                      onTap: () => Navigator.of(context).pop('built'),
                    ),
                  ],
                ),
              ],
            );
          }
        : null;
    final Future<String?> future = showSeedMenuSheet<String>(
      context: context,
      builder: builder,
      title: 'Menu title',
      description: 'Menu description',
      isDismissible: widget.isDismissible,
      enableDrag: widget.enableDrag,
      showHandle: widget.showHandle,
      closeButtonLabel: 'Close',
      onClose: () => closeCalls++,
      groups: <Widget>[
        SeedMenuSheetGroup(
          children: <Widget>[
            SeedMenuSheetItem(
              label: 'Edit',
              description: 'Edit item',
              onTap: () => Navigator.of(context).pop('edit'),
            ),
            SeedMenuSheetItem(
              label: 'Delete',
              tone: SeedMenuSheetTone.critical,
              onTap: () => Navigator.of(context).pop('delete'),
            ),
          ],
        ),
        SeedMenuSheetGroup(
          children: <Widget>[
            SeedMenuSheetItem(label: 'Share'),
          ],
        ),
      ],
    );
    setState(() {
      result = future;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SeedButton(
          label: 'Open menu',
          variant: SeedButtonVariant.neutralSolid,
          onPressed: _open,
        ),
      ),
    );
  }
}

void main() {
  group('SeedMenuSheet', () {
    testWidgets('renders source-backed surface, header, list, and close button',
        (WidgetTester tester) async {
      int closeCalls = 0;
      await tester.pumpWidget(
        _host(
          SeedMenuSheet(
            title: 'Menu title',
            description: 'Menu description',
            semanticLabel: 'Menu sheet',
            onClose: () => closeCalls++,
            groups: <Widget>[
              SeedMenuSheetGroup(
                children: <Widget>[
                  SeedMenuSheetItem(label: 'Action 1'),
                  SeedMenuSheetItem(label: 'Action 2'),
                ],
              ),
              SeedMenuSheetGroup(
                children: <Widget>[
                  SeedMenuSheetItem(label: 'Action 3'),
                ],
              ),
            ],
          ),
        ),
      );

      expect(find.text('Menu title'), findsOneWidget);
      expect(find.text('Menu description'), findsOneWidget);
      expect(find.text('Action 1'), findsOneWidget);
      expect(find.text('Action 3'), findsOneWidget);
      expect(find.text('닫기'), findsOneWidget);

      final Text title = tester.widget<Text>(find.text('Menu title'));
      expect(title.style?.fontSize, 18);
      expect(title.style?.height, closeTo(24 / 18, 0.000001));
      expect(title.style?.fontWeight, FontWeight.w700);
      expect(title.style?.color, SeedColors.light.fgNeutral);
      expect(title.textAlign, TextAlign.center);

      final Text description =
          tester.widget<Text>(find.text('Menu description'));
      expect(description.style?.fontSize, 14);
      expect(description.style?.height, closeTo(19 / 14, 0.000001));
      expect(description.style?.fontWeight, FontWeight.w400);
      expect(description.style?.color, SeedColors.light.fgNeutralMuted);
      expect(description.textAlign, TextAlign.center);

      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics && widget.properties.header == true,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics && widget.properties.label == 'Menu sheet',
        ),
        findsOneWidget,
      );

      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is SizedBox && widget.height == 4 && widget.width == null,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is SizedBox && widget.height == 10 && widget.width == null,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Padding &&
              widget.padding == const EdgeInsets.fromLTRB(16, 24, 16, 16),
        ),
        findsOneWidget,
      );

      final Material material = _sheetMaterial(tester, find.text('Menu title'));
      expect(material.color, SeedColors.light.bgLayerFloating);
      expect(material.clipBehavior, Clip.antiAlias);
      final RoundedRectangleBorder shape =
          material.shape! as RoundedRectangleBorder;
      expect(
        shape.borderRadius,
        BorderRadius.vertical(top: Radius.circular(SeedRadii.standard.r5)),
      );
      expect(tester.getSize(find.byWidget(material)).width, 480);
      expect(
        tester.getSize(find.byWidget(material)).height,
        lessThanOrEqualTo(540),
      );

      final Finder closeFinder = find
          .ancestor(
            of: find.text('닫기'),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      final SeedPressSurface closeSurface = _closeSurface(tester, '닫기');
      expect(closeSurface.backgroundColor, SeedColors.light.bgNeutralWeak);
      expect(
        closeSurface.pressedBackgroundColor,
        SeedColors.light.bgNeutralWeakPressed,
      );
      expect(
        closeSurface.borderRadius,
        BorderRadius.circular(SeedRadii.standard.r3),
      );
      expect(closeSurface.padding,
          const EdgeInsets.symmetric(horizontal: 20, vertical: 14));
      expect(closeSurface.minHeight, 52);
      expect(closeSurface.isButton, isTrue);
      expect(tester.getSize(closeFinder).height, 52);
      final Text closeLabel = tester.widget<Text>(find.text('닫기'));
      expect(closeLabel.style?.fontSize, 16);
      expect(closeLabel.style?.height, closeTo(22 / 16, 0.000001));
      expect(closeLabel.style?.fontWeight, FontWeight.w500);
      expect(closeLabel.style?.color, SeedColors.light.fgNeutral);

      final InkWell closeInkWell = tester.widget<InkWell>(
        find.descendant(of: closeFinder, matching: find.byType(InkWell)),
      );
      expect(closeInkWell.splashFactory, same(NoSplash.splashFactory));

      await tester.tap(find.text('닫기'));
      await tester.pump();
      expect(closeCalls, 1);
    });

    testWidgets('supports bottom-sheet-style handle when showHandle is true',
        (WidgetTester tester) async {
      Finder handleBar(Color color) => find.byWidgetPredicate(
            (Widget widget) =>
                widget is AnimatedContainer &&
                widget.decoration is BoxDecoration &&
                (widget.decoration! as BoxDecoration).color == color,
          );

      await tester.pumpWidget(
        _host(
          const SeedMenuSheet(
            title: 'No handle',
            groups: <Widget>[
              SeedMenuSheetGroup(
                children: <Widget>[SeedMenuSheetItem(label: 'Action')],
              ),
            ],
          ),
        ),
      );
      expect(handleBar(SeedColors.light.palette.gray400), findsNothing);

      await tester.pumpWidget(
        _host(
          const SeedMenuSheet(
            key: ValueKey<String>('with-handle'),
            title: 'With handle',
            showHandle: true,
            groups: <Widget>[
              SeedMenuSheetGroup(
                children: <Widget>[SeedMenuSheetItem(label: 'Action')],
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Finder handleFinder = handleBar(SeedColors.light.palette.gray400);
      expect(handleFinder, findsOneWidget);
      expect(tester.getSize(handleFinder), const Size(36, 4));
      final Material material =
          _sheetMaterial(tester, find.text('With handle'));
      final Rect sheetRect = tester.getRect(find.byWidget(material));
      final Rect barRect = tester.getRect(handleFinder);
      expect(barRect.top - sheetRect.top, closeTo(6, 0.01));
      expect(barRect.center.dx, closeTo(sheetRect.center.dx, 0.01));

      final TestGesture gesture =
          await tester.startGesture(tester.getCenter(handleFinder));
      await tester.pump();
      expect(handleBar(SeedColors.light.palette.gray500), findsOneWidget);
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(handleFinder, findsOneWidget);
    });

    testWidgets('supports custom close label, hidden close button, and footer',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedMenuSheet(
            title: 'Only title',
            showCloseButton: false,
            groups: const <Widget>[
              SeedMenuSheetGroup(
                children: <Widget>[SeedMenuSheetItem(label: 'Item')],
              ),
            ],
          ),
        ),
      );
      expect(find.text('닫기'), findsNothing);
      expect(find.byType(SeedPressSurface), findsOneWidget);

      await tester.pumpWidget(
        _host(
          SeedMenuSheet(
            title: 'Footer title',
            closeButtonLabel: 'Close menu',
            groups: const <Widget>[
              SeedMenuSheetGroup(
                children: <Widget>[SeedMenuSheetItem(label: 'Item')],
              ),
            ],
          ),
        ),
      );
      expect(find.text('Close menu'), findsOneWidget);

      await tester.pumpWidget(
        _host(
          SeedMenuSheet(
            title: 'Custom footer',
            footer: const Text('Custom footer widget'),
            groups: const <Widget>[
              SeedMenuSheetGroup(
                children: <Widget>[SeedMenuSheetItem(label: 'Item')],
              ),
            ],
          ),
        ),
      );
      expect(find.text('Custom footer widget'), findsOneWidget);
      expect(find.text('닫기'), findsNothing);
    });

    testWidgets('applies safe area padding and source max height',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SeedTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              padding: EdgeInsets.only(top: 47, bottom: 34),
            ),
            child: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: SeedMenuSheet(
                  title: 'Safe sheet',
                  groups: const <Widget>[
                    SeedMenuSheetGroup(
                      children: <Widget>[SeedMenuSheetItem(label: 'Safe item')],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Padding &&
              widget.padding == const EdgeInsets.fromLTRB(16, 24, 16, 50),
        ),
        findsOneWidget,
      );
      final Material material = _sheetMaterial(tester, find.text('Safe sheet'));
      expect(tester.getSize(find.byWidget(material)).width, 390);
      expect(
        tester.getSize(find.byWidget(material)).height,
        lessThanOrEqualTo(844 * 0.9),
      );
    });

    testWidgets('uses dark theme tokens', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedMenuSheet(
            title: 'Dark menu',
            description: 'Dark description',
            groups: <Widget>[
              SeedMenuSheetGroup(
                children: <Widget>[
                  SeedMenuSheetItem(
                    label: 'Dark action',
                    description: 'Dark item description',
                    prefixIcon: const Icon(Icons.more_horiz),
                  ),
                  SeedMenuSheetItem(
                    label: 'Dark critical',
                    tone: SeedMenuSheetTone.critical,
                  ),
                ],
              ),
            ],
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final Material material = _sheetMaterial(tester, find.text('Dark menu'));
      expect(material.color, SeedColors.dark.bgLayerFloating);
      expect(
        tester.widget<Text>(find.text('Dark menu')).style?.color,
        SeedColors.dark.fgNeutral,
      );
      expect(
        tester.widget<Text>(find.text('Dark description')).style?.color,
        SeedColors.dark.fgNeutralMuted,
      );
      final SeedPressSurface neutral = _itemSurface(tester, 'Dark action');
      expect(neutral.backgroundColor, SeedColors.dark.bgNeutralWeak);
      expect(
        neutral.pressedBackgroundColor,
        SeedColors.dark.bgNeutralWeakPressed,
      );
      expect(
        tester.widget<Text>(find.text('Dark action')).style?.color,
        SeedColors.dark.fgNeutral,
      );
      expect(
        tester.widget<Text>(find.text('Dark critical')).style?.color,
        SeedColors.dark.fgCritical,
      );
      expect(
        _closeSurface(tester, '닫기').backgroundColor,
        SeedColors.dark.bgNeutralWeak,
      );
    });

    testWidgets('long list scrolls while header and footer stay fixed',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedMenuSheet(
            title: 'Long menu',
            description: 'Scrollable list',
            groups: <Widget>[
              SeedMenuSheetGroup(
                children: List<Widget>.generate(
                  20,
                  (int index) => SeedMenuSheetItem(label: 'Item ${index + 1}'),
                ),
              ),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final Material material = _sheetMaterial(tester, find.text('Long menu'));
      expect(tester.getSize(find.byWidget(material)).height,
          lessThanOrEqualTo(540));
      final Finder scrollView = find.descendant(
        of: find.byWidget(material),
        matching: find.byType(SingleChildScrollView),
      );
      expect(scrollView, findsOneWidget);
      final double titleTopBefore =
          tester.getTopLeft(find.text('Long menu')).dy;
      final double closeTopBefore = tester.getTopLeft(find.text('닫기')).dy;
      final double firstItemTopBefore =
          tester.getTopLeft(find.text('Item 1')).dy;
      await tester.drag(scrollView, const Offset(0, -200));
      await tester.pump();
      expect(tester.getTopLeft(find.text('Long menu')).dy, titleTopBefore);
      expect(tester.getTopLeft(find.text('닫기')).dy, closeTopBefore);
      expect(
        tester.getTopLeft(find.text('Item 1')).dy,
        lessThan(firstItemTopBefore),
      );
    });

    testWidgets('does not overflow on tight height with large keyboard inset',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SeedTheme.light(),
          builder: (BuildContext context, Widget? child) {
            final MediaQueryData media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                viewInsets: const EdgeInsets.only(bottom: 500),
              ),
              child: child!,
            );
          },
          home: const SeedMenuSheet(
            title: 'Tight sheet',
            description: 'Tight description',
            groups: <Widget>[
              SeedMenuSheetGroup(
                children: <Widget>[
                  SeedMenuSheetItem(label: 'Tight item'),
                ],
              ),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Tight sheet'), findsOneWidget);
      expect(find.text('Tight item'), findsOneWidget);
      final Material material =
          _sheetMaterial(tester, find.text('Tight sheet'));
      expect(
        tester.getSize(find.byWidget(material)).height,
        lessThanOrEqualTo(100),
      );
      final Finder scrollView = find.descendant(
        of: find.byWidget(material),
        matching: find.byType(SingleChildScrollView),
      );
      expect(scrollView, findsOneWidget);
    });
  });

  group('SeedMenuSheetGroup and SeedMenuSheetItem', () {
    testWidgets('renders source-backed item slots, metrics, and tones',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 320,
            child: SeedMenuSheetGroup(
              children: <Widget>[
                SeedMenuSheetItem(
                  label: 'Neutral action',
                  description: 'Neutral description',
                  prefixIcon: const Icon(Icons.more_horiz),
                  onTap: () => taps++,
                ),
                SeedMenuSheetItem(
                  label: 'Critical action',
                  description: 'Critical description',
                  prefixIcon: const Icon(Icons.delete_outline),
                  tone: SeedMenuSheetTone.critical,
                ),
              ],
            ),
          ),
        ),
      );

      final Finder groupFinder = find.byType(SeedMenuSheetGroup);
      final ClipRRect clip = tester.widget<ClipRRect>(
        find
            .descendant(of: groupFinder, matching: find.byType(ClipRRect))
            .first,
      );
      expect(
        clip.borderRadius,
        BorderRadius.circular(SeedRadii.standard.r4),
      );

      final SeedPressSurface neutral = _itemSurface(tester, 'Neutral action');
      expect(neutral.backgroundColor, SeedColors.light.bgNeutralWeak);
      expect(
        neutral.pressedBackgroundColor,
        SeedColors.light.bgNeutralWeakPressed,
      );
      expect(neutral.padding,
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14));
      expect(neutral.minHeight, 52);
      expect(neutral.isButton, isTrue);
      expect(neutral.semanticLabel, isNull);
      expect(
        neutral.borderRadius,
        BorderRadius.only(
          topLeft: Radius.circular(SeedRadii.standard.r4),
          topRight: Radius.circular(SeedRadii.standard.r4),
        ),
      );
      expect(neutral.border, isNotNull);
      final Border neutralBorder = neutral.border! as Border;
      expect(neutralBorder.bottom.width, 1);
      expect(
        neutralBorder.bottom.color,
        SeedColors.light.strokeNeutralMuted,
      );
      expect(neutralBorder.top, BorderSide.none);

      final Text neutralLabel =
          tester.widget<Text>(find.text('Neutral action'));
      expect(neutralLabel.style?.fontSize, 16);
      expect(neutralLabel.style?.height, closeTo(22 / 16, 0.000001));
      expect(neutralLabel.style?.fontWeight, FontWeight.w400);
      expect(neutralLabel.style?.color, SeedColors.light.fgNeutral);
      expect(neutralLabel.textAlign, TextAlign.start);

      final Text neutralDescription =
          tester.widget<Text>(find.text('Neutral description'));
      expect(neutralDescription.style?.fontSize, 13);
      expect(
        neutralDescription.style?.height,
        closeTo(18 / 13, 0.000001),
      );
      expect(neutralDescription.style?.fontWeight, FontWeight.w500);
      expect(
        neutralDescription.style?.color,
        SeedColors.light.fgNeutralSubtle,
      );

      final Finder prefixIconBox = find
          .ancestor(
            of: find.byIcon(Icons.more_horiz),
            matching: find.byType(SizedBox),
          )
          .first;
      expect(
        tester.getSize(prefixIconBox),
        const Size(22, 22),
      );
      final IconTheme iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.more_horiz),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(iconTheme.data.size, 22);
      expect(iconTheme.data.color, SeedColors.light.fgNeutral);

      final SeedPressSurface critical = _itemSurface(tester, 'Critical action');
      expect(
        tester.widget<Text>(find.text('Critical action')).style?.color,
        SeedColors.light.fgCritical,
      );
      expect(
        tester.widget<Text>(find.text('Critical description')).style?.color,
        SeedColors.light.fgNeutralSubtle,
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
      expect(critical.border, isNull);
      expect(
        critical.borderRadius,
        BorderRadius.only(
          bottomLeft: Radius.circular(SeedRadii.standard.r4),
          bottomRight: Radius.circular(SeedRadii.standard.r4),
        ),
      );

      expect(tester.getSize(find.byType(SeedMenuSheetItem).first).height, 70);
      await tester.tap(find.text('Neutral action'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('applies dividers and corner radii across a group',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 320,
            child: SeedMenuSheetGroup(
              children: const <Widget>[
                SeedMenuSheetItem(label: 'First'),
                SeedMenuSheetItem(label: 'Second'),
                SeedMenuSheetItem(label: 'Third'),
              ],
            ),
          ),
        ),
      );

      final BorderRadius radius = BorderRadius.circular(SeedRadii.standard.r4);
      expect(
        _itemSurface(tester, 'First').borderRadius,
        BorderRadius.only(
          topLeft: radius.topLeft,
          topRight: radius.topRight,
        ),
      );
      expect(_itemSurface(tester, 'First').border, isNotNull);
      expect(_itemSurface(tester, 'Second').borderRadius, BorderRadius.zero);
      expect(_itemSurface(tester, 'Second').border, isNotNull);
      expect(
        _itemSurface(tester, 'Third').borderRadius,
        BorderRadius.only(
          bottomLeft: radius.bottomLeft,
          bottomRight: radius.bottomRight,
        ),
      );
      expect(_itemSurface(tester, 'Third').border, isNull);
      expect(
        tester
            .getSize(
              find
                  .ancestor(
                    of: find.text('First'),
                    matching: find.byType(SeedPressSurface),
                  )
                  .first,
            )
            .height,
        52,
      );
    });

    testWidgets('supports group and item label alignment overrides',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedMenuSheet(
            labelAlign: SeedMenuSheetLabelAlign.center,
            groups: const <Widget>[
              SeedMenuSheetGroup(
                children: <Widget>[
                  SeedMenuSheetItem(label: 'Centered from sheet'),
                ],
              ),
              SeedMenuSheetGroup(
                labelAlign: SeedMenuSheetLabelAlign.left,
                children: <Widget>[
                  SeedMenuSheetItem(label: 'Left from group'),
                ],
              ),
              SeedMenuSheetGroup(
                children: <Widget>[
                  SeedMenuSheetItem(
                    label: 'Left override',
                    labelAlign: SeedMenuSheetLabelAlign.left,
                  ),
                  SeedMenuSheetItem(label: 'Centered again'),
                ],
              ),
            ],
          ),
        ),
      );

      Row itemRow(String label) {
        return tester.widget<Row>(
          find.ancestor(of: find.text(label), matching: find.byType(Row)).first,
        );
      }

      expect(itemRow('Centered from sheet').mainAxisAlignment,
          MainAxisAlignment.center);
      expect(
        tester.widget<Text>(find.text('Centered from sheet')).textAlign,
        TextAlign.center,
      );
      expect(itemRow('Left from group').mainAxisAlignment,
          MainAxisAlignment.start);
      expect(
        tester.widget<Text>(find.text('Left from group')).textAlign,
        TextAlign.start,
      );
      expect(
          itemRow('Left override').mainAxisAlignment, MainAxisAlignment.start);
      expect(
        tester.widget<Text>(find.text('Left override')).textAlign,
        TextAlign.start,
      );
      expect(itemRow('Centered again').mainAxisAlignment,
          MainAxisAlignment.center);
    });

    testWidgets('scales item content and changes background while pressed',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 320,
            child: SeedMenuSheetGroup(
              children: <Widget>[
                SeedMenuSheetItem(
                  label: 'Press action',
                  onTap: () => taps++,
                ),
              ],
            ),
          ),
        ),
      );
      final Finder surfaceFinder = find
          .ancestor(
            of: find.text('Press action'),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      expect(
          _surfaceColor(tester, surfaceFinder), SeedColors.light.bgNeutralWeak);
      expect(
        _surfaceTransforms(tester, surfaceFinder).last.transform.storage[0],
        closeTo(1, 0.0001),
      );

      final TestGesture gesture = await tester
          .startGesture(tester.getCenter(find.text('Press action')));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pumpAndSettle();
      expect(_surfaceColor(tester, surfaceFinder),
          SeedColors.light.bgNeutralWeakPressed);
      final List<Transform> pressedTransforms =
          _surfaceTransforms(tester, surfaceFinder);
      expect(pressedTransforms.first.transform.storage[0], closeTo(1, 0.0001));
      final double expectedScale = (80 - 2) / 80;
      expect(
        pressedTransforms.last.transform.storage[0],
        closeTo(expectedScale, 0.001),
      );

      await gesture.up();
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(
          _surfaceColor(tester, surfaceFinder), SeedColors.light.bgNeutralWeak);
      expect(
        _surfaceTransforms(tester, surfaceFinder).last.transform.storage[0],
        closeTo(1, 0.0001),
      );
    });

    testWidgets('does not scale content when disableAnimations is true',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 320,
            child: SeedMenuSheetGroup(
              children: <Widget>[
                SeedMenuSheetItem(label: 'Still action', onTap: () {}),
              ],
            ),
          ),
          disableAnimations: true,
        ),
      );
      final Finder surfaceFinder = find
          .ancestor(
            of: find.text('Still action'),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      final TestGesture gesture = await tester
          .startGesture(tester.getCenter(find.text('Still action')));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_surfaceColor(tester, surfaceFinder),
          SeedColors.light.bgNeutralWeakPressed);
      for (final Transform transform
          in _surfaceTransforms(tester, surfaceFinder)) {
        expect(transform.transform.storage[0], closeTo(1, 0.0001));
      }
      await gesture.cancel();
      await tester.pumpAndSettle();
    });

    testWidgets('uses pressed background on hover and restores on exit',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 320,
            child: SeedMenuSheetGroup(
              children: <Widget>[
                SeedMenuSheetItem(label: 'Hover action', onTap: () {}),
              ],
            ),
          ),
        ),
      );
      final Finder surfaceFinder = find
          .ancestor(
            of: find.text('Hover action'),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(surfaceFinder));
      await tester.pumpAndSettle();
      expect(_surfaceColor(tester, surfaceFinder),
          SeedColors.light.bgNeutralWeakPressed);
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(
          _surfaceColor(tester, surfaceFinder), SeedColors.light.bgNeutralWeak);
    });

    testWidgets('close button uses hover background and press scale',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedMenuSheet(
            title: 'Close hover',
            groups: const <Widget>[
              SeedMenuSheetGroup(
                children: <Widget>[SeedMenuSheetItem(label: 'Item')],
              ),
            ],
          ),
        ),
      );
      final Finder closeFinder = find
          .ancestor(
            of: find.text('닫기'),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(closeFinder));
      await tester.pumpAndSettle();
      expect(_surfaceColor(tester, closeFinder),
          SeedColors.light.bgNeutralWeakPressed);
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(
          _surfaceColor(tester, closeFinder), SeedColors.light.bgNeutralWeak);

      final TestGesture gesture =
          await tester.startGesture(tester.getCenter(closeFinder));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pumpAndSettle();
      expect(_surfaceColor(tester, closeFinder),
          SeedColors.light.bgNeutralWeakPressed);
      final Size closeSize = tester.getSize(closeFinder);
      final double basis = closeSize.width / 4 > closeSize.height
          ? closeSize.width / 4
          : closeSize.height;
      expect(
        _surfaceTransforms(tester, closeFinder).first.transform.storage[0],
        closeTo((basis - 2) / basis, 0.001),
      );
      await gesture.cancel();
      await tester.pumpAndSettle();
    });

    testWidgets('supports disabled and selected item semantics',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 320,
            child: SeedMenuSheetGroup(
              children: <Widget>[
                SeedMenuSheetItem(
                  label: 'Disabled action',
                  description: 'Disabled description',
                  prefixIcon: const Icon(Icons.block),
                  enabled: false,
                  onTap: () => taps++,
                ),
                SeedMenuSheetItem(
                  label: 'Selected action',
                  selected: true,
                  semanticLabel: 'Selected menu action',
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      );

      final SeedPressSurface disabled = _itemSurface(tester, 'Disabled action');
      expect(disabled.enabled, isFalse);
      expect(disabled.onTap, isNull);
      expect(disabled.backgroundColor, SeedColors.light.bgNeutralWeak);
      expect(
        tester.widget<Text>(find.text('Disabled action')).style?.color,
        SeedColors.light.fgDisabled,
      );
      expect(
        tester.widget<Text>(find.text('Disabled description')).style?.color,
        SeedColors.light.fgDisabled,
      );
      expect(
        tester
            .widget<IconTheme>(
              find
                  .ancestor(
                    of: find.byIcon(Icons.block),
                    matching: find.byType(IconTheme),
                  )
                  .first,
            )
            .data
            .color,
        SeedColors.light.fgDisabled,
      );
      await tester.tap(find.text('Disabled action'));
      await tester.pump();
      expect(taps, 0);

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
              widget.properties.label == 'Selected menu action' &&
              widget.properties.button == true,
        ),
        findsOneWidget,
      );
    });
  });

  group('showSeedMenuSheet', () {
    testWidgets('opens with source sheet style and resolves item result',
        (WidgetTester tester) async {
      final GlobalKey<_MenuSheetHostState> key =
          GlobalKey<_MenuSheetHostState>();
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SeedTheme.light(),
          home: _MenuSheetHost(key: key),
        ),
      );

      await tester.tap(find.text('Open menu'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Menu title'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Menu description'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);

      final Material material = _sheetMaterial(tester, find.text('Menu title'));
      expect(material.color, SeedColors.light.bgLayerFloating);
      expect(tester.getSize(find.byWidget(material)).width, 480);
      expect(material.clipBehavior, Clip.antiAlias);
      final RoundedRectangleBorder shape =
          material.shape! as RoundedRectangleBorder;
      expect(
        shape.borderRadius,
        BorderRadius.vertical(top: Radius.circular(SeedRadii.standard.r5)),
      );

      final ModalBottomSheetRoute<dynamic>? route =
          ModalRoute.of(tester.element(find.text('Menu title')))
              as ModalBottomSheetRoute<dynamic>?;
      expect(route, isNotNull);
      expect(route!.barrierColor, SeedColors.light.bgOverlay);
      expect(route.isDismissible, isTrue);
      expect(route.enableDrag, isTrue);

      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(find.text('Menu title'), findsNothing);
      expect(await key.currentState!.result, 'edit');
    });

    testWidgets('showSeedMenuSheet passes showHandle to the sheet',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SeedTheme.light(),
          home: const _MenuSheetHost(showHandle: true),
        ),
      );
      await tester.tap(find.text('Open menu'));
      await tester.pumpAndSettle();
      final Finder handleFinder = find.byWidgetPredicate(
        (Widget widget) =>
            widget is AnimatedContainer &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).color ==
                SeedColors.light.palette.gray400,
      );
      expect(handleFinder, findsOneWidget);
      expect(tester.getSize(handleFinder), const Size(36, 4));
    });

    testWidgets('closes with close button callback and barrier tap',
        (WidgetTester tester) async {
      final GlobalKey<_MenuSheetHostState> key =
          GlobalKey<_MenuSheetHostState>();
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SeedTheme.light(),
          home: _MenuSheetHost(key: key),
        ),
      );

      await tester.tap(find.text('Open menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Menu title'), findsNothing);
      expect(key.currentState!.closeCalls, 1);
      expect(await key.currentState!.result, isNull);

      await tester.tap(find.text('Open menu'));
      await tester.pumpAndSettle();
      expect(find.text('Menu title'), findsOneWidget);
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.text('Menu title'), findsNothing);
      expect(await key.currentState!.result, isNull);
    });

    testWidgets('honors isDismissible false and builder override',
        (WidgetTester tester) async {
      final GlobalKey<_MenuSheetHostState> key =
          GlobalKey<_MenuSheetHostState>();
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SeedTheme.light(),
          home: _MenuSheetHost(
            key: key,
            isDismissible: false,
            enableDrag: false,
          ),
        ),
      );
      await tester.tap(find.text('Open menu'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.text('Menu title'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Menu title'), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SeedTheme.light(),
          home: _MenuSheetHost(
            key: GlobalKey<_MenuSheetHostState>(),
            useBuilder: true,
          ),
        ),
      );
      await tester.tap(find.text('Open menu'));
      await tester.pumpAndSettle();
      expect(find.text('Built menu title'), findsOneWidget);
      expect(find.text('Built action'), findsOneWidget);
      await tester.tap(find.text('Built action'));
      await tester.pumpAndSettle();
      expect(find.text('Built menu title'), findsNothing);
    });
  });
}
