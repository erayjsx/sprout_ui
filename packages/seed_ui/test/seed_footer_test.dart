import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:seed_ui/seed_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    themeAnimationDuration: Duration.zero,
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

const ValueKey<String> _linkStyleKey =
    ValueKey<String>('seed_footer_link_text_style');

AnimatedDefaultTextStyle _linkTextStyle(WidgetTester tester) {
  return tester.widget<AnimatedDefaultTextStyle>(
    find.descendant(
      of: find.byType(SeedFooterLinkText),
      matching: find.byKey(_linkStyleKey),
    ),
  );
}

Future<void> _pumpAtWidth(
  WidgetTester tester,
  Widget child, {
  double width = 1400,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      themeAnimationDuration: Duration.zero,
      theme: SeedTheme.light(),
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('SeedFooter', () {
    testWidgets('applies source container padding, max width, and centering',
        (WidgetTester tester) async {
      await _pumpAtWidth(
        tester,
        const SeedFooter(
          children: <Widget>[
            Text('Upper'),
            Text('Lower'),
          ],
        ),
      );
      final Finder paddingFinder = find
          .descendant(
            of: find.byType(SeedFooter),
            matching: find.byType(Padding),
          )
          .first;
      final Padding padding = tester.widget<Padding>(paddingFinder);
      expect(
        padding.padding,
        const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      );
      final Rect upper = tester.getRect(find.text('Upper'));
      final Rect lower = tester.getRect(find.text('Lower'));
      expect(
        tester.getSize(paddingFinder),
        Size(1040, lower.bottom - upper.top + 80),
      );
      expect(tester.getTopLeft(paddingFinder), const Offset(180, 0));
      expect(lower.top - upper.bottom, closeTo(16, 0.01));
      expect(upper.left, closeTo(212, 0.01));
      expect(lower.left, closeTo(212, 0.01));
      final ConstrainedBox constrained = tester.widget<ConstrainedBox>(
        find
            .descendant(
              of: find.byType(SeedFooter),
              matching: find.byType(ConstrainedBox),
            )
            .first,
      );
      expect(constrained.constraints.maxWidth, 1040);
    });

    testWidgets('respects narrow viewports and custom maxWidth, padding, gap',
        (WidgetTester tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await _pumpAtWidth(
        tester,
        const SeedFooter(
          children: <Widget>[
            Text('A'),
            Text('B'),
          ],
        ),
        width: 360,
      );
      final Finder paddingFinder = find
          .descendant(
            of: find.byType(SeedFooter),
            matching: find.byType(Padding),
          )
          .first;
      expect(tester.getSize(paddingFinder).width, 360);
      expect(tester.getTopLeft(paddingFinder), Offset.zero);
      final Rect upper = tester.getRect(find.text('A'));
      final Rect lower = tester.getRect(find.text('B'));
      expect(upper.left, closeTo(32, 0.01));
      expect(lower.top - upper.bottom, closeTo(16, 0.01));

      await _pumpAtWidth(
        tester,
        const SeedFooter(
          maxWidth: 600,
          padding: EdgeInsets.all(8),
          gap: 4,
          semanticLabel: 'Footer',
          children: <Widget>[
            Text('C'),
            Text('D'),
          ],
        ),
      );
      final Finder customPaddingFinder = find
          .descendant(
            of: find.byType(SeedFooter),
            matching: find.byType(Padding),
          )
          .first;
      expect(tester.widget<Padding>(customPaddingFinder).padding,
          const EdgeInsets.all(8));
      expect(tester.getSize(customPaddingFinder).width, 600);
      expect(tester.getTopLeft(customPaddingFinder).dx, 400);
      final Rect c = tester.getRect(find.text('C'));
      final Rect d = tester.getRect(find.text('D'));
      expect(d.top - c.bottom, closeTo(4, 0.01));
      expect(find.bySemanticsLabel('Footer'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('SeedFooterLinkText', () {
    testWidgets('renders medium recipe defaults and taps', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedFooterLinkText(
            label: '개인정보처리방침',
            onTap: () => taps++,
          ),
        ),
      );
      expect(find.text('개인정보처리방침'), findsOneWidget);
      final AnimatedDefaultTextStyle animated = _linkTextStyle(tester);
      expect(animated.style.fontSize, 14);
      expect(animated.style.height, closeTo(19 / 14, 0.000001));
      expect(animated.style.fontWeight, FontWeight.w500);
      expect(animated.style.color, SeedColors.light.fgNeutralMuted);
      expect(animated.duration, SeedMotion.colorTransition);
      expect(animated.curve, SeedMotion.easing);
      expect(find.byType(Icon), findsNothing);
      expect(find.bySemanticsLabel('개인정보처리방침'), findsOneWidget);
      final dynamic node =
          tester.getSemantics(find.bySemanticsLabel('개인정보처리방침'));
      expect(node.flagsCollection.isLink, isTrue);
      expect(node.flagsCollection.isEnabled.toBoolOrNull(), isTrue);
      await tester.tap(find.text('개인정보처리방침'));
      await tester.pump();
      expect(taps, 1);
      semantics.dispose();
    });

    testWidgets('renders large recipe styles and active press color',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedFooterLinkText(
            label: '회사 소개',
            size: SeedFooterLinkTextSize.large,
            onTap: () => taps++,
          ),
        ),
      );
      AnimatedDefaultTextStyle animated = _linkTextStyle(tester);
      expect(animated.style.fontSize, 16);
      expect(animated.style.height, closeTo(22 / 16, 0.000001));
      expect(animated.style.fontWeight, FontWeight.w500);
      expect(animated.style.color, SeedColors.light.fgNeutral);
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(SeedFooterLinkText)),
      );
      await tester.pump();
      animated = _linkTextStyle(tester);
      expect(animated.style.color, SeedColors.light.fgNeutralSubtle);
      await gesture.up();
      await tester.pump();
      expect(taps, 1);
      animated = _linkTextStyle(tester);
      expect(animated.style.color, SeedColors.light.fgNeutral);

      await tester.pumpWidget(
        _host(
          SeedFooterLinkText(
            key: const ValueKey<String>('medium-press'),
            label: '이용약관',
            onTap: () {},
          ),
        ),
      );
      expect(
          _linkTextStyle(tester).style.color, SeedColors.light.fgNeutralMuted);
      final TestGesture mediumGesture = await tester.startGesture(
        tester.getCenter(find.byType(SeedFooterLinkText)),
      );
      await tester.pump();
      expect(_linkTextStyle(tester).style.color, SeedColors.light.fgNeutral);
      await mediumGesture.up();
      await tester.pump();
    });

    testWidgets('disables interaction and uses disabled color and semantics',
        (WidgetTester tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedFooterLinkText(
            label: '운영정책',
            enabled: false,
            onTap: () => taps++,
          ),
        ),
      );
      final AnimatedDefaultTextStyle animated = _linkTextStyle(tester);
      expect(animated.style.color, SeedColors.light.fgDisabled);
      await tester.tap(find.text('운영정책'), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
      final dynamic node = tester.getSemantics(find.bySemanticsLabel('운영정책'));
      expect(node.flagsCollection.isLink, isTrue);
      expect(node.flagsCollection.isEnabled.toBoolOrNull(), isFalse);
      semantics.dispose();
    });

    testWidgets('renders external and custom suffix icons with source sizes',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedFooterLinkText(
            label: '개인정보처리방침',
            showExternalIcon: true,
          ),
        ),
      );
      expect(find.byIcon(Icons.north_east), findsOneWidget);
      expect(tester.getSize(find.byIcon(Icons.north_east)), const Size(12, 12));
      IconTheme iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.north_east),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(iconTheme.data.size, 12);
      expect(iconTheme.data.color, SeedColors.light.fgNeutralMuted);
      expect(
        tester.getTopLeft(find.byIcon(Icons.north_east)).dx -
            tester.getTopRight(find.text('개인정보처리방침')).dx,
        closeTo(4, 0.01),
      );

      await tester.pumpWidget(
        _host(
          const SeedFooterLinkText(
            key: ValueKey<String>('large-external'),
            label: '회사 소개',
            size: SeedFooterLinkTextSize.large,
            showExternalIcon: true,
          ),
        ),
      );
      expect(tester.getSize(find.byIcon(Icons.north_east)), const Size(14, 14));
      iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.north_east),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(iconTheme.data.size, 14);
      expect(iconTheme.data.color, SeedColors.light.fgNeutral);

      await tester.pumpWidget(
        _host(
          const SeedFooterLinkText(
            key: ValueKey<String>('custom-suffix'),
            label: '커스텀',
            suffixIcon: Icon(Icons.open_in_new),
            showExternalIcon: true,
          ),
        ),
      );
      expect(find.byIcon(Icons.open_in_new), findsOneWidget);
      expect(find.byIcon(Icons.north_east), findsNothing);
    });

    testWidgets('clips oversized explicit suffix icons to source slot size',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedFooterLinkText(
            label: 'External',
            suffixIcon: Icon(Icons.open_in_new, size: 32),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byIcon(Icons.open_in_new)),
        const Size(12, 12),
      );
      final Finder clip = find
          .ancestor(
            of: find.byIcon(Icons.open_in_new),
            matching: find.byType(ClipRect),
          )
          .first;
      expect(tester.getSize(clip), const Size(12, 12));
    });

    testWidgets('hover changes text color while suffix icon keeps base color',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedFooterLinkText(
            label: '개인정보처리방침',
            showExternalIcon: true,
          ),
        ),
      );
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(SeedFooterLinkText)));
      await tester.pump();
      expect(_linkTextStyle(tester).style.color, SeedColors.light.fgNeutral);
      final IconTheme activeIconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.north_east),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(activeIconTheme.data.color, SeedColors.light.fgNeutralMuted);
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(
          _linkTextStyle(tester).style.color, SeedColors.light.fgNeutralMuted);
    });

    testWidgets(
        'supports custom child, focus ring, reduced motion, and dark theme',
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
          SeedFooterLinkText(
            onTap: () {},
            focusNode: focusNode,
            child: const Text('Custom link'),
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final AnimatedDefaultTextStyle animated = _linkTextStyle(tester);
      expect(animated.style.fontSize, 14);
      expect(animated.style.fontWeight, FontWeight.w500);
      expect(animated.style.color, SeedColors.dark.fgNeutralMuted);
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
          .any((CustomPaint paint) =>
              paint.foregroundPainter != null &&
              paint.foregroundPainter.runtimeType
                  .toString()
                  .contains('SeedFocusRingPainter'));
      expect(hasFocusRing, isTrue);
      focusNode.unfocus();
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _host(
          const SeedFooterLinkText(
            key: ValueKey<String>('large-dark'),
            label: 'Dark link',
            size: SeedFooterLinkTextSize.large,
          ),
          theme: SeedTheme.dark(),
          disableAnimations: true,
        ),
      );
      final AnimatedDefaultTextStyle reduced = _linkTextStyle(tester);
      expect(reduced.style.color, SeedColors.dark.fgNeutral);
      expect(reduced.duration, Duration.zero);
    });
  });

  group('SeedFooterLinkColumn', () {
    testWidgets('renders title and large links with source spacing',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedFooterLinkColumn(
            title: '회사',
            links: <SeedFooterLinkItem>[
              SeedFooterLinkItem(label: '소개', onTap: () => taps++),
              const SeedFooterLinkItem(
                label: '채용',
                showExternalIcon: true,
              ),
            ],
          ),
        ),
      );
      expect(find.byType(SeedFooterLinkText), findsNWidgets(2));
      final Text title = tester.widget<Text>(find.text('회사'));
      expect(title.style?.fontSize, 13);
      expect(title.style?.height, closeTo(18 / 13, 0.000001));
      expect(title.style?.fontWeight, FontWeight.w500);
      expect(title.style?.color, SeedColors.light.fgNeutralMuted);
      expect(tester.getSize(find.byType(SeedFooterLinkColumn)).width, 100);
      final Rect titleRect = tester.getRect(find.text('회사'));
      final Rect firstRect = tester.getRect(find.text('소개'));
      final Rect secondRect = tester.getRect(find.text('채용'));
      expect(firstRect.top - titleRect.bottom, closeTo(16, 0.01));
      expect(secondRect.top - firstRect.bottom, closeTo(16, 0.01));
      expect(find.byIcon(Icons.north_east), findsOneWidget);
      await tester.tap(find.text('소개'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets(
        'supports medium link size, external labels, and disabled links',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedFooterLinkColumn(
            title: '정책',
            linkSize: SeedFooterLinkTextSize.medium,
            minWidth: 120,
            links: <SeedFooterLinkItem>[
              const SeedFooterLinkItem(
                label: '약관',
                showExternalIcon: true,
                semanticLabel: '이용약관',
              ),
              SeedFooterLinkItem(
                label: '운영',
                enabled: false,
                onTap: () => taps++,
              ),
            ],
          ),
        ),
      );
      expect(tester.getSize(find.byType(SeedFooterLinkColumn)).width, 120);
      final Iterable<AnimatedDefaultTextStyle> styles =
          tester.widgetList<AnimatedDefaultTextStyle>(
        find.byKey(_linkStyleKey),
      );
      expect(styles.first.style.fontSize, 14);
      expect(styles.last.style.color, SeedColors.light.fgDisabled);
      expect(find.bySemanticsLabel('이용약관'), findsOneWidget);
      await tester.tap(find.text('운영'), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
    });
  });

  group('SeedFooterSocialButton', () {
    testWidgets('renders source action button metrics, semantics, and taps',
        (WidgetTester tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedFooterSocialButton(
            icon: const Icon(Icons.facebook),
            semanticLabel: 'Facebook',
            onPressed: () => taps++,
          ),
        ),
      );
      expect(tester.getSize(find.byType(SeedFooterSocialButton)),
          const Size(52, 52));
      expect(tester.getSize(find.byIcon(Icons.facebook)), const Size(22, 22));
      final IconTheme iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.facebook),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(iconTheme.data.size, 22);
      expect(iconTheme.data.color, SeedColors.light.fgNeutral);
      expect(find.bySemanticsLabel('Facebook'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.facebook));
      await tester.pump();
      expect(taps, 1);
      semantics.dispose();
    });

    testWidgets('supports disabled state and dark theme tokens', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedFooterSocialButton(
            icon: const Icon(Icons.camera_alt),
            semanticLabel: 'Instagram',
            enabled: false,
            onPressed: () => taps++,
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedColors colors = SeedColors.dark;
      final IconTheme iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.camera_alt),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(iconTheme.data.color, colors.fgDisabled);
      await tester.tap(find.byIcon(Icons.camera_alt), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);

      await tester.pumpWidget(
        _host(
          SeedFooterSocialButton(
            key: const ValueKey<String>('enabled-dark'),
            icon: const Icon(Icons.camera_alt),
            semanticLabel: 'Instagram',
            onPressed: () {},
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final IconTheme enabledTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.camera_alt),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(enabledTheme.data.color, colors.fgNeutral);
    });
  });
}
