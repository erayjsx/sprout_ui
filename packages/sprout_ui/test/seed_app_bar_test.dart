import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

const Size _testViewSize = Size(402, 874);

Future<void> _pumpAppBar(
  WidgetTester tester,
  PreferredSizeWidget appBar, {
  ThemeData? theme,
  EdgeInsets padding = const EdgeInsets.only(top: 24),
  double textScale = 1,
}) async {
  tester.view.physicalSize = _testViewSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme ?? SeedTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(
          size: _testViewSize,
          padding: padding,
          textScaler: TextScaler.linear(textScale),
        ),
        child: Scaffold(
          appBar: appBar,
          body: const SizedBox.expand(),
        ),
      ),
    ),
  );
  await tester.pump();
}

SeedColors _colors(WidgetTester tester) {
  final BuildContext context = tester.element(find.byType(SeedAppBar));
  return SeedColors.of(context);
}

Color? _background(WidgetTester tester) {
  final Iterable<ColoredBox> boxes = tester.widgetList<ColoredBox>(
    find.descendant(
      of: find.byType(SeedAppBar),
      matching: find.byType(ColoredBox),
    ),
  );
  return boxes.isEmpty ? null : boxes.first.color;
}

IconThemeData _iconTheme(WidgetTester tester, Finder iconFinder) {
  final IconTheme theme = tester.widget<IconTheme>(
    find
        .ancestor(
          of: iconFinder,
          matching: find.byType(IconTheme),
        )
        .first,
  );
  return theme.data;
}

