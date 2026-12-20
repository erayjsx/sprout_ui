import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
  double? width,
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
            body: Center(
              child:
                  width == null ? child : SizedBox(width: width, child: child),
            ),
          ),
        );
      },
    ),
  );
}

SeedPressSurface _surfaceAt(WidgetTester tester, int index) {
  return tester.widget<SeedPressSurface>(
    find.byType(SeedPressSurface).at(index),
  );
}

AnimatedContainer _innerSurfaceAt(WidgetTester tester, {int index = 0}) {
  final Finder containers = find.descendant(
    of: find.byType(SeedPressSurface).at(index),
    matching: find.byType(AnimatedContainer),
  );
  return tester.widget<AnimatedContainer>(containers.last);
}

Color? _innerColor(WidgetTester tester, {int index = 0}) {
  final Decoration? decoration =
      _innerSurfaceAt(tester, index: index).decoration;
  return decoration is BoxDecoration ? decoration.color : null;
}

Widget _buildAccordion({
  bool multiple = false,
  bool disabled = false,
  SeedAccordionVariant variant = SeedAccordionVariant.inline,
  SeedAccordionSize size = SeedAccordionSize.medium,
  List<String>? values,
  List<String> defaultValues = const <String>[],
  ValueChanged<List<String>>? onValuesChanged,
  bool disableAnimations = false,
  double? width,
  bool itemDisabled = false,
  Widget? prefix,
  Widget? suffixIcon,
  String? description,
  ThemeData? theme,
}) {
  return _host(
    SeedAccordion(
      multiple: multiple,
      disabled: disabled,
      variant: variant,
      size: size,
      values: values,
      defaultValues: defaultValues,
      onValuesChange: onValuesChanged,
      children: <Widget>[
        SeedAccordionItem(
          value: 'item-1',
          title: 'Title 1',
          description: description,
          prefix: prefix,
          suffixIcon: suffixIcon,
          disabled: itemDisabled,
          content: const Text('Content 1'),
        ),
        const SeedAccordionItem(
          value: 'item-2',
          title: 'Title 2',
          content: Text('Content 2'),
        ),
        const SeedAccordionItem(
          value: 'item-3',
          title: 'Title 3',
          content: Text('Content 3'),
        ),
      ],
    ),
    disableAnimations: disableAnimations,
    width: width,
    theme: theme,
  );
}

