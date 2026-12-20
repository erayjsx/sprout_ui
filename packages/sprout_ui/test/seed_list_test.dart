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
            body: Center(
              child: SizedBox(width: 360, child: child),
            ),
          ),
        );
      },
    ),
  );
}

AnimatedPositioned _backgroundPosition(WidgetTester tester) {
  return tester.widget<AnimatedPositioned>(
    find.descendant(
      of: find.byType(SeedListItem),
      matching: find.byType(AnimatedPositioned),
    ),
  );
}

AnimatedContainer _backgroundContainer(WidgetTester tester) {
  return tester.widget<AnimatedContainer>(
    find.descendant(
      of: find.byType(AnimatedPositioned),
      matching: find.byType(AnimatedContainer),
    ),
  );
}

Color? _backgroundColor(WidgetTester tester) {
  final Decoration? decoration = _backgroundContainer(tester).decoration;
  return decoration is BoxDecoration ? decoration.color : null;
}

BorderRadius? _backgroundRadius(WidgetTester tester) {
  final Decoration? decoration = _backgroundContainer(tester).decoration;
  return decoration is BoxDecoration
      ? decoration.borderRadius as BorderRadius?
      : null;
}

SeedPressSurface _surfaceOf(WidgetTester tester) {
  return tester.widget<SeedPressSurface>(
    find.descendant(
      of: find.byType(SeedListItem),
      matching: find.byType(SeedPressSurface),
    ),
  );
}

List<double> _ancestorScales(WidgetTester tester, String text) {
  final Iterable<Transform> transforms = tester
      .widgetList<Transform>(
        find.ancestor(of: find.text(text), matching: find.byType(Transform)),
      )
      .toList();
  return transforms
      .map((Transform transform) => transform.transform.storage[0])
      .toList();
}

IconThemeData _iconThemeOf(WidgetTester tester, IconData icon) {
  final Finder finder = find
      .ancestor(of: find.byIcon(icon), matching: find.byType(IconTheme))
      .first;
  return tester.widget<IconTheme>(finder).data;
}

