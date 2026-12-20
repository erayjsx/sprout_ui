import 'dart:ui' show SemanticsRole;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

const Size _surfaceSize = Size(400, 800);

Future<void> _setSurface(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _host(
  Widget child, {
  ThemeData? theme,
  EdgeInsets padding = EdgeInsets.zero,
  double textScale = 1,
  double devicePixelRatio = 1,
  TargetPlatform? platform,
  bool disableAnimations = false,
}) {
  final ThemeData resolvedTheme = theme ?? SeedTheme.light();
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: platform == null
        ? resolvedTheme
        : resolvedTheme.copyWith(platform: platform),
    home: MediaQuery(
      data: MediaQueryData(
        size: _surfaceSize,
        padding: padding,
        devicePixelRatio: devicePixelRatio,
        textScaler: TextScaler.linear(textScale),
        disableAnimations: disableAnimations,
      ),
      child: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: child,
        ),
      ),
    ),
  );
}

List<SeedBottomNavigationItem> _items({
  VoidCallback? onSettingsTap,
}) {
  return <SeedBottomNavigationItem>[
    const SeedBottomNavigationItem(
      value: 'home',
      label: 'Home',
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
    ),
    const SeedBottomNavigationItem(
      value: 'search',
      label: 'Search',
      icon: Icon(Icons.search),
    ),
    SeedBottomNavigationItem(
      value: 'chat',
      label: 'Chat',
      icon: const Icon(Icons.chat_bubble_outline),
      badge: const SeedBottomNavigationBadge.large(count: 8),
    ),
    const SeedBottomNavigationItem(
      value: 'disabled',
      label: 'Disabled',
      icon: Icon(Icons.block),
      enabled: false,
    ),
    SeedBottomNavigationItem(
      value: 'profile',
      label: 'Profile',
      icon: const Icon(Icons.person_outline),
      badge: const SeedBottomNavigationBadge.small(),
      onTap: onSettingsTap,
    ),
  ];
}

BoxDecoration _rootDecoration(WidgetTester tester) {
  final Iterable<DecoratedBox> boxes = tester.widgetList<DecoratedBox>(
    find.descendant(
      of: find.byType(SeedBottomNavigation),
      matching: find.byType(DecoratedBox),
    ),
  );
  return boxes.firstWhere((DecoratedBox box) {
    final Decoration decoration = box.decoration;
    return decoration is BoxDecoration &&
        decoration.border is Border &&
        (decoration.border! as Border).top.width > 0;
  }).decoration as BoxDecoration;
}

SeedPressSurface _pressSurface(WidgetTester tester, int index) {
  return tester.widget<SeedPressSurface>(
    find.byType(SeedPressSurface).at(index),
  );
}

IconThemeData _iconTheme(WidgetTester tester, IconData icon) {
  final IconTheme theme = tester.widget<IconTheme>(
    find
        .ancestor(of: find.byIcon(icon), matching: find.byType(IconTheme))
        .first,
  );
  return theme.data;
}

Semantics _selectedSemantics(WidgetTester tester, String label) {
  final Iterable<Semantics> semantics = tester.widgetList<Semantics>(
    find.ancestor(of: find.text(label), matching: find.byType(Semantics)),
  );
  return semantics.firstWhere(
    (Semantics item) => item.properties.selected != null,
  );
}

