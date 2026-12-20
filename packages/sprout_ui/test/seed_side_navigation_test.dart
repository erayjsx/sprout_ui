import 'dart:ui' show SemanticsRole;

import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
  Size size = const Size(1440, 900),
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? SeedTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        final MediaQueryData media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            size: size,
            disableAnimations: disableAnimations,
          ),
          child: Scaffold(
            body: child,
          ),
        );
      },
    ),
  );
}

Widget _navigationHost(
  Widget navigation, {
  ThemeData? theme,
  bool disableAnimations = false,
  Size size = const Size(1440, 900),
}) {
  return _host(
    Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        navigation,
        const Expanded(child: SizedBox()),
      ],
    ),
    theme: theme,
    disableAnimations: disableAnimations,
    size: size,
  );
}

Finder _surfaceFor(WidgetTester tester, String label) {
  return find
      .ancestor(
        of: find.text(label),
        matching: find.byType(SeedPressSurface),
      )
      .first;
}

BoxDecoration? _neutralDecoration(WidgetTester tester) {
  final Iterable<DecoratedBox> boxes = tester.widgetList<DecoratedBox>(
    find.descendant(
      of: find.byType(SeedSideNavigation),
      matching: find.byType(DecoratedBox),
    ),
  );
  for (final DecoratedBox box in boxes) {
    final Decoration decoration = box.decoration;
    if (decoration is BoxDecoration &&
        decoration.color == SeedColors.light.palette.gray100) {
      return decoration;
    }
  }
  return null;
}

class _ControlledNavigationHost extends StatefulWidget {
  const _ControlledNavigationHost({
    super.key,
    required this.initialCollapsed,
  });

  final bool initialCollapsed;

  @override
  State<_ControlledNavigationHost> createState() =>
      _ControlledNavigationHostState();
}

class _ControlledNavigationHostState extends State<_ControlledNavigationHost> {
  late bool _collapsed;
  final List<bool> changes = <bool>[];

  @override
  void initState() {
    super.initState();
    _collapsed = widget.initialCollapsed;
  }

  void _handleChanged(bool collapsed) {
    changes.add(collapsed);
  }