void main() {
  group('SeedListHeader', () {
    testWidgets('renders source default mediumWeak header styles',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedListHeader(title: 'List header')),
      );
      final Text title = tester.widget<Text>(find.text('List header'));
      expect(title.style?.fontSize, 14);
      expect(title.style?.height, closeTo(19 / 14, 0.000001));
      expect(title.style?.fontWeight, FontWeight.w500);
      expect(title.style?.color, SeedColors.light.fgNeutralSubtle);
      final Padding padding = tester.widget<Padding>(
        find.descendant(
          of: find.byType(SeedListHeader),
          matching: find.byType(Padding),
        ),
      );
      expect(
        padding.padding,
        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      );
    });

    testWidgets('renders boldSolid variant and trailing action with gap',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedListHeader(
            label: 'Bold header',
            trailing: const Icon(Icons.help_outline),
            variant: SeedListHeaderVariant.boldSolid,
          ),
        ),
      );
      final Text title = tester.widget<Text>(find.text('Bold header'));
      expect(title.style?.fontSize, 14);
      expect(title.style?.height, closeTo(19 / 14, 0.000001));
      expect(title.style?.fontWeight, FontWeight.w700);
      expect(title.style?.color, SeedColors.light.fgNeutral);
      expect(find.byIcon(Icons.help_outline), findsOneWidget);
      final double titleRight = tester.getTopRight(find.text('Bold header')).dx;
      final double trailingLeft =
          tester.getTopLeft(find.byIcon(Icons.help_outline)).dx;
      expect(trailingLeft - titleRight, closeTo(10, 0.01));
    });

    testWidgets('supports trailing text, child content, and header semantics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedListHeader(
            child: Text('Custom title'),
            trailingText: 'See all',
            semanticLabel: 'Section header',
          ),
        ),
      );
      expect(find.text('Custom title'), findsOneWidget);
      final DefaultTextStyle defaultStyle = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('Custom title'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(defaultStyle.style.fontSize, 14);
      expect(defaultStyle.style.fontWeight, FontWeight.w500);
      expect(defaultStyle.style.color, SeedColors.light.fgNeutralSubtle);
      final Text trailing = tester.widget<Text>(find.text('See all'));
      expect(trailing.style?.fontSize, 14);
      expect(trailing.style?.color, SeedColors.light.fgNeutralSubtle);
      final Iterable<Semantics> semantics = tester.widgetList<Semantics>(
        find.descendant(
          of: find.byType(SeedListHeader),
          matching: find.byType(Semantics),
        ),
      );
      final Semantics headerSemantics = semantics.firstWhere(
        (Semantics item) => item.properties.header == true,
      );
      expect(headerSemantics.properties.label, 'Section header');
    });

    testWidgets('rejects conflicting title and trailing sources', (
      WidgetTester tester,
    ) async {
      expect(
        () => SeedListHeader(title: 'A', label: 'B'),
        throwsAssertionError,
      );
      expect(
        () => SeedListHeader(title: 'A', child: const SizedBox()),
        throwsAssertionError,
      );
      expect(
        () => SeedListHeader(
          title: 'A',
          trailing: const SizedBox(),
          action: const SizedBox(),
        ),
        throwsAssertionError,
      );
    });
  });

  group('SeedListItem', () {
    testWidgets('renders source defaults without interaction',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedList(
            children: <Widget>[
              SeedListItem(
                title: 'Title',
                description: 'Description',
              ),
            ],
          ),
        ),
      );
      final Text title = tester.widget<Text>(find.text('Title'));
      expect(title.style?.fontSize, 16);
      expect(title.style?.height, closeTo(22 / 16, 0.000001));
      expect(title.style?.fontWeight, FontWeight.w400);
      expect(title.style?.color, SeedColors.light.fgNeutral);
      final Text detail = tester.widget<Text>(find.text('Description'));
      expect(detail.style?.fontSize, 13);
      expect(detail.style?.height, closeTo(18 / 13, 0.000001));
      expect(detail.style?.fontWeight, FontWeight.w400);
      expect(detail.style?.color, SeedColors.light.fgNeutralSubtle);
      expect(
        tester.getTopLeft(find.text('Description')).dy -
            tester.getBottomLeft(find.text('Title')).dy,
        closeTo(2, 0.01),
      );
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.isButton, isFalse);
      expect(surface.onTap, isNull);
      expect(surface.enabled, isTrue);
      expect(_backgroundColor(tester), SeedColors.light.bgTransparent);
      expect(_backgroundPosition(tester).left, 0);
      expect(_backgroundPosition(tester).right, 0);
      expect(_backgroundRadius(tester), BorderRadius.circular(0));
      final SeedListItem item = tester.widget<SeedListItem>(
        find.byType(SeedListItem),
      );
      expect(item.align, SeedListItemAlign.center);
      expect(item.scaleScope, SeedListScaleScope.content);
      expect(tester.getSize(find.byType(SeedListItem)).height, 66);
    });

    testWidgets('renders prefix icon, prefix avatar, suffix icon, and text',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedList(
            children: <Widget>[
              SeedListItem(
                title: 'Icon item',
                prefixIcon: Icon(Icons.person_outline),
                suffixIcon: Icon(Icons.chevron_right),
                trailingText: 'Trailing',
              ),
              SeedListItem(
                title: 'Avatar item',
                prefixAvatar: SizedBox(key: ValueKey<String>('avatar')),
              ),
            ],
          ),
        ),
      );
      expect(
        tester.getSize(find.byIcon(Icons.person_outline)),
        const Size(22, 22),
      );
      final IconThemeData prefixTheme =
          _iconThemeOf(tester, Icons.person_outline);
      expect(prefixTheme.color, SeedColors.light.fgNeutral);
      expect(prefixTheme.size, 22);
      expect(
        tester.getSize(find.byIcon(Icons.chevron_right)),
        const Size(18, 18),
      );
      final IconThemeData suffixTheme =
          _iconThemeOf(tester, Icons.chevron_right);
      expect(suffixTheme.color, SeedColors.light.fgNeutralSubtle);
      expect(suffixTheme.size, 18);
      final Text trailing = tester.widget<Text>(find.text('Trailing'));
      expect(trailing.style?.fontSize, 16);
      expect(trailing.style?.height, closeTo(22 / 16, 0.000001));
      expect(trailing.style?.color, SeedColors.light.fgNeutralSubtle);
      expect(
        tester.getTopLeft(find.byIcon(Icons.chevron_right)).dx -
            tester.getTopRight(find.text('Trailing')).dx,
        closeTo(4, 0.01),
      );
      expect(
        tester.getTopLeft(find.text('Icon item')).dx -
            tester.getTopRight(find.byIcon(Icons.person_outline)).dx,
        closeTo(12, 0.01),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey<String>('avatar'))),
        const Size(48, 48),
      );
    });

    testWidgets('clips oversized explicit prefix and suffix icons to slots',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedList(
            children: <Widget>[
              SeedListItem(
                title: 'Icon item',
                prefixIcon: Icon(Icons.person_outline, size: 32),
                suffixIcon: Icon(Icons.chevron_right, size: 32),
              ),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byIcon(Icons.person_outline)),
        const Size(22, 22),
      );
      expect(
        tester.getSize(find.byIcon(Icons.chevron_right)),
        const Size(18, 18),
      );
      final Finder prefixClip = find
          .ancestor(
            of: find.byIcon(Icons.person_outline),
            matching: find.byType(ClipRect),
          )
          .first;
      final Finder suffixClip = find
          .ancestor(
            of: find.byIcon(Icons.chevron_right),
            matching: find.byType(ClipRect),
          )
          .first;
      expect(tester.getSize(prefixClip), const Size(22, 22));
      expect(tester.getSize(suffixClip), const Size(18, 18));
    });

    testWidgets('supports leading, description, and suffix aliases',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedList(
            children: <Widget>[
              SeedListItem(
                label: 'Label',
                detail: 'Detail',
                leading: Icon(Icons.star_outline),
                action: Icon(Icons.arrow_forward),
              ),
            ],
          ),
        ),
      );
      expect(find.text('Label'), findsOneWidget);
      expect(find.text('Detail'), findsOneWidget);
      expect(find.byIcon(Icons.star_outline), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
      expect(
        tester
            .widget<IconTheme>(
              find
                  .ancestor(
                    of: find.byIcon(Icons.arrow_forward),
                    matching: find.byType(IconTheme),
                  )
                  .first,
            )
            .data
            .size,
        18,
      );
    });

    testWidgets('renders highlighted and selected visual state',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedList(
            children: <Widget>[
              SeedListItem(title: 'Highlighted', highlighted: true),
              SeedListItem(title: 'Selected', selected: true),
            ],
          ),
        ),
      );
      expect(find.text('Highlighted'), findsOneWidget);
      final Iterable<AnimatedContainer> containers =
          tester.widgetList<AnimatedContainer>(
        find.descendant(
          of: find.byType(AnimatedPositioned),
          matching: find.byType(AnimatedContainer),
        ),
      );
      for (final AnimatedContainer container in containers) {
        final BoxDecoration decoration = container.decoration! as BoxDecoration;
        expect(decoration.color, SeedColors.light.bgBrandWeak);
        expect(decoration.borderRadius, BorderRadius.circular(0));
      }
      final Iterable<Semantics> semantics = tester.widgetList<Semantics>(
        find.descendant(
          of: find.byType(SeedListItem),
          matching: find.byType(Semantics),
        ),
      );
      expect(
        semantics.any((Semantics item) => item.properties.selected == true),
        isTrue,
      );
    });

    testWidgets('presses with source colors, inset, radius, and content scale',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedList(
            itemBorderRadius: 8,
            children: <Widget>[
              SeedListItem(
                title: 'Pressable',
                description: 'Detail',
                highlighted: true,
                onTap: () => taps++,
              ),
            ],
          ),
        ),
      );
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(SeedPressSurface)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(_backgroundPosition(tester).left, 6);
      expect(_backgroundPosition(tester).right, 6);
      expect(_backgroundColor(tester), SeedColors.light.bgBrandWeakPressed);
      expect(_backgroundRadius(tester), BorderRadius.circular(8));
      final List<double> scales = _ancestorScales(tester, 'Pressable');
      expect(scales.length, greaterThanOrEqualTo(2));
      expect(scales.first, lessThan(1));
      expect(scales.last, closeTo(1, 0.000001));
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(taps, 1);
      expect(_backgroundPosition(tester).left, 0);
      expect(_backgroundPosition(tester).right, 0);
      expect(_backgroundColor(tester), SeedColors.light.bgBrandWeak);
      expect(_backgroundRadius(tester), BorderRadius.circular(0));
      expect(
        _ancestorScales(tester, 'Pressable').every(
          (double scale) => (scale - 1).abs() < 0.000001,
        ),
        isTrue,
      );
    });

    testWidgets('root scale scope scales whole surface instead of content only',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedListItem(
            title: 'Root scale',
            scaleScope: SeedListScaleScope.root,
            onPressed: () {},
          ),
        ),
      );
      expect(_backgroundRadius(tester), BorderRadius.circular(0));
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(SeedPressSurface)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(_backgroundColor(tester), SeedColors.light.bgTransparentPressed);
      final List<double> scales = _ancestorScales(tester, 'Root scale');
      expect(scales.length, 1);
      expect(scales.single, lessThan(1));
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
    });

    testWidgets('uses default pressed radius and item override',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedList(
            children: <Widget>[
              SeedListItem(title: 'Default', onTap: _noop),
            ],
          ),
        ),
      );
      final TestGesture first = await tester.startGesture(
        tester.getCenter(find.byType(SeedPressSurface)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(_backgroundRadius(tester), BorderRadius.circular(10));
      await first.up();
      await tester.pump();

      await tester.pumpWidget(
        _host(
          SeedListItem(
            title: 'Override',
            borderRadius: 12,
            onTap: () {},
          ),
        ),
      );
      final TestGesture second = await tester.startGesture(
        tester.getCenter(find.byType(SeedPressSurface)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(_backgroundRadius(tester), BorderRadius.circular(12));
      await second.up();
      await tester.pump();
    });

    testWidgets('accounts for list item border radius scope',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedList(
            itemBorderRadius: 14,
            children: <Widget>[
              SeedListItem(title: 'Scoped', onTap: _noop),
            ],
          ),
        ),
      );
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(SeedPressSurface)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(_backgroundRadius(tester), BorderRadius.circular(14));
      await gesture.up();
      await tester.pump();
    });

    testWidgets('disabled item uses disabled colors and blocks interaction',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedList(
            children: <Widget>[
              SeedListItem(
                title: 'Disabled',
                description: 'Detail',
                prefixIcon: const Icon(Icons.person_outline),
                suffixIcon: const Icon(Icons.chevron_right),
                trailingText: 'Text',
                enabled: false,
                onTap: () => taps++,
              ),
            ],
          ),
        ),
      );
      expect(
        tester.widget<Text>(find.text('Disabled')).style?.color,
        SeedColors.light.fgDisabled,
      );
      expect(
        tester.widget<Text>(find.text('Detail')).style?.color,
        SeedColors.light.fgDisabled,
      );
      expect(
        _iconThemeOf(tester, Icons.person_outline).color,
        SeedColors.light.fgDisabled,
      );
      expect(
        _iconThemeOf(tester, Icons.chevron_right).color,
        SeedColors.light.fgDisabled,
      );
      expect(
        tester.widget<Text>(find.text('Text')).style?.color,
        SeedColors.light.fgNeutralSubtle,
      );
      final SeedPressSurface surface = _surfaceOf(tester);
      expect(surface.enabled, isFalse);
      expect(surface.onTap, isNull);
      expect(surface.isButton, isFalse);
      expect(surface.cursor, SystemMouseCursors.forbidden);
      await tester.tap(find.text('Disabled'), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
      final Iterable<Semantics> semantics = tester.widgetList<Semantics>(
        find.descendant(
          of: find.byType(SeedListItem),
          matching: find.byType(Semantics),
        ),
      );
      expect(
        semantics.any((Semantics item) => item.properties.enabled == false),
        isTrue,
      );
    });

    testWidgets('supports top alignment, custom padding, and title widgets',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedList(
            children: <Widget>[
              SeedListItem(
                titleWidget: const Text('Custom title'),
                description: 'Long description',
                prefixAvatar: const SizedBox(key: ValueKey<String>('a')),
                align: SeedListItemAlign.top,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                onTap: () {},
              ),
            ],
          ),
        ),
      );
      final Row row = tester.widget<Row>(
        find
            .ancestor(
              of: find.text('Custom title'),
              matching: find.byType(Row),
            )
            .first,
      );
      expect(row.crossAxisAlignment, CrossAxisAlignment.start);
      final Iterable<Padding> paddings = tester.widgetList<Padding>(
        find.ancestor(
          of: find.text('Custom title'),
          matching: find.byType(Padding),
        ),
      );
      expect(
        paddings.any(
          (Padding padding) =>
              padding.padding ==
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
        isTrue,
      );
      final DefaultTextStyle style = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('Custom title'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(style.style.fontSize, 16);
      expect(style.style.color, SeedColors.light.fgNeutral);
    });

    testWidgets('reduced motion disables content scaling but keeps color',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedListItem(
            title: 'Reduced',
            onTap: () {},
          ),
          disableAnimations: true,
        ),
      );
      expect(_backgroundPosition(tester).duration, Duration.zero);
      expect(_backgroundContainer(tester).duration, Duration.zero);
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(SeedPressSurface)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(_backgroundColor(tester), SeedColors.light.bgTransparentPressed);
      expect(_backgroundPosition(tester).left, 6);
      expect(
        _ancestorScales(tester, 'Reduced').every(
          (double scale) => (scale - 1).abs() < 0.000001,
        ),
        isTrue,
      );
      await gesture.up();
      await tester.pump();
    });

    testWidgets('supports dark theme tokens', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedList(
            children: <Widget>[
              SeedListItem(
                title: 'Dark',
                description: 'Detail',
                highlighted: true,
                prefixIcon: Icon(Icons.person_outline),
                suffixIcon: Icon(Icons.chevron_right),
              ),
            ],
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(
        tester.widget<Text>(find.text('Dark')).style?.color,
        SeedColors.dark.fgNeutral,
      );
      expect(
        tester.widget<Text>(find.text('Detail')).style?.color,
        SeedColors.dark.fgNeutralSubtle,
      );
      expect(
        _iconThemeOf(tester, Icons.person_outline).color,
        SeedColors.dark.fgNeutral,
      );
      expect(
        _iconThemeOf(tester, Icons.chevron_right).color,
        SeedColors.dark.fgNeutralSubtle,
      );
      expect(_backgroundColor(tester), SeedColors.dark.bgBrandWeak);
    });

    testWidgets('forwards focus node and renders focus ring when interactive',
        (WidgetTester tester) async {
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          SeedListItem(
            title: 'Focus',
            focusNode: focusNode,
            onTap: () {},
          ),
        ),
      );
      expect(_surfaceOf(tester).focusNode, same(focusNode));
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);
      final bool hasFocusRing = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.byType(SeedPressSurface),
              matching: find.byType(CustomPaint),
            ),
          )
          .any((CustomPaint paint) => paint.foregroundPainter != null);
      expect(hasFocusRing, isTrue);
      focusNode.unfocus();
      await tester.pumpAndSettle();
    });

    testWidgets('rejects invalid slot combinations', (
      WidgetTester tester,
    ) async {
      expect(
        () => SeedListItem(),
        throwsAssertionError,
      );
      expect(
        () => SeedListItem(title: 'A', label: 'B'),
        throwsAssertionError,
      );
      expect(
        () => SeedListItem(
          title: 'A',
          titleWidget: const Text('B'),
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedListItem(
          title: 'A',
          description: 'B',
          detail: 'C',
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedListItem(
          title: 'A',
          prefix: const SizedBox(),
          prefixIcon: const Icon(Icons.add),
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedListItem(
          title: 'A',
          suffix: const SizedBox(),
          action: const SizedBox(),
        ),
        throwsAssertionError,
      );
    });
  });
}

void _noop() {}