void main() {
  group('SeedBottomNavigation', () {
    testWidgets('renders source layout, tokens and default selection',
        (WidgetTester tester) async {
      await _setSurface(tester, _surfaceSize);
      await tester.pumpWidget(_host(SeedBottomNavigation(items: _items())));
      final SeedColors colors = SeedColors.light;
      expect(find.byType(SeedBottomNavigation).evaluate().length, 1);
      expect(find.byType(SeedPressSurface), findsNWidgets(5));
      expect(tester.getSize(find.byType(SeedBottomNavigation)).height, 56);
      final BoxDecoration decoration = _rootDecoration(tester);
      expect(decoration.color, colors.bgLayer);
      expect(
        (decoration.border! as Border).top.color,
        colors.strokeNeutralMuted,
      );
      expect(
        tester.getSize(find.byType(SeedBottomNavigation)).width,
        400,
      );
      for (int index = 0; index < 5; index++) {
        expect(
          tester.getSize(find.byType(SeedPressSurface).at(index)).width,
          closeTo(80, 0.001),
        );
        expect(
          tester.getSize(find.byType(SeedPressSurface).at(index)).height,
          56,
        );
        expect(
            _pressSurface(tester, index).backgroundColor, colors.bgTransparent);
        expect(
          _pressSurface(tester, index).pressedBackgroundColor,
          colors.bgLayerDefaultPressed,
        );
        expect(_pressSurface(tester, index).isButton, isTrue);
      }
      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.byIcon(Icons.home_outlined), findsNothing);
      expect(_iconTheme(tester, Icons.home).color, colors.fgNeutral);
      expect(_iconTheme(tester, Icons.home).size, 24);
      expect(
        _iconTheme(tester, Icons.search).color,
        colors.fgNeutralSubtle,
      );
      expect(_iconTheme(tester, Icons.block).color, colors.fgDisabled);
      final Text selectedLabel = tester.widget<Text>(find.text('Home'));
      expect(selectedLabel.style?.fontSize, 13);
      expect(selectedLabel.style?.height, closeTo(18 / 13, 0.000001));
      expect(selectedLabel.style?.fontWeight, FontWeight.w700);
      expect(selectedLabel.style?.color, colors.fgNeutral);
      final Text unselectedLabel = tester.widget<Text>(find.text('Search'));
      expect(unselectedLabel.style?.fontSize, 13);
      expect(unselectedLabel.style?.fontWeight, FontWeight.w500);
      expect(unselectedLabel.style?.color, colors.fgNeutralSubtle);
      final Text disabledLabel = tester.widget<Text>(find.text('Disabled'));
      expect(disabledLabel.style?.color, colors.fgDisabled);
      final Offset homeCenter = tester.getCenter(find.byIcon(Icons.home));
      final Offset homeLabelCenter = tester.getCenter(find.text('Home'));
      expect(homeLabelCenter.dy - homeCenter.dy, closeTo(24 / 2 + 4 + 9, 0.6));
    });

    testWidgets('selection is uncontrolled and controlled with callbacks',
        (WidgetTester tester) async {
      await _setSurface(tester, _surfaceSize);
      final List<String> changes = <String>[];
      int itemTaps = 0;
      await tester.pumpWidget(
        _host(
          SeedBottomNavigation(
            items: _items(onSettingsTap: () => itemTaps++),
            onValueChange: changes.add,
          ),
        ),
      );
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      expect(changes, <String>['search']);
      expect(
          _iconTheme(tester, Icons.search).color, SeedColors.light.fgNeutral);
      expect(_iconTheme(tester, Icons.home_outlined).color,
          SeedColors.light.fgNeutralSubtle);
      await tester.tap(find.text('Search'));
      await tester.pump();
      expect(changes, <String>['search']);
      await tester.tap(find.text('Profile'));
      await tester.pump();
      expect(changes, <String>['search', 'profile']);
      expect(itemTaps, 1);
      await tester.tap(find.text('Disabled'));
      await tester.pump();
      expect(changes, <String>['search', 'profile']);
      expect(itemTaps, 1);

      await tester.pumpWidget(
        _host(
          SeedBottomNavigation(
            key: const ValueKey<String>('controlled'),
            items: _items(),
            selectedValue: 'chat',
            onValueChange: changes.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_iconTheme(tester, Icons.chat_bubble_outline).color,
          SeedColors.light.fgNeutral);
      await tester.tap(find.text('Search'));
      await tester.pump();
      expect(changes.last, 'search');
      expect(_iconTheme(tester, Icons.chat_bubble_outline).color,
          SeedColors.light.fgNeutral);
      expect(_iconTheme(tester, Icons.search).color,
          SeedColors.light.fgNeutralSubtle);
    });

    testWidgets('disabled item blocks interaction and exposes semantics',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await _setSurface(tester, _surfaceSize);
      await tester.pumpWidget(_host(SeedBottomNavigation(items: _items())));
      final Semantics selected = _selectedSemantics(tester, 'Home');
      expect(selected.properties.selected, isTrue);
      expect(selected.properties.enabled, isTrue);
      final Semantics unselected = _selectedSemantics(tester, 'Search');
      expect(unselected.properties.selected, isFalse);
      final Semantics disabled = _selectedSemantics(tester, 'Disabled');
      expect(disabled.properties.selected, isFalse);
      expect(disabled.properties.enabled, isFalse);
      expect(_pressSurface(tester, 3).enabled, isFalse);
      expect(_pressSurface(tester, 3).onTap, isNull);
      expect(_pressSurface(tester, 3).cursor, SystemMouseCursors.forbidden);
      expect(
        tester.getSemantics(find.text('Home')).label,
        contains('Home'),
      );
      final List<Semantics> itemSemantics = tester
          .widgetList<Semantics>(
            find.ancestor(
              of: find.text('Home'),
              matching: find.byType(Semantics),
            ),
          )
          .toList();
      expect(
        itemSemantics.any((Semantics item) => item.properties.button == true),
        isTrue,
      );
      expect(
        itemSemantics.any((Semantics item) => item.properties.enabled == true),
        isTrue,
      );
      handle.dispose();
    });

    testWidgets('supports semantic label override',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await _setSurface(tester, _surfaceSize);
      await tester.pumpWidget(
        _host(
          SeedBottomNavigation(
            semanticLabel: 'Main navigation',
            items: const <SeedBottomNavigationItem>[
              SeedBottomNavigationItem(
                value: 'a',
                label: 'Visible',
                semanticLabel: 'Home tab',
                icon: Icon(Icons.home),
              ),
              SeedBottomNavigationItem(
                value: 'b',
                label: 'Other',
                icon: Icon(Icons.search),
              ),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Main navigation'), findsOneWidget);
      expect(find.bySemanticsLabel('Home tab'), findsOneWidget);
      final Semantics tabSemantics = _selectedSemantics(tester, 'Visible');
      expect(tabSemantics.properties.button, isTrue);
      expect(tabSemantics.properties.selected, isTrue);
      expect(tabSemantics.properties.enabled, isTrue);
      expect(tabSemantics.properties.label, 'Home tab');
      handle.dispose();
    });

    testWidgets('badges support small dots, large counts and custom slot',
        (WidgetTester tester) async {
      await _setSurface(tester, _surfaceSize);
      await tester.pumpWidget(
        _host(
          const SeedBottomNavigation(
            defaultValue: 'large',
            items: <SeedBottomNavigationItem>[
              SeedBottomNavigationItem(
                value: 'small',
                label: 'Small',
                icon: Icon(Icons.notifications),
                badge: SeedBottomNavigationBadge.small(),
              ),
              SeedBottomNavigationItem(
                value: 'large',
                label: 'Large',
                icon: Icon(Icons.chat),
                badge: SeedBottomNavigationBadge.large(count: 120),
              ),
              SeedBottomNavigationItem(
                value: 'zero',
                label: 'Zero',
                icon: Icon(Icons.mail),
                badge: SeedBottomNavigationBadge.large(count: 0),
              ),
              SeedBottomNavigationItem(
                value: 'custom',
                label: 'Custom',
                icon: Icon(Icons.star),
                badge: Text('NEW'),
              ),
            ],
          ),
        ),
      );
      expect(find.text('99+'), findsOneWidget);
      final Text largeText = tester.widget<Text>(find.text('99+'));
      expect(largeText.style?.fontSize, 11);
      expect(largeText.style?.height, closeTo(15 / 11, 0.000001));
      expect(largeText.style?.fontWeight, FontWeight.w700);
      expect(largeText.style?.color, SeedColors.light.fgOnBrandSolid);
      final Finder largeBadge = find.ancestor(
        of: find.text('99+'),
        matching: find.byType(Container),
      );
      final Container largeContainer =
          tester.widgetList<Container>(largeBadge).firstWhere((Container c) {
        final Decoration? decoration = c.decoration;
        return decoration is BoxDecoration &&
            decoration.color == SeedColors.light.bgBrandSolid;
      });
      expect(largeContainer.constraints?.minWidth, 18);
      expect(largeContainer.constraints?.minHeight, 18);
      expect(largeContainer.padding, const EdgeInsets.symmetric(horizontal: 4));
      expect(
        tester.getSize(find.byType(SeedBottomNavigation)).height,
        56,
      );
      expect(find.text('0'), findsNothing);
      expect(find.text('NEW'), findsOneWidget);
      final Finder smallBadge = find.descendant(
        of: find.byType(SeedBottomNavigation),
        matching: find.byWidgetPredicate((Widget widget) {
          if (widget is! Container) {
            return false;
          }
          final Decoration? decoration = widget.decoration;
          return widget.constraints ==
                  const BoxConstraints.tightFor(width: 6, height: 6) &&
              decoration is BoxDecoration &&
              decoration.color == SeedColors.light.bgBrandSolid &&
              decoration.borderRadius ==
                  BorderRadius.circular(SeedRadii.standard.full);
        }),
      );
      expect(smallBadge, findsOneWidget);
    });

    testWidgets('small and large badge constructors validate arguments',
        (WidgetTester tester) async {
      expect(
        () => SeedBottomNavigationBadge(
          size: SeedBottomNavigationBadgeSize.small,
          count: 1,
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedBottomNavigationBadge(
          size: SeedBottomNavigationBadgeSize.large,
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedBottomNavigationBadge(
          size: SeedBottomNavigationBadgeSize.small,
          label: 'Hi',
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedBottomNavigationBadge.large(label: 'Hi'),
        returnsNormally,
      );
    });

    testWidgets('applies safe area, width cap and disables text scaling',
        (WidgetTester tester) async {
      await _setSurface(tester, const Size(900, 800));
      await tester.pumpWidget(
        _host(
          SeedBottomNavigation(items: _items()),
          padding: const EdgeInsets.fromLTRB(12, 0, 8, 24),
          textScale: 2,
        ),
      );
      expect(tester.getSize(find.byType(SeedBottomNavigation)).height, 80);
      expect(tester.getSize(find.byType(SeedBottomNavigation)).width, 900);
      final Rect first = tester.getRect(find.byType(SeedPressSurface).first);
      final Rect last = tester.getRect(find.byType(SeedPressSurface).last);
      final double availableWidth = 900 - 12 - 8;
      expect(first.left, closeTo(12 + (availableWidth - 480) / 2, 0.001));
      expect(
        last.right,
        closeTo(900 - 8 - (availableWidth - 480) / 2, 0.001),
      );
      expect(first.width, closeTo(96, 0.001));
      expect(last.width, closeTo(96, 0.001));
      final MediaQuery media = tester.widget<MediaQuery>(
        find
            .ancestor(of: find.text('Home'), matching: find.byType(MediaQuery))
            .first,
      );
      expect(media.data.textScaler, TextScaler.noScaling);

      await tester.pumpWidget(
        _host(
          const SeedBottomNavigation(
            key: ValueKey<String>('no-safe'),
            includeSafeArea: false,
            maxWidth: null,
            items: <SeedBottomNavigationItem>[
              SeedBottomNavigationItem(
                value: 'a',
                label: 'A',
                icon: Icon(Icons.home),
              ),
              SeedBottomNavigationItem(
                value: 'b',
                label: 'B',
                icon: Icon(Icons.search),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(12, 0, 8, 24),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(SeedBottomNavigation)).height, 56);
      expect(
        tester.getSize(find.byType(SeedPressSurface).first).width,
        closeTo(450, 0.001),
      );
    });

    testWidgets('supports dark tokens, custom colors and focus ring',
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
      await _setSurface(tester, _surfaceSize);
      await tester.pumpWidget(
        _host(
          SeedBottomNavigation(
            backgroundColor: SeedColors.dark.bgLayerFloating,
            borderColor: SeedColors.dark.strokeNeutralWeak,
            items: <SeedBottomNavigationItem>[
              SeedBottomNavigationItem(
                value: 'home',
                label: 'Home',
                icon: const Icon(Icons.home),
                focusNode: focusNode,
              ),
              const SeedBottomNavigationItem(
                value: 'search',
                label: 'Search',
                icon: Icon(Icons.search),
              ),
            ],
            onValueChange: (String value) {},
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final BoxDecoration decoration = _rootDecoration(tester);
      expect(decoration.color, SeedColors.dark.bgLayerFloating);
      expect(
        (decoration.border! as Border).top.color,
        SeedColors.dark.strokeNeutralWeak,
      );
      expect(_iconTheme(tester, Icons.home).color, SeedColors.dark.fgNeutral);
      expect(_iconTheme(tester, Icons.search).color,
          SeedColors.dark.fgNeutralSubtle);
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);
      final bool hasFocusRing = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.byType(SeedPressSurface).first,
              matching: find.byType(CustomPaint),
            ),
          )
          .any((CustomPaint paint) =>
              paint.foregroundPainter != null &&
              paint.foregroundPainter.runtimeType
                  .toString()
                  .contains('SeedFocusRingPainter'));
      expect(hasFocusRing, isTrue);
    });

    testWidgets('standalone item supports selected state and taps',
        (WidgetTester tester) async {
      await _setSurface(tester, _surfaceSize);
      int taps = 0;
      await tester.pumpWidget(
        _host(
          Center(
            child: SeedBottomNavigationItem(
              value: 'standalone',
              label: 'Standalone',
              icon: const Icon(Icons.star),
              selected: true,
              onTap: () => taps++,
            ),
          ),
        ),
      );
      expect(_iconTheme(tester, Icons.star).color, SeedColors.light.fgNeutral);
      await tester.tap(find.text('Standalone'));
      await tester.pump();
      expect(taps, 1);
      final Semantics semantics = _selectedSemantics(tester, 'Standalone');
      expect(semantics.properties.selected, isTrue);
    });

    testWidgets('positions small and large badges with source insets',
        (WidgetTester tester) async {
      await _setSurface(tester, _surfaceSize);
      await tester.pumpWidget(
        _host(
          SeedBottomNavigation(
            items: <SeedBottomNavigationItem>[
              const SeedBottomNavigationItem(
                value: 'small',
                label: 'Small',
                icon: Icon(Icons.notifications),
                badge: SeedBottomNavigationBadge.small(),
              ),
              SeedBottomNavigationItem(
                value: 'large',
                label: 'Large',
                icon: const Icon(Icons.chat),
                badge: const SeedBottomNavigationBadge.large(count: 9),
              ),
            ],
          ),
        ),
      );
      final Rect smallIcon = tester.getRect(find.byIcon(Icons.notifications));
      final Finder smallFinder = find.descendant(
        of: find.byType(SeedBottomNavigation),
        matching: find.byWidgetPredicate((Widget widget) {
          if (widget is! Container) {
            return false;
          }
          final Decoration? decoration = widget.decoration;
          return widget.constraints ==
                  const BoxConstraints.tightFor(width: 6, height: 6) &&
              decoration is BoxDecoration &&
              decoration.color == SeedColors.light.bgBrandSolid;
        }),
      );
      final Rect smallRect = tester.getRect(smallFinder);
      expect(smallRect.left, closeTo(smallIcon.left + 17, 0.001));
      expect(smallRect.top, closeTo(smallIcon.top + 1, 0.001));
      expect(smallRect.size, const Size(6, 6));

      final Rect largeIcon = tester.getRect(find.byIcon(Icons.chat));
      final Finder largeFinder = find.ancestor(
        of: find.text('9'),
        matching: find.byType(Container),
      );
      final Container largeContainer =
          tester.widgetList<Container>(largeFinder).firstWhere((Container c) {
        final Decoration? decoration = c.decoration;
        return decoration is BoxDecoration &&
            decoration.color == SeedColors.light.bgBrandSolid;
      });
      final Rect largeRect = tester.getRect(
        find.byWidget(largeContainer),
      );
      expect(largeRect.left, closeTo(largeIcon.left + 16, 0.001));
      expect(largeRect.top, closeTo(largeIcon.top - 4, 0.001));
      expect(largeRect.bottom, closeTo(largeIcon.top + 14, 0.001));
    });

    testWidgets('uses iOS hairline divider and ignores max width on iOS',
        (WidgetTester tester) async {
      await _setSurface(tester, const Size(900, 800));
      await tester.pumpWidget(
        _host(
          SeedBottomNavigation(items: _items()),
          platform: TargetPlatform.iOS,
          devicePixelRatio: 2,
        ),
      );
      final BoxDecoration decoration = _rootDecoration(tester);
      final Border border = decoration.border! as Border;
      expect(border.top.width, closeTo(0.5, 0.000001));
      expect(border.top.color, SeedColors.light.strokeNeutralMuted);
      expect(
        tester.getSize(find.byType(SeedPressSurface).first).width,
        closeTo(180, 0.001),
      );
      expect(
        tester.getSize(find.byType(SeedPressSurface).last).width,
        closeTo(180, 0.001),
      );
    });

    testWidgets('exposes navigation role semantics',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await _setSurface(tester, _surfaceSize);
      await tester.pumpWidget(_host(SeedBottomNavigation(items: _items())));
      expect(
        tester.getSemantics(find.byType(SeedBottomNavigation)).role,
        SemanticsRole.navigation,
      );
      handle.dispose();
    });

    testWidgets('validates constructor arguments', (WidgetTester tester) async {
      await _setSurface(tester, _surfaceSize);
      await tester.pumpWidget(
        _host(
          const SeedBottomNavigation(
            items: <SeedBottomNavigationItem>[],
          ),
        ),
      );
      expect(tester.takeException(), isA<AssertionError>());
      expect(
        () => SeedBottomNavigation(
          items: _items(),
          height: 0,
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedBottomNavigation(
          items: _items(),
          maxWidth: 0,
        ),
        throwsAssertionError,
      );
    });
  });
}