void main() {
  group('SeedAppBar layout and typography', () {
    testWidgets(
        'renders cupertino title only with safe area and source metrics',
        (WidgetTester tester) async {
      await _pumpAppBar(
        tester,
        const SeedAppBar(
          theme: SeedAppBarTheme.cupertino,
          title: 'Title',
        ),
      );
      final SeedColors colors = _colors(tester);
      expect(const SeedAppBar(title: 'Title').preferredSize.height, 56);
      expect(tester.getSize(find.byType(SeedAppBar)), const Size(402, 80));
      expect(_background(tester), colors.bgLayerFloating);

      final Text title = tester.widget<Text>(find.text('Title'));
      expect(title.style?.fontSize, 18);
      expect(title.style?.height, closeTo(24 / 18, 0.000001));
      expect(title.style?.fontWeight, FontWeight.w700);
      expect(title.style?.color, colors.fgNeutral);
      expect(title.maxLines, 1);
      expect(title.overflow, TextOverflow.ellipsis);
      expect(title.textAlign, TextAlign.center);

      final Rect titleRect = tester.getRect(find.text('Title'));
      expect(titleRect.center.dx, closeTo(201, 0.001));
      expect(titleRect.center.dy, closeTo(52, 0.001));
    });

    testWidgets('renders subtitle layout with source typography',
        (WidgetTester tester) async {
      await _pumpAppBar(
        tester,
        const SeedAppBar(
          theme: SeedAppBarTheme.cupertino,
          title: 'Title',
          subtitle: 'Subtitle',
        ),
      );
      final SeedColors colors = _colors(tester);
      final Text title = tester.widget<Text>(find.text('Title'));
      final Text subtitle = tester.widget<Text>(find.text('Subtitle'));
      expect(title.style?.fontSize, 16);
      expect(title.style?.height, closeTo(22 / 16, 0.000001));
      expect(title.style?.fontWeight, FontWeight.w700);
      expect(title.style?.color, colors.fgNeutral);
      expect(subtitle.style?.fontSize, 12);
      expect(subtitle.style?.height, closeTo(16 / 12, 0.000001));
      expect(subtitle.style?.fontWeight, FontWeight.w400);
      expect(subtitle.style?.color, colors.fgNeutralMuted);

      final Rect titleRect = tester.getRect(find.text('Title'));
      final Rect subtitleRect = tester.getRect(find.text('Subtitle'));
      expect(titleRect.center.dx, closeTo(201, 0.001));
      expect(subtitleRect.center.dx, closeTo(201, 0.001));
      expect(titleRect.bottom, closeTo(subtitleRect.top, 0.001));
      expect((titleRect.top + subtitleRect.bottom) / 2, closeTo(52, 0.001));
    });

    testWidgets('renders android left aligned title with leading and actions',
        (WidgetTester tester) async {
      await _pumpAppBar(
        tester,
        SeedAppBar(
          theme: SeedAppBarTheme.android,
          leading: SeedAppBarBackButton(onPressed: () {}),
          title: 'Title',
          actions: <Widget>[
            SeedAppBarIconButton(
              icon: const Icon(Icons.notifications_outlined),
              semanticLabel: 'Alerts',
              onPressed: () {},
            ),
          ],
        ),
      );
      final Text title = tester.widget<Text>(find.text('Title'));
      expect(title.style?.fontSize, 18);
      expect(title.style?.fontWeight, FontWeight.w700);
      expect(title.textAlign, TextAlign.start);
      expect(tester.getTopLeft(find.text('Title')).dx, closeTo(56, 0.001));
      expect(
        tester.getCenter(find.byIcon(Icons.notifications_outlined)).dx,
        closeTo(374, 0.001),
      );
    });

    testWidgets('renders android title only with source main padding',
        (WidgetTester tester) async {
      await _pumpAppBar(
        tester,
        const SeedAppBar(
          theme: SeedAppBarTheme.android,
          title: 'Title',
        ),
      );
      expect(tester.getTopLeft(find.text('Title')).dx, closeTo(12, 0.001));
    });

    testWidgets('centers cupertino title symmetrically around wider actions',
        (WidgetTester tester) async {
      await _pumpAppBar(
        tester,
        SeedAppBar(
          theme: SeedAppBarTheme.cupertino,
          title: 'Centered title',
          actions: <Widget>[
            SeedAppBarIconButton(
              icon: const Icon(Icons.share_outlined),
              semanticLabel: 'Share',
              onPressed: () {},
            ),
            SeedAppBarIconButton(
              icon: const Icon(Icons.more_vert),
              semanticLabel: 'More',
              onPressed: () {},
            ),
          ],
        ),
      );
      final Rect titleRect = tester.getRect(find.text('Centered title'));
      final Rect shareRect = tester.getRect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Icon && widget.icon == Icons.share_outlined,
        ),
      );
      expect(titleRect.center.dx, closeTo(201, 0.001));
      expect(titleRect.right, lessThan(shareRect.left));
    });

    testWidgets('respects horizontal safe area insets',
        (WidgetTester tester) async {
      late BuildContext captured;
      tester.view.physicalSize = _testViewSize;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SeedTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(
              size: _testViewSize,
              padding: EdgeInsets.fromLTRB(30, 20, 10, 0),
            ),
            child: Scaffold(
              appBar: SeedAppBar(
                theme: SeedAppBarTheme.android,
                title: 'Title',
                actions: <Widget>[
                  Builder(
                    builder: (BuildContext context) {
                      captured = context;
                      return SeedAppBarIconButton(
                        icon: const Icon(Icons.close),
                        semanticLabel: 'Close',
                        onPressed: () {},
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.element(find.byType(SeedAppBar)), isNotNull);
      expect(MediaQuery.paddingOf(captured),
          const EdgeInsets.fromLTRB(30, 20, 10, 0));
      expect(tester.getTopLeft(find.text('Title')).dx, closeTo(42, 0.001));
      expect(tester.getSize(find.byType(SeedAppBar)), const Size(402, 76));
    });
  });

  group('SeedAppBar tone and background', () {
    testWidgets('applies layer and transparent tone colors',
        (WidgetTester tester) async {
      await _pumpAppBar(
        tester,
        SeedAppBar(
          title: 'Title',
          subtitle: 'Subtitle',
          leading: SeedAppBarTextButton(
            label: 'Cancel',
            onPressed: () {},
          ),
          actions: <Widget>[
            SeedAppBarIconButton(
              icon: const Icon(Icons.share_outlined),
              semanticLabel: 'Share',
              onPressed: () {},
            ),
          ],
        ),
      );
      final SeedColors layerColors = _colors(tester);
      expect(_background(tester), layerColors.bgLayerFloating);
      expect(tester.widget<Text>(find.text('Title')).style?.color,
          layerColors.fgNeutral);
      expect(tester.widget<Text>(find.text('Subtitle')).style?.color,
          layerColors.fgNeutralMuted);
      expect(tester.widget<Text>(find.text('Cancel')).style?.color,
          layerColors.fgNeutral);
      expect(_iconTheme(tester, find.byIcon(Icons.share_outlined)).color,
          layerColors.fgNeutral);

      await _pumpAppBar(
        tester,
        SeedAppBar(
          tone: SeedAppBarTone.transparent,
          title: 'Title',
          subtitle: 'Subtitle',
          leading: SeedAppBarTextButton(
            label: 'Cancel',
            onPressed: () {},
          ),
          actions: <Widget>[
            SeedAppBarIconButton(
              icon: const Icon(Icons.share_outlined),
              semanticLabel: 'Share',
              onPressed: () {},
            ),
          ],
        ),
      );
      final SeedColors transparentColors = _colors(tester);
      expect(_background(tester), isNull);
      expect(tester.widget<Text>(find.text('Title')).style?.color,
          transparentColors.palette.staticWhite);
      expect(tester.widget<Text>(find.text('Subtitle')).style?.color,
          transparentColors.palette.staticWhite);
      expect(tester.widget<Text>(find.text('Cancel')).style?.color,
          transparentColors.palette.staticWhite);
      expect(_iconTheme(tester, find.byIcon(Icons.share_outlined)).color,
          transparentColors.palette.staticWhite);
    });

    testWidgets('uses custom background override and dark theme tokens',
        (WidgetTester tester) async {
      await _pumpAppBar(
        tester,
        const SeedAppBar(title: 'Title'),
        theme: SeedTheme.dark(),
      );
      final SeedColors colors = _colors(tester);
      expect(_background(tester), colors.bgLayerFloating);
      expect(tester.widget<Text>(find.text('Title')).style?.color,
          colors.fgNeutral);

      await _pumpAppBar(
        tester,
        SeedAppBar(
          title: 'Title',
          backgroundColor: colors.bgLayerBasement,
        ),
        theme: SeedTheme.dark(),
      );
      expect(_background(tester), colors.bgLayerBasement);
    });

    testWidgets('renders transparent gradient with source colors and bleed',
        (WidgetTester tester) async {
      await _pumpAppBar(
        tester,
        const SeedAppBar(
          tone: SeedAppBarTone.transparent,
          gradient: true,
          title: 'Title',
        ),
      );
      final Finder gradientFinder = find.descendant(
        of: find.byType(SeedAppBar),
        matching: find.byWidgetPredicate((Widget widget) {
          if (widget is! DecoratedBox) {
            return false;
          }
          final Decoration decoration = widget.decoration;
          return decoration is BoxDecoration && decoration.gradient != null;
        }),
      );
      expect(gradientFinder, findsOneWidget);
      final DecoratedBox box = tester.widget<DecoratedBox>(gradientFinder);
      final LinearGradient gradient =
          (box.decoration as BoxDecoration).gradient! as LinearGradient;
      expect(
          gradient.colors, const <Color>[Color(0x59000000), Color(0x00000000)]);
      expect(gradient.begin, Alignment.topCenter);
      expect(gradient.end, Alignment.bottomCenter);
      expect(tester.getTopLeft(gradientFinder), Offset.zero);
      expect(tester.getSize(gradientFinder), const Size(402, 100));

      await _pumpAppBar(
        tester,
        const SeedAppBar(
          tone: SeedAppBarTone.transparent,
          gradient: false,
          title: 'Title',
        ),
      );
      expect(gradientFinder, findsNothing);
      expect(_background(tester), isNull);
    });

    testWidgets('ignores gradient on layer tone', (WidgetTester tester) async {
      await _pumpAppBar(
        tester,
        const SeedAppBar(
          gradient: true,
          title: 'Title',
        ),
      );
      final Finder gradientFinder = find.descendant(
        of: find.byType(SeedAppBar),
        matching: find.byWidgetPredicate((Widget widget) {
          if (widget is! DecoratedBox) {
            return false;
          }
          final Decoration decoration = widget.decoration;
          return decoration is BoxDecoration && decoration.gradient != null;
        }),
      );
      expect(gradientFinder, findsNothing);
      expect(_background(tester), _colors(tester).bgLayerFloating);
    });
  });

  group('SeedAppBar controls', () {
    testWidgets('icon button follows source metrics, semantics and taps',
        (WidgetTester tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      int shareCount = 0;
      int backCount = 0;
      await _pumpAppBar(
        tester,
        SeedAppBar(
          leading: SeedAppBarBackButton(onPressed: () => backCount++),
          title: 'Title',
          actions: <Widget>[
            SeedAppBarIconButton(
              key: const ValueKey<String>('share-button'),
              icon: const Icon(Icons.share_outlined),
              semanticLabel: 'Share',
              onPressed: () => shareCount++,
            ),
          ],
        ),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey<String>('share-button'))),
        const Size(44, 44),
      );
      expect(tester.getSize(find.byType(SeedAppBarBackButton)),
          const Size(44, 44));
      final IconThemeData iconTheme =
          _iconTheme(tester, find.byIcon(Icons.share_outlined));
      expect(iconTheme.color, _colors(tester).fgNeutral);
      expect(iconTheme.size, 24);
      expect(tester.getSize(find.byIcon(Icons.share_outlined)),
          const Size(24, 24));
      expect(find.bySemanticsLabel('Share'), findsOneWidget);
      expect(find.bySemanticsLabel('뒤로'), findsOneWidget);
      expect(tester.getSemantics(find.text('Title')).label, 'Title');
      expect(
          tester.getSemantics(find.bySemanticsLabel('Share')).label, 'Share');
      await tester.tap(find.byIcon(Icons.share_outlined));
      await tester.pump();
      expect(shareCount, 1);
      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.pump();
      expect(backCount, 1);
      semantics.dispose();
    });

    testWidgets(
        'disabled icon and text buttons use disabled colors without taps',
        (WidgetTester tester) async {
      int taps = 0;
      await _pumpAppBar(
        tester,
        SeedAppBar(
          title: 'Title',
          leading: SeedAppBarTextButton(
            label: 'Cancel',
            enabled: false,
            onPressed: () => taps++,
          ),
          actions: <Widget>[
            SeedAppBarIconButton(
              icon: const Icon(Icons.share_outlined),
              semanticLabel: 'Share',
              enabled: false,
              onPressed: () => taps++,
            ),
          ],
        ),
      );
      final SeedColors colors = _colors(tester);
      expect(tester.widget<Text>(find.text('Cancel')).style?.color,
          colors.fgDisabled);
      expect(_iconTheme(tester, find.byIcon(Icons.share_outlined)).color,
          colors.fgDisabled);
      await tester.tap(find.text('Cancel'), warnIfMissed: false);
      await tester.tap(find.byIcon(Icons.share_outlined), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('text button follows source metrics and cupertino max width',
        (WidgetTester tester) async {
      int cancelCount = 0;
      await _pumpAppBar(
        tester,
        SeedAppBar(
          theme: SeedAppBarTheme.cupertino,
          leading: SeedAppBarTextButton(
            key: const ValueKey<String>('cancel'),
            label: 'Cancel',
            onPressed: () => cancelCount++,
          ),
          title: 'Title',
          actions: <Widget>[
            SeedAppBarTextButton(
              key: const ValueKey<String>('long'),
              label: 'A very long action label that should truncate',
              onPressed: () {},
            ),
          ],
        ),
      );
      final SeedPressSurface cancelSurface = tester.widget<SeedPressSurface>(
        find.descendant(
          of: find.byKey(const ValueKey<String>('cancel')),
          matching: find.byType(SeedPressSurface),
        ),
      );
      expect(cancelSurface.padding, const EdgeInsets.symmetric(horizontal: 10));
      expect(cancelSurface.minHeight, 44);
      expect(
          tester.getSize(find.byKey(const ValueKey<String>('cancel'))).height,
          44);
      final Text label = tester.widget<Text>(find.text('Cancel'));
      expect(label.style?.fontSize, 16);
      expect(label.style?.height, closeTo(22 / 16, 0.000001));
      expect(label.style?.fontWeight, FontWeight.w500);
      expect(label.maxLines, 1);
      expect(label.overflow, TextOverflow.ellipsis);
      expect(
        tester.getSize(find.byKey(const ValueKey<String>('long'))).width,
        lessThanOrEqualTo(96),
      );
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      expect(cancelCount, 1);
    });

    testWidgets('android text button is not capped at cupertino max width',
        (WidgetTester tester) async {
      await _pumpAppBar(
        tester,
        SeedAppBar(
          theme: SeedAppBarTheme.android,
          title: 'Title',
          actions: <Widget>[
            SeedAppBarTextButton(
              key: const ValueKey<String>('long'),
              label: 'A very long action label that should not be capped at 96',
              onPressed: () {},
            ),
          ],
        ),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey<String>('long'))).width,
        greaterThan(96),
      );
    });

    testWidgets('back and close buttons expose default icons and pop fallback',
        (WidgetTester tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await _pumpAppBar(
        tester,
        const SeedAppBar(
          leading: SeedAppBarBackButton(),
          title: 'Title',
          actions: <Widget>[SeedAppBarCloseButton()],
        ),
      );
      expect(find.byIcon(Icons.chevron_left), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.bySemanticsLabel('뒤로'), findsOneWidget);
      expect(find.bySemanticsLabel('닫기'), findsOneWidget);
      semantics.dispose();

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SeedTheme.light(),
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: Center(
                  child: SeedButton(
                    label: 'Open',
                    onPressed: () {
                      Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (BuildContext routeContext) {
                            return Scaffold(
                              appBar: SeedAppBar(
                                title: 'Detail',
                                leading: const SeedAppBarBackButton(),
                                actions: <Widget>[
                                  const SeedAppBarCloseButton(),
                                ],
                              ),
                              body: const SizedBox.expand(),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Detail'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.pumpAndSettle();
      expect(find.text('Detail'), findsNothing);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Detail'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('Detail'), findsNothing);
    });
  });

  group('SeedAppBar accessibility and scaling', () {
    testWidgets('clamps title and subtitle text scaling to source bounds',
        (WidgetTester tester) async {
      await _pumpAppBar(
        tester,
        const SeedAppBar(
          title: 'Title',
          subtitle: 'Subtitle',
        ),
        textScale: 2,
      );
      final RenderParagraph title = tester.renderObject<RenderParagraph>(
        find.text('Title'),
      );
      final RenderParagraph subtitle = tester.renderObject<RenderParagraph>(
        find.text('Subtitle'),
      );
      expect(title.textScaler.scale(18), closeTo(18 * 1.2, 0.001));
      expect(subtitle.textScaler.scale(12), closeTo(12 * 1.2, 0.001));
    });

    testWidgets(
        'uses dark status bar icons on layer tone and light on transparent',
        (WidgetTester tester) async {
      await _pumpAppBar(
        tester,
        const SeedAppBar(title: 'Title'),
      );
      final AnnotatedRegion<SystemUiOverlayStyle> layerRegion =
          tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      );
      expect(layerRegion.value, SystemUiOverlayStyle.dark);

      await _pumpAppBar(
        tester,
        const SeedAppBar(
          tone: SeedAppBarTone.transparent,
          title: 'Title',
        ),
      );
      final AnnotatedRegion<SystemUiOverlayStyle> transparentRegion =
          tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      );
      expect(transparentRegion.value, SystemUiOverlayStyle.light);
    });
  });
}