  void _setCollapsed(bool collapsed) {
    setState(() {
      _collapsed = collapsed;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SeedSideNavigation(
      collapsed: _collapsed,
      onCollapsedChanged: _handleChanged,
      header: const SeedSideNavigationHeader(
        child: Align(
          alignment: Alignment.centerRight,
          child: SeedSideNavigationTrigger(),
        ),
      ),
      child: SeedSideNavigationContent(
        children: <Widget>[
          SeedSideNavigationGroup(
            children: <Widget>[
              SeedSideNavigationItem(
                label: 'Home',
                prefixIcon: const Icon(Icons.home),
                selected: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void main() {
  group('SeedSideNavigation', () {
    testWidgets('renders source-backed surface, groups and items',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _navigationHost(
          SeedSideNavigation(
            semanticLabel: 'Main navigation',
            header: const SeedSideNavigationHeader(
              child:
                  SizedBox(key: ValueKey<String>('header-child'), height: 40),
            ),
            footer: const SeedSideNavigationFooter(
              child:
                  SizedBox(key: ValueKey<String>('footer-child'), height: 44),
            ),
            child: SeedSideNavigationContent(
              children: <Widget>[
                SeedSideNavigationGroup(
                  children: <Widget>[
                    SeedSideNavigationItem(
                      label: 'Home',
                      prefixIcon: const Icon(Icons.home),
                      selected: true,
                      onTap: () {},
                    ),
                    SeedSideNavigationItem(
                      label: 'Disabled',
                      prefixIcon: const Icon(Icons.block),
                      disabled: true,
                      onTap: () {},
                    ),
                  ],
                ),
                SeedSideNavigationGroup(
                  label: 'Content',
                  children: <Widget>[
                    SeedSideNavigationItem(
                      label: 'Docs',
                      prefixIcon: const Icon(Icons.description),
                      badge: const SeedBadge(label: 'N'),
                      suffix: const Icon(Icons.open_in_new),
                      onTap: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(SeedSideNavigation)).width, 240);
      final BoxDecoration? decoration = _neutralDecoration(tester);
      expect(decoration, isNotNull);
      expect(decoration!.color, SeedColors.light.palette.gray100);
      final Border border = decoration.border! as Border;
      expect(border.right.width, 1);
      expect(border.right.color, SeedColors.light.strokeNeutralMuted);

      final EdgeInsets headerPadding = tester
          .widget<Padding>(
            find
                .ancestor(
                  of: find.byKey(const ValueKey<String>('header-child')),
                  matching: find.byType(Padding),
                )
                .first,
          )
          .padding as EdgeInsets;
      expect(headerPadding, const EdgeInsets.all(8));
      final Size headerSize = tester.getSize(
        find.ancestor(
          of: find.byKey(const ValueKey<String>('header-child')),
          matching: find.byType(SeedSideNavigationHeader),
        ),
      );
      expect(headerSize.height, 64);

      final EdgeInsets footerPadding = tester
          .widget<Padding>(
            find
                .ancestor(
                  of: find.byKey(const ValueKey<String>('footer-child')),
                  matching: find.byType(Padding),
                )
                .first,
          )
          .padding as EdgeInsets;
      expect(footerPadding, const EdgeInsets.all(8));

      final Text groupLabel = tester.widget<Text>(find.text('Content'));
      expect(groupLabel.style?.fontSize, 14);
      expect(groupLabel.style?.height, closeTo(19 / 14, 0.000001));
      expect(groupLabel.style?.fontWeight, FontWeight.w700);
      expect(groupLabel.style?.color, SeedColors.light.fgNeutralMuted);
      expect(groupLabel.maxLines, 1);
      expect(groupLabel.overflow, TextOverflow.ellipsis);

      final Text selectedLabel = tester.widget<Text>(find.text('Home'));
      expect(selectedLabel.style?.fontSize, 14);
      expect(selectedLabel.style?.height, closeTo(19 / 14, 0.000001));
      expect(selectedLabel.style?.fontWeight, FontWeight.w500);
      expect(selectedLabel.style?.color, SeedColors.light.fgNeutral);
      final Finder selectedFinder = _surfaceFor(tester, 'Home');
      final SeedPressSurface selectedSurface =
          tester.widget<SeedPressSurface>(selectedFinder);
      expect(selectedSurface.backgroundColor,
          SeedColors.light.bgTransparentSelected);
      expect(selectedSurface.pressedBackgroundColor,
          SeedColors.light.bgTransparentSelectedPressed);
      expect(selectedSurface.borderRadius, BorderRadius.circular(10));
      expect(
          selectedSurface.padding, const EdgeInsets.symmetric(horizontal: 8));
      expect(selectedSurface.minHeight, 44);
      expect(selectedSurface.isButton, isTrue);
      expect(tester.getSize(selectedFinder).height, 44);
      expect(tester.getSize(selectedFinder).width, 224);

      final IconTheme selectedIconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.home),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(selectedIconTheme.data.size, 20);
      expect(selectedIconTheme.data.color, SeedColors.light.fgNeutral);

      final Text disabledLabel = tester.widget<Text>(find.text('Disabled'));
      expect(disabledLabel.style?.color, SeedColors.light.fgDisabled);
      final SeedPressSurface disabledSurface =
          tester.widget<SeedPressSurface>(_surfaceFor(tester, 'Disabled'));
      expect(disabledSurface.enabled, isFalse);
      expect(disabledSurface.onTap, isNull);
      final IconTheme disabledIconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.block),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(disabledIconTheme.data.color, SeedColors.light.fgDisabled);

      final Text mutedLabel = tester.widget<Text>(find.text('Docs'));
      expect(mutedLabel.style?.color, SeedColors.light.fgNeutralMuted);
      final IconTheme mutedIconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.description),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(mutedIconTheme.data.size, 20);
      expect(mutedIconTheme.data.color, SeedColors.light.palette.gray600);
      final IconTheme suffixTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.open_in_new),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(suffixTheme.data.size, 16);
      expect(suffixTheme.data.color, SeedColors.light.fgNeutralSubtle);
      expect(find.text('N'), findsOneWidget);
    });

    testWidgets('handles item taps and exposes navigation semantics',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      int homeTaps = 0;
      await tester.pumpWidget(
        _navigationHost(
          SeedSideNavigation(
            semanticLabel: 'Main navigation',
            child: SeedSideNavigationContent(
              children: <Widget>[
                SeedSideNavigationGroup(
                  children: <Widget>[
                    SeedSideNavigationItem(
                      label: 'Home',
                      selected: true,
                      onTap: () => homeTaps++,
                    ),
                    SeedSideNavigationItem(
                      label: 'Docs',
                      onTap: () => homeTaps++,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      final SemanticsNode rootNode =
          tester.getSemantics(find.byType(SeedSideNavigation));
      expect(rootNode.role, SemanticsRole.navigation);
      expect(rootNode.label, 'Main navigation');
      expect(find.bySemanticsLabel('Home'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics && widget.properties.selected == true,
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Home'));
      await tester.pump();
      expect(homeTaps, 1);
      await tester.tap(find.text('Docs'));
      await tester.pump();
      expect(homeTaps, 2);
      handle.dispose();
    });

    testWidgets('renders trigger with source metrics and toggles collapsed',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _navigationHost(
          SeedSideNavigation(
            defaultCollapsed: true,
            onCollapsedChanged: changes.add,
            header: const SeedSideNavigationHeader(
              child: Align(
                alignment: Alignment.centerRight,
                child: SeedSideNavigationTrigger(),
              ),
            ),
            child: SeedSideNavigationContent(
              children: <Widget>[
                SeedSideNavigationGroup(
                  label: 'Content',
                  children: <Widget>[
                    SeedSideNavigationItem(
                      label: 'Home',
                      prefixIcon: const Icon(Icons.home),
                      selected: true,
                      badge: const SeedBadge(label: 'N'),
                      suffix: const Icon(Icons.open_in_new),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(SeedSideNavigation)).width, 56);
      expect(find.text('Content'), findsNothing);
      expect(find.text('Home'), findsNothing);
      expect(find.text('N'), findsNothing);
      expect(find.byIcon(Icons.open_in_new), findsNothing);
      expect(find.byIcon(Icons.home), findsOneWidget);

      final Finder triggerFinder = find.byType(SeedSideNavigationTrigger);
      final Finder triggerSurfaceFinder = find.descendant(
        of: triggerFinder,
        matching: find.byType(SeedPressSurface),
      );
      final SeedPressSurface triggerSurface =
          tester.widget<SeedPressSurface>(triggerSurfaceFinder);
      expect(triggerSurface.backgroundColor, SeedColors.light.bgTransparent);
      expect(triggerSurface.pressedBackgroundColor,
          SeedColors.light.bgTransparentPressed);
      expect(triggerSurface.borderRadius, BorderRadius.circular(8));
      expect(triggerSurface.padding, const EdgeInsets.all(10));
      expect(triggerSurface.minWidth, 40);
      expect(triggerSurface.minHeight, 40);
      expect(triggerSurface.isButton, isTrue);
      expect(triggerSurface.semanticLabel, '사이드바 열기');
      expect(tester.getSize(triggerSurfaceFinder), const Size(40, 40));
      final IconTheme triggerIconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.view_sidebar_outlined),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(triggerIconTheme.data.size, 18);
      expect(triggerIconTheme.data.color, SeedColors.light.fgNeutralSubtle);

      await tester.tap(triggerFinder);
      await tester.pumpAndSettle();
      expect(changes, <bool>[false]);
      expect(tester.getSize(find.byType(SeedSideNavigation)).width, 240);
      expect(find.text('Content'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('N'), findsOneWidget);
      expect(find.byIcon(Icons.open_in_new), findsOneWidget);
      expect(
        tester.widget<SeedPressSurface>(triggerSurfaceFinder).semanticLabel,
        '사이드바 닫기',
      );
    });

    testWidgets('supports controlled collapsed state and custom trigger tap',
        (WidgetTester tester) async {
      final GlobalKey<_ControlledNavigationHostState> key =
          GlobalKey<_ControlledNavigationHostState>();
      await tester.pumpWidget(
        _navigationHost(
          _ControlledNavigationHost(key: key, initialCollapsed: true),
        ),
      );
      expect(tester.getSize(find.byType(SeedSideNavigation)).width, 56);
      await tester.tap(find.byType(SeedSideNavigationTrigger));
      await tester.pumpAndSettle();
      expect(key.currentState!.changes, <bool>[false]);
      expect(tester.getSize(find.byType(SeedSideNavigation)).width, 56);
      key.currentState!._setCollapsed(false);
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(SeedSideNavigation)).width, 240);
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('supports transparent tone and dark theme tokens',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _navigationHost(
          SeedSideNavigation(
            tone: SeedSideNavigationTone.transparent,
            child: SeedSideNavigationContent(
              children: <Widget>[
                SeedSideNavigationGroup(
                  children: <Widget>[
                    SeedSideNavigationItem(
                      label: 'Home',
                      prefixIcon: const Icon(Icons.home),
                      selected: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      final BoxDecoration? transparentDecoration = _neutralDecoration(tester);
      expect(transparentDecoration, isNull);
      final Iterable<DecoratedBox> boxes = tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(SeedSideNavigation),
          matching: find.byType(DecoratedBox),
        ),
      );
      bool foundTransparent = false;
      for (final DecoratedBox box in boxes) {
        final Decoration decoration = box.decoration;
        if (decoration is BoxDecoration &&
            decoration.color == SeedColors.light.bgTransparent &&
            decoration.border == null) {
          foundTransparent = true;
        }
      }
      expect(foundTransparent, isTrue);

      await tester.pumpWidget(
        _navigationHost(
          SeedSideNavigation(
            child: SeedSideNavigationContent(
              children: <Widget>[
                SeedSideNavigationGroup(
                  label: 'Menu',
                  children: <Widget>[
                    SeedSideNavigationItem(
                      label: 'Home',
                      prefixIcon: const Icon(Icons.home),
                      selected: true,
                    ),
                    SeedSideNavigationItem(
                      label: 'Docs',
                      disabled: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          theme: SeedTheme.dark(),
        ),
      );
      await tester.pumpAndSettle();
      final Text selectedLabel = tester.widget<Text>(find.text('Home'));
      expect(selectedLabel.style?.color, SeedColors.dark.fgNeutral);
      final SeedPressSurface selectedSurface =
          tester.widget<SeedPressSurface>(_surfaceFor(tester, 'Home'));
      expect(selectedSurface.backgroundColor,
          SeedColors.dark.bgTransparentSelected);
      expect(
        tester.widget<Text>(find.text('Menu')).style?.color,
        SeedColors.dark.fgNeutralMuted,
      );
      expect(
        tester.widget<Text>(find.text('Docs')).style?.color,
        SeedColors.dark.fgDisabled,
      );
    });

    testWidgets('supports collapsible items, auto-open and disabled state',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _navigationHost(
          SeedSideNavigation(
            child: SeedSideNavigationContent(
              children: <Widget>[
                SeedSideNavigationGroup(
                  children: <Widget>[
                    const SeedSideNavigationCollapsible(
                      label: 'Channel',
                      prefixIcon: Icon(Icons.public),
                      children: <SeedSideNavigationItem>[
                        SeedSideNavigationItem(label: 'General'),
                      ],
                    ),
                    const SeedSideNavigationCollapsible(
                      label: 'Settings',
                      defaultOpen: true,
                      children: <SeedSideNavigationItem>[
                        SeedSideNavigationItem(label: 'General setting'),
                      ],
                    ),
                    SeedSideNavigationCollapsible(
                      label: 'Notice',
                      children: const <SeedSideNavigationItem>[
                        SeedSideNavigationItem(label: 'Urgent', selected: true),
                        SeedSideNavigationItem(label: 'All'),
                      ],
                    ),
                    const SeedSideNavigationCollapsible(
                      label: 'Locked',
                      disabled: true,
                      children: <SeedSideNavigationItem>[
                        SeedSideNavigationItem(label: 'Secret'),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('General'), findsNothing);
      expect(find.text('General setting'), findsOneWidget);
      expect(find.text('Urgent'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Secret'), findsNothing);
      final List<AnimatedRotation> rotations = tester
          .widgetList<AnimatedRotation>(find.byType(AnimatedRotation))
          .toList();
      expect(rotations.length, 4);
      expect(rotations[0].turns, 0.5);
      expect(rotations[1].turns, 0);
      expect(rotations[2].turns, 0);

      await tester.tap(find.text('Channel'));
      await tester.pumpAndSettle();
      expect(find.text('General'), findsOneWidget);
      final List<AnimatedRotation> afterOpen = tester
          .widgetList<AnimatedRotation>(find.byType(AnimatedRotation))
          .toList();
      expect(afterOpen[0].turns, 0);

      await tester.tap(find.text('Channel'));
      await tester.pumpAndSettle();
      expect(find.text('General'), findsNothing);

      await tester.tap(find.text('Locked'));
      await tester.pumpAndSettle();
      expect(find.text('Secret'), findsNothing);

      await tester.tap(find.text('Notice'));
      await tester.pumpAndSettle();
      expect(find.text('Urgent'), findsNothing);
      expect(find.text('All'), findsNothing);
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics && widget.properties.expanded == false,
        ),
        findsWidgets,
      );
    });

    testWidgets('hides collapsible children when collapsed and expands on tap',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _navigationHost(
          SeedSideNavigation(
            defaultCollapsed: true,
            child: SeedSideNavigationContent(
              children: <Widget>[
                SeedSideNavigationGroup(
                  children: <Widget>[
                    SeedSideNavigationCollapsible(
                      label: 'Notice',
                      prefixIcon: const Icon(Icons.campaign),
                      children: const <SeedSideNavigationItem>[
                        SeedSideNavigationItem(label: 'Urgent', selected: true),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(SeedSideNavigation)).width, 56);
      expect(find.text('Urgent'), findsNothing);
      expect(find.text('Notice'), findsNothing);
      expect(find.byIcon(Icons.campaign), findsOneWidget);
      final SeedPressSurface collapsedTrigger =
          tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
      expect(collapsedTrigger.backgroundColor,
          SeedColors.light.bgTransparentSelected);
      await tester.tap(find.byIcon(Icons.campaign));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(SeedSideNavigation)).width, 240);
      expect(find.text('Notice'), findsOneWidget);
      expect(find.text('Urgent'), findsOneWidget);
    });

    testWidgets('shows scrolled divider and supports inset alongside content',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SeedSideNavigation(
                  child: SeedSideNavigationContent(
                    children: <Widget>[
                      SeedSideNavigationGroup(
                        children: List<Widget>.generate(
                          12,
                          (int index) => SeedSideNavigationItem(
                            label: 'Item $index',
                            onTap: () {},
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SeedSideNavigationInset(
                  child: SizedBox(height: 600),
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Item 0'), findsOneWidget);
      final Finder scrollFinder = find.descendant(
        of: find.byType(SeedSideNavigationContent),
        matching: find.byType(SingleChildScrollView),
      );
      await tester.drag(scrollFinder, const Offset(0, -200));
      await tester.pump();
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is AnimatedContainer &&
              widget.decoration is BoxDecoration &&
              (widget.decoration! as BoxDecoration).color ==
                  SeedColors.light.strokeNeutralMuted,
        ),
        findsOneWidget,
      );
    });

    testWidgets('auto-collapses below the large breakpoint and clips',
        (WidgetTester tester) async {
      Widget buildNavigation() {
        return SeedSideNavigation(
          child: SeedSideNavigationContent(
            children: <Widget>[
              SeedSideNavigationGroup(
                children: <Widget>[
                  SeedSideNavigationItem(
                    label: 'Home',
                    prefixIcon: const Icon(Icons.home),
                  ),
                ],
              ),
            ],
          ),
        );
      }

      await tester.pumpWidget(
        _navigationHost(
          buildNavigation(),
          size: const Size(1024, 900),
        ),
      );
      expect(tester.getSize(find.byType(SeedSideNavigation)).width, 56);
      expect(find.text('Home'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(SeedSideNavigation),
          matching: find.byType(ClipRect),
        ),
        findsWidgets,
      );
      await tester.pumpWidget(
        _navigationHost(
          buildNavigation(),
          size: const Size(1440, 900),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(SeedSideNavigation)).width, 240);
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('skips width animation when disableAnimations is true',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _navigationHost(
          SeedSideNavigation(
            defaultCollapsed: true,
            child: SeedSideNavigationContent(
              children: <Widget>[
                SeedSideNavigationGroup(
                  children: <Widget>[
                    SeedSideNavigationItem(
                      label: 'Home',
                      prefixIcon: const Icon(Icons.home),
                    ),
                  ],
                ),
              ],
            ),
          ),
          disableAnimations: true,
        ),
      );
      final AnimatedContainer container = tester
          .widget<AnimatedContainer>(find.byType(AnimatedContainer).first);
      expect(container.duration, Duration.zero);
    });
  });
}