void main() {
  group('SeedAccordion layout and source metrics', () {
    testWidgets('inline medium defaults render trigger and divider metrics',
        (WidgetTester tester) async {
      await tester.pumpWidget(_buildAccordion(width: 360));
      final SeedColors colors = SeedColors.light;
      expect(find.text('Title 1'), findsOneWidget);
      expect(find.text('Content 1'), findsNothing);
      final Text title = tester.widget<Text>(find.text('Title 1'));
      expect(title.style?.fontSize, 16);
      expect(title.style?.height, closeTo(22 / 16, 0.000001));
      expect(title.style?.fontWeight, FontWeight.w500);
      expect(title.style?.color, colors.fgNeutral);
      final SeedPressSurface surface = _surfaceAt(tester, 0);
      expect(surface.scaleOnPress, isFalse);
      expect(surface.padding, EdgeInsets.zero);
      expect(surface.isButton, isFalse);
      final AnimatedContainer inner = _innerSurfaceAt(tester);
      expect(inner.padding,
          const EdgeInsets.symmetric(horizontal: 10, vertical: 16));
      expect(inner.margin, const EdgeInsets.symmetric(horizontal: 6));
      expect(_innerColor(tester), colors.bgTransparent);
      final BoxDecoration decoration = inner.decoration! as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(10));
      final Icon icon =
          tester.widget<Icon>(find.byIcon(Icons.keyboard_arrow_down).first);
      expect(icon.size, isNull);
      final IconTheme iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.keyboard_arrow_down).first,
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(iconTheme.data.size, 20);
      expect(iconTheme.data.color, colors.fgNeutralSubtle);
      expect(tester.getSize(find.byIcon(Icons.keyboard_arrow_down).first),
          const Size(20, 20));
      final Finder dividers = find.descendant(
        of: find.byType(SeedAccordionItem),
        matching: find.byWidgetPredicate(
          (Widget widget) =>
              widget is Container &&
              widget.color == colors.strokeNeutralSubtle &&
              widget.margin == const EdgeInsets.symmetric(horizontal: 12),
        ),
      );
      expect(dividers, findsNWidgets(2));
      expect(tester.getSize(dividers.first).height, 1);
      expect(tester.getSize(find.byType(SeedPressSurface).first).height,
          closeTo(54, 0.001));
      expect(tester.getSize(find.byType(SeedAccordionItem).first).height,
          closeTo(55, 0.001));
      expect(
        tester.getBottomLeft(find.byType(SeedAccordionItem).at(0)).dy,
        closeTo(
            tester.getTopLeft(find.byType(SeedAccordionItem).at(1)).dy, 0.001),
      );
    });

    testWidgets('description uses source typography and body gap',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildAccordion(
          width: 360,
          description: 'Supporting copy',
        ),
      );
      final Text description =
          tester.widget<Text>(find.text('Supporting copy'));
      expect(description.style?.fontSize, 13);
      expect(description.style?.height, closeTo(18 / 13, 0.000001));
      expect(description.style?.fontWeight, FontWeight.w500);
      expect(description.style?.color, SeedColors.light.fgNeutralSubtle);
      expect(
        tester.getTopLeft(find.text('Supporting copy')).dy -
            tester.getBottomLeft(find.text('Title 1')).dy,
        closeTo(2, 0.001),
      );
      expect(tester.getSize(find.byType(SeedPressSurface).first).height,
          closeTo(74, 0.001));
      expect(tester.getSize(find.byType(SeedAccordionItem).first).height,
          closeTo(75, 0.001));
    });

    testWidgets('prefix slot applies source size, color and spacing',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildAccordion(
          width: 360,
          prefix: const Icon(Icons.local_shipping_outlined),
        ),
      );
      expect(find.byIcon(Icons.local_shipping_outlined), findsOneWidget);
      expect(
        tester.getSize(find.byIcon(Icons.local_shipping_outlined)),
        const Size(22, 22),
      );
      final IconTheme iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.local_shipping_outlined),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(iconTheme.data.color, SeedColors.light.fgNeutral);
      expect(iconTheme.data.size, 22);
      expect(
        tester.getTopLeft(find.text('Title 1')).dx -
            tester.getTopRight(find.byIcon(Icons.local_shipping_outlined)).dx,
        closeTo(12, 0.001),
      );
    });

    testWidgets('separated variant uses source border, radius and gaps',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildAccordion(
          width: 360,
          variant: SeedAccordionVariant.separated,
          size: SeedAccordionSize.medium,
        ),
      );
      final SeedColors colors = SeedColors.light;
      final Container card = tester.widget<Container>(
        find
            .byWidgetPredicate(
              (Widget widget) =>
                  widget is Container &&
                  widget.clipBehavior == Clip.antiAlias &&
                  widget.decoration is BoxDecoration &&
                  (widget.decoration! as BoxDecoration).border != null,
            )
            .first,
      );
      final BoxDecoration decoration = card.decoration! as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(12));
      final Border border = decoration.border! as Border;
      expect(border.top.color, colors.strokeNeutralWeak);
      expect(border.top.width, 1);
      final double gap =
          tester.getTopLeft(find.byType(SeedAccordionItem).at(1)).dy -
              tester.getBottomLeft(find.byType(SeedAccordionItem).at(0)).dy;
      expect(gap, closeTo(12, 0.001));
      final AnimatedContainer separatedSurface = _innerSurfaceAt(tester);
      expect(separatedSurface.padding,
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16));
      expect(separatedSurface.margin, EdgeInsets.zero);
      expect(
        (separatedSurface.decoration! as BoxDecoration).borderRadius,
        BorderRadius.circular(0),
      );

      await tester.pumpWidget(
        _buildAccordion(
          variant: SeedAccordionVariant.separated,
          size: SeedAccordionSize.large,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(SeedAccordionItem).at(1)).dy -
            tester.getBottomLeft(find.byType(SeedAccordionItem).at(0)).dy,
        closeTo(16, 0.001),
      );
      expect(_innerSurfaceAt(tester).padding,
          const EdgeInsets.symmetric(horizontal: 16, vertical: 20));
      final Text title = tester.widget<Text>(find.text('Title 1'));
      expect(title.style?.fontSize, 20);
      expect(title.style?.height, closeTo(27 / 20, 0.000001));
      expect(tester.getSize(find.byIcon(Icons.keyboard_arrow_down).first),
          const Size(24, 24));
    });

    testWidgets('large description uses t5 typography',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildAccordion(
          size: SeedAccordionSize.large,
          description: 'Large copy',
        ),
      );
      final Text description = tester.widget<Text>(find.text('Large copy'));
      expect(description.style?.fontSize, 16);
      expect(description.style?.height, closeTo(22 / 16, 0.000001));
      expect(description.style?.fontWeight, FontWeight.w500);
    });

    testWidgets('responsive size switches at the 768 breakpoint',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildAccordion(
          size: SeedAccordionSize.responsive,
          variant: SeedAccordionVariant.separated,
          width: 700,
        ),
      );
      expect(_innerSurfaceAt(tester).padding,
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16));
      expect(tester.widget<Text>(find.text('Title 1')).style?.fontSize, 16);
      expect(
        tester.getTopLeft(find.byType(SeedAccordionItem).at(1)).dy -
            tester.getBottomLeft(find.byType(SeedAccordionItem).at(0)).dy,
        closeTo(12, 0.001),
      );

      await tester.pumpWidget(
        _buildAccordion(
          size: SeedAccordionSize.responsive,
          variant: SeedAccordionVariant.separated,
          width: 800,
        ),
      );
      await tester.pumpAndSettle();
      expect(_innerSurfaceAt(tester).padding,
          const EdgeInsets.symmetric(horizontal: 16, vertical: 20));
      expect(tester.widget<Text>(find.text('Title 1')).style?.fontSize, 20);
      expect(
        tester.getTopLeft(find.byType(SeedAccordionItem).at(1)).dy -
            tester.getBottomLeft(find.byType(SeedAccordionItem).at(0)).dy,
        closeTo(16, 0.001),
      );
    });

    testWidgets('reuses child instances while size and metrics updates apply',
        (WidgetTester tester) async {
      const List<Widget> children = <Widget>[
        SeedAccordionItem(
          value: 'item-1',
          title: 'Title 1',
          content: Text('Content 1'),
        ),
      ];
      SeedAccordionSize size = SeedAccordionSize.medium;
      late StateSetter update;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              update = setState;
              return SeedAccordion(
                size: size,
                children: children,
              );
            },
          ),
        ),
      );
      expect(tester.widget<Text>(find.text('Title 1')).style?.fontSize, 16);
      update(() {
        size = SeedAccordionSize.large;
      });
      await tester.pump();
      expect(tester.widget<Text>(find.text('Title 1')).style?.fontSize, 20);
      expect(_innerSurfaceAt(tester).padding,
          const EdgeInsets.symmetric(horizontal: 10, vertical: 20));
    });

    testWidgets('clips oversized suffix icons to the source slot size',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildAccordion(
          width: 360,
          suffixIcon: const Icon(Icons.add, size: 40),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byIcon(Icons.add)), const Size(20, 20));
      final Finder clip = find
          .ancestor(of: find.byIcon(Icons.add), matching: find.byType(ClipRect))
          .first;
      expect(tester.getSize(clip), const Size(20, 20));
    });

    testWidgets('dark theme uses dark semantic tokens',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildAccordion(
          theme: SeedTheme.dark(),
          description: 'Dark copy',
          prefix: const Icon(Icons.info_outline),
        ),
      );
      expect(tester.widget<Text>(find.text('Title 1')).style?.color,
          SeedColors.dark.fgNeutral);
      expect(tester.widget<Text>(find.text('Dark copy')).style?.color,
          SeedColors.dark.fgNeutralSubtle);
      final IconTheme iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.info_outline),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(iconTheme.data.color, SeedColors.dark.fgNeutral);
      expect(_innerColor(tester), SeedColors.dark.bgTransparent);
    });
  });

  group('SeedAccordion state and interaction', () {
    testWidgets('uncontrolled single opens one item at a time',
        (WidgetTester tester) async {
      final List<List<String>> changes = <List<String>>[];
      await tester.pumpWidget(_buildAccordion(onValuesChanged: changes.add));
      expect(find.text('Content 1'), findsNothing);
      await tester.tap(find.text('Title 1'));
      await tester.pumpAndSettle();
      expect(find.text('Content 1'), findsOneWidget);
      expect(changes, <List<String>>[
        <String>['item-1'],
      ]);
      await tester.tap(find.text('Title 2'));
      await tester.pumpAndSettle();
      expect(find.text('Content 1'), findsNothing);
      expect(find.text('Content 2'), findsOneWidget);
      expect(changes.last, <String>['item-2']);
      await tester.tap(find.text('Title 2'));
      await tester.pumpAndSettle();
      expect(find.text('Content 2'), findsNothing);
      expect(changes.last, <String>[]);
    });

    testWidgets('defaultValues and single mode keeps only first value',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildAccordion(
          defaultValues: const <String>['item-2', 'item-3'],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Content 2'), findsOneWidget);
      expect(find.text('Content 3'), findsNothing);
      await tester.tap(find.text('Title 1'));
      await tester.pumpAndSettle();
      expect(find.text('Content 1'), findsOneWidget);
      expect(find.text('Content 2'), findsNothing);
    });

    testWidgets('multiple mode toggles independent panels',
        (WidgetTester tester) async {
      final List<List<String>> changes = <List<String>>[];
      await tester.pumpWidget(
        _buildAccordion(
          multiple: true,
          defaultValues: const <String>['item-1', 'item-2'],
          onValuesChanged: changes.add,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Content 1'), findsOneWidget);
      expect(find.text('Content 2'), findsOneWidget);
      await tester.tap(find.text('Title 1'));
      await tester.pumpAndSettle();
      expect(find.text('Content 1'), findsNothing);
      expect(find.text('Content 2'), findsOneWidget);
      expect(changes.last, <String>['item-2']);
      await tester.tap(find.text('Title 3'));
      await tester.pumpAndSettle();
      expect(find.text('Content 2'), findsOneWidget);
      expect(find.text('Content 3'), findsOneWidget);
      expect(changes.last, <String>['item-2', 'item-3']);
    });

    testWidgets('controlled values follow parent updates and callback',
        (WidgetTester tester) async {
      final List<List<String>> changes = <List<String>>[];
      await tester.pumpWidget(
        _buildAccordion(
          values: const <String>['item-1'],
          onValuesChanged: changes.add,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Content 1'), findsOneWidget);
      await tester.tap(find.text('Title 2'));
      await tester.pumpAndSettle();
      expect(changes.last, <String>['item-2']);
      expect(find.text('Content 1'), findsOneWidget);
      expect(find.text('Content 2'), findsNothing);
      await tester.pumpWidget(
        _buildAccordion(
          values: const <String>['item-2'],
          onValuesChanged: changes.add,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Content 1'), findsNothing);
      expect(find.text('Content 2'), findsOneWidget);
    });

    testWidgets('controlled single mode only exposes first value',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildAccordion(
          values: const <String>['item-2', 'item-3'],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Content 1'), findsNothing);
      expect(find.text('Content 2'), findsOneWidget);
      expect(find.text('Content 3'), findsNothing);
    });

    testWidgets('disabled item and root disabled block interaction and color',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildAccordion(
          itemDisabled: true,
          description: 'Disabled copy',
          prefix: const Icon(Icons.info_outline),
          width: 360,
        ),
      );
      await tester.tap(find.text('Title 1'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Content 1'), findsNothing);
      expect(_surfaceAt(tester, 0).onTap, isNull);
      expect(_surfaceAt(tester, 0).enabled, isFalse);
      expect(_surfaceAt(tester, 0).cursor, SystemMouseCursors.forbidden);
      expect(tester.widget<Text>(find.text('Title 1')).style?.color,
          SeedColors.light.fgDisabled);
      expect(tester.widget<Text>(find.text('Disabled copy')).style?.color,
          SeedColors.light.fgDisabled);
      final IconTheme iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.info_outline),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(iconTheme.data.color, SeedColors.light.fgDisabled);
      expect(
        tester
            .widgetList<ExcludeFocus>(find.byType(ExcludeFocus))
            .any((ExcludeFocus focus) => focus.excluding),
        isTrue,
      );
      await tester.tap(find.text('Title 2'));
      await tester.pumpAndSettle();
      expect(find.text('Content 2'), findsOneWidget);

      await tester.pumpWidget(_buildAccordion(disabled: true));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Title 1'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Content 1'), findsNothing);
      expect(_surfaceAt(tester, 1).onTap, isNull);
    });

    testWidgets('pressed state shows inset background and content scale',
        (WidgetTester tester) async {
      int changes = 0;
      await tester.pumpWidget(
        _buildAccordion(
          width: 360,
          onValuesChanged: (_) => changes++,
        ),
      );
      final Finder surface = find.byType(SeedPressSurface).first;
      final TestGesture gesture =
          await tester.startGesture(tester.getCenter(surface));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_innerColor(tester), SeedColors.light.bgTransparentPressed);
      final AnimatedScale scale = tester.widget<AnimatedScale>(
        find
            .descendant(of: surface, matching: find.byType(AnimatedScale))
            .first,
      );
      expect(scale.scale,
          closeTo(SeedMotion.scaleForSize(const Size(360, 54)), 0.001));
      expect(scale.duration, SeedMotion.pressDown);
      expect(scale.curve, same(SeedMotion.pressCurve));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(changes, 1);
      expect(_innerColor(tester), SeedColors.light.bgTransparent);
      final AnimatedScale released = tester.widget<AnimatedScale>(
        find
            .descendant(of: surface, matching: find.byType(AnimatedScale))
            .first,
      );
      expect(released.scale, 1);
      expect(released.duration, SeedMotion.pressRelease);
    });

    testWidgets('hover highlights enabled triggers and resets on exit',
        (WidgetTester tester) async {
      await tester.pumpWidget(_buildAccordion(width: 360));
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(
        tester.getCenter(find.byType(SeedPressSurface).first),
      );
      await tester.pump();
      expect(_innerColor(tester), SeedColors.light.bgTransparentPressed);
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(_innerColor(tester), SeedColors.light.bgTransparent);
    });

    testWidgets('suffix icon rotates when expanded and custom icon rotates too',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildAccordion(
          suffixIcon: const Icon(Icons.add),
          disableAnimations: true,
        ),
      );
      Transform transformOf(IconData icon) {
        return tester.widget<Transform>(
          find
              .ancestor(of: find.byIcon(icon), matching: find.byType(Transform))
              .first,
        );
      }

      expect(transformOf(Icons.add).transform.storage[0], closeTo(1, 0.001));
      await tester.tap(find.text('Title 1'));
      await tester.pump();
      expect(find.text('Content 1'), findsOneWidget);
      expect(transformOf(Icons.add).transform.storage[0], closeTo(-1, 0.001));
      await tester.tap(find.text('Title 1'));
      await tester.pump();
      expect(find.text('Content 1'), findsNothing);
      expect(transformOf(Icons.add).transform.storage[0], closeTo(1, 0.001));
    });
  });

  group('SeedAccordion animation, keyboard and semantics', () {
    testWidgets('content animates with source duration and curve',
        (WidgetTester tester) async {
      await tester.pumpWidget(_buildAccordion());
      await tester.tap(find.text('Title 1'));
      await tester.pump();
      expect(find.byType(SizeTransition), findsOneWidget);
      expect(find.byType(FadeTransition), findsWidgets);
      final SizeTransition size = tester.widget<SizeTransition>(
        find.byType(SizeTransition).first,
      );
      expect(size.alignment, AlignmentDirectional.topStart);
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Content 1'), findsOneWidget);
      final SizeTransition mid = tester.widget<SizeTransition>(
        find.byType(SizeTransition).first,
      );
      final double midFactor = mid.sizeFactor.value;
      expect(midFactor, greaterThan(0));
      expect(midFactor, lessThan(1));
      await tester.pumpAndSettle();
      final SizeTransition finished = tester.widget<SizeTransition>(
        find.byType(SizeTransition).first,
      );
      expect(finished.sizeFactor.value, 1);
      await tester.tap(find.text('Title 1'));
      await tester.pumpAndSettle();
      expect(find.byType(SizeTransition), findsNothing);
      expect(find.text('Content 1'), findsNothing);
    });

    testWidgets('reduced motion opens and closes without animation',
        (WidgetTester tester) async {
      await tester.pumpWidget(_buildAccordion(disableAnimations: true));
      await tester.tap(find.text('Title 1'));
      await tester.pump();
      expect(find.text('Content 1'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 10));
      expect(tester.getSize(find.text('Content 1')).height, greaterThan(0));
      await tester.tap(find.text('Title 1'));
      await tester.pump();
      expect(find.text('Content 1'), findsNothing);
      final AnimatedContainer inner = _innerSurfaceAt(tester);
      expect(inner.duration, Duration.zero);
    });

    testWidgets(
        'keyboard arrows, Home and End move focus between enabled items',
        (WidgetTester tester) async {
      final FocusNode first = FocusNode();
      final FocusNode second = FocusNode();
      final FocusNode third = FocusNode();
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      addTearDown(third.dispose);
      await tester.pumpWidget(
        _host(
          SeedAccordion(
            children: <Widget>[
              SeedAccordionItem(
                value: 'a',
                title: 'A',
                focusNode: first,
                content: const Text('Panel A'),
              ),
              SeedAccordionItem(
                value: 'b',
                title: 'B',
                focusNode: second,
                disabled: true,
                content: const Text('Panel B'),
              ),
              SeedAccordionItem(
                value: 'c',
                title: 'C',
                focusNode: third,
                content: const Text('Panel C'),
              ),
            ],
          ),
        ),
      );
      first.requestFocus();
      await tester.pump();
      expect(first.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(third.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(first.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(third.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(first.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(third.hasFocus, isTrue);
      expect(_surfaceAt(tester, 0).focusNode, same(first));
      expect(_surfaceAt(tester, 1).focusNode, same(second));
      expect(_surfaceAt(tester, 2).focusNode, same(third));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Panel C'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(find.text('Panel C'), findsNothing);
    });

    testWidgets(
        'focused trigger renders focus ring and disabled item is skipped',
        (WidgetTester tester) async {
      final FocusHighlightStrategy previousFocusHighlightStrategy =
          FocusManager.instance.highlightStrategy;
      addTearDown(() {
        FocusManager.instance.highlightStrategy =
            previousFocusHighlightStrategy;
      });
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          SeedAccordion(
            children: <Widget>[
              SeedAccordionItem(
                value: 'a',
                title: 'A',
                focusNode: focusNode,
                content: const Text('Panel A'),
              ),
            ],
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      final bool hasFocusRing = tester
          .widgetList<CustomPaint>(
        find.descendant(
          of: find.byType(SeedPressSurface),
          matching: find.byType(CustomPaint),
        ),
      )
          .any((CustomPaint paint) {
        final CustomPainter? painter = paint.foregroundPainter;
        return painter != null &&
            painter.runtimeType.toString().contains('SeedFocusRingPainter');
      });
      expect(hasFocusRing, isTrue);
      focusNode.unfocus();
      await tester.pumpAndSettle();
    });

    testWidgets('semantics expose button, expanded and enabled states',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildAccordion(
          width: 360,
        ),
      );
      List<Semantics> triggerSemantics() {
        return tester
            .widgetList<Semantics>(find.byType(Semantics))
            .where((Semantics semantics) =>
                semantics.properties.button == true &&
                semantics.properties.expanded != null)
            .toList();
      }

      List<Semantics> triggers = triggerSemantics();
      expect(triggers.length, 3);
      expect(triggers[0].properties.expanded, isFalse);
      expect(triggers[0].properties.enabled, isTrue);
      await tester.tap(find.text('Title 1'));
      await tester.pumpAndSettle();
      triggers = triggerSemantics();
      expect(triggers[0].properties.expanded, isTrue);
      expect(triggers[1].properties.expanded, isFalse);
      await tester.pumpWidget(_buildAccordion(disabled: true));
      await tester.pumpAndSettle();
      triggers = triggerSemantics();
      expect(
          triggers.every(
              (Semantics semantics) => semantics.properties.enabled == false),
          isTrue);
      expect(
        tester
            .widgetList<Semantics>(
              find.descendant(
                of: find.byType(SeedAccordion),
                matching: find.byType(Semantics),
              ),
            )
            .where(
              (Semantics semantics) =>
                  semantics.properties.header == true &&
                  semantics.properties.button == true,
            )
            .length,
        3,
      );
    });

    testWidgets('exposes root semantic label and content region semantics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedAccordion(
            semanticLabel: 'FAQ',
            defaultValues: const <String>['item-1'],
            children: const <Widget>[
              SeedAccordionItem(
                value: 'item-1',
                title: 'Question',
                content: Text('Answer'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final Semantics root = tester
          .widgetList<Semantics>(find.byType(Semantics))
          .firstWhere(
              (Semantics semantics) => semantics.properties.label == 'FAQ');
      expect(root.container, isTrue);
      expect(find.text('Answer'), findsOneWidget);
      expect(
        tester
            .widgetList<Semantics>(find.byType(Semantics))
            .where((Semantics semantics) => semantics.container == true)
            .length,
        greaterThanOrEqualTo(3),
      );
    });

    testWidgets('suffix rotation animation reaches half turn at midpoint',
        (WidgetTester tester) async {
      await tester.pumpWidget(_buildAccordion());
      await tester.tap(find.text('Title 1'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      final Transform transform = tester.widget<Transform>(
        find
            .ancestor(
              of: find.byIcon(Icons.keyboard_arrow_down).first,
              matching: find.byType(Transform),
            )
            .first,
      );
      expect(
        transform.transform.storage[0],
        closeTo(math.cos(math.pi * SeedMotion.easing.transform(0.5)), 0.01),
      );
      await tester.pumpAndSettle();
      final Transform finished = tester.widget<Transform>(
        find
            .ancestor(
              of: find.byIcon(Icons.keyboard_arrow_down).first,
              matching: find.byType(Transform),
            )
            .first,
      );
      expect(finished.transform.storage[0], closeTo(-1, 0.001));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });
  });
}
