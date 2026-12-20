import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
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
            body: Center(
              child: SizedBox(width: 320, child: child),
            ),
          ),
        );
      },
    ),
  );
}

Container _rootContainer(WidgetTester tester) {
  final Iterable<Container> containers = tester.widgetList<Container>(
    find.descendant(
      of: find.byType(SeedCallout),
      matching: find.byType(Container),
    ),
  );
  for (final Container container in containers) {
    if (container.constraints?.minHeight == 50 &&
        container.decoration is BoxDecoration) {
      return container;
    }
  }
  throw StateError('Callout root Container not found');
}

BoxDecoration _rootDecoration(WidgetTester tester) {
  return _rootContainer(tester).decoration! as BoxDecoration;
}

Text _richTextWidget(WidgetTester tester) {
  return tester.widget<Text>(
    find
        .descendant(
          of: find.byType(SeedCallout),
          matching: find.byWidgetPredicate(
            (Widget widget) => widget is Text && widget.textSpan != null,
          ),
        )
        .first,
  );
}

IconThemeData _iconThemeOf(WidgetTester tester, IconData icon) {
  final Finder themeFinder = find
      .ancestor(of: find.byIcon(icon), matching: find.byType(IconTheme))
      .first;
  return tester.widget<IconTheme>(themeFinder).data;
}

AnimatedContainer _gradientContainer(WidgetTester tester) {
  final Iterable<AnimatedContainer> containers =
      tester.widgetList<AnimatedContainer>(
    find.descendant(
      of: find.byType(SeedPressSurface),
      matching: find.byType(AnimatedContainer),
    ),
  );
  for (final AnimatedContainer container in containers) {
    final Decoration? decoration = container.decoration;
    if (decoration is BoxDecoration && decoration.gradient != null) {
      return container;
    }
  }
  throw StateError('Gradient AnimatedContainer not found');
}

List<Color> _gradientColors(BoxDecoration decoration) {
  final LinearGradient gradient = decoration.gradient! as LinearGradient;
  return gradient.colors;
}

void main() {
  group('SeedCallout', () {
    testWidgets('renders source defaults for neutral text-only display',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedCallout(description: 'Aute nulla proident')),
      );
      final SeedColors colors = SeedColors.light;
      final BoxDecoration decoration = _rootDecoration(tester);
      expect(decoration.color, colors.bgNeutralWeak);
      expect(decoration.gradient, isNull);
      expect(decoration.borderRadius, BorderRadius.circular(10));
      final Container root = _rootContainer(tester);
      expect(root.padding, const EdgeInsets.all(14));
      expect(
        root.constraints,
        const BoxConstraints(minHeight: 50),
      );
      final Size size = tester.getSize(find.byType(SeedCallout));
      expect(size.width, 320);
      expect(size.height, greaterThanOrEqualTo(50));
      final Text text = _richTextWidget(tester);
      final TextSpan span = text.textSpan! as TextSpan;
      expect(span.style?.fontSize, 14);
      expect(span.style?.height, closeTo(19 / 14, 0.000001));
      expect(span.style?.fontWeight, FontWeight.w400);
      expect(span.style?.color, colors.fgNeutral);
      expect(span.toPlainText(), 'Aute nulla proident');
    });

    testWidgets('applies all source tone colors in light and dark themes',
        (WidgetTester tester) async {
      final Map<SeedCalloutTone, (Color, Color)> lightCases =
          <SeedCalloutTone, (Color, Color)>{
        SeedCalloutTone.neutral: (
          SeedColors.light.bgNeutralWeak,
          SeedColors.light.fgNeutral,
        ),
        SeedCalloutTone.informative: (
          SeedColors.light.bgInformativeWeak,
          SeedColors.light.fgInformativeContrast,
        ),
        SeedCalloutTone.positive: (
          SeedColors.light.bgPositiveWeak,
          SeedColors.light.fgPositiveContrast,
        ),
        SeedCalloutTone.warning: (
          SeedColors.light.bgWarningWeak,
          SeedColors.light.fgWarningContrast,
        ),
        SeedCalloutTone.critical: (
          SeedColors.light.bgCriticalWeak,
          SeedColors.light.fgCriticalContrast,
        ),
      };
      for (final MapEntry<SeedCalloutTone, (Color, Color)> entry
          in lightCases.entries) {
        await tester.pumpWidget(
          _host(
            SeedCallout(
              key: ValueKey<String>('light-${entry.key.name}'),
              tone: entry.key,
              description: 'Tone',
              prefixIcon: const Icon(Icons.info, size: 16),
            ),
          ),
        );
        final BoxDecoration decoration = _rootDecoration(tester);
        expect(decoration.color, entry.value.$1, reason: entry.key.name);
        expect(decoration.gradient, isNull, reason: entry.key.name);
        final IconThemeData iconTheme = _iconThemeOf(tester, Icons.info);
        expect(iconTheme.color, entry.value.$2, reason: entry.key.name);
        expect(iconTheme.size, 16, reason: entry.key.name);
        final TextSpan span = _richTextWidget(tester).textSpan! as TextSpan;
        expect(span.style?.color, entry.value.$2, reason: entry.key.name);
      }
      await tester.pumpWidget(
        _host(
          const SeedCallout(
            tone: SeedCalloutTone.magic,
            description: 'Magic',
            prefixIcon: Icon(Icons.auto_awesome, size: 16),
          ),
        ),
      );
      final BoxDecoration magicDecoration = _rootDecoration(tester);
      expect(magicDecoration.color, isNull);
      expect(
        _gradientColors(magicDecoration),
        <Color>[Color(0xFFFEF6F7), Color(0xFFFEF0E7), Color(0xFFF9F7F5)],
      );
      final LinearGradient magicGradient =
          magicDecoration.gradient! as LinearGradient;
      expect(magicGradient.stops, <double>[0, 0.8, 1]);
      expect(magicGradient.begin, isNot(Alignment.centerLeft));
      expect(_iconThemeOf(tester, Icons.auto_awesome).color,
          SeedColors.light.fgNeutral);
      expect(
        (_richTextWidget(tester).textSpan! as TextSpan).style?.color,
        SeedColors.light.fgNeutral,
      );

      final Map<SeedCalloutTone, (Color, Color)> darkCases =
          <SeedCalloutTone, (Color, Color)>{
        SeedCalloutTone.neutral: (
          SeedColors.dark.bgNeutralWeak,
          SeedColors.dark.fgNeutral,
        ),
        SeedCalloutTone.informative: (
          SeedColors.dark.bgInformativeWeak,
          SeedColors.dark.fgInformativeContrast,
        ),
        SeedCalloutTone.positive: (
          SeedColors.dark.bgPositiveWeak,
          SeedColors.dark.fgPositiveContrast,
        ),
        SeedCalloutTone.warning: (
          SeedColors.dark.bgWarningWeak,
          SeedColors.dark.fgWarningContrast,
        ),
        SeedCalloutTone.critical: (
          SeedColors.dark.bgCriticalWeak,
          SeedColors.dark.fgCriticalContrast,
        ),
      };
      for (final MapEntry<SeedCalloutTone, (Color, Color)> entry
          in darkCases.entries) {
        await tester.pumpWidget(
          _host(
            SeedCallout(
              key: ValueKey<String>('dark-${entry.key.name}'),
              tone: entry.key,
              description: 'Tone',
              prefixIcon: const Icon(Icons.info, size: 16),
            ),
            theme: SeedTheme.dark(),
          ),
        );
        final BoxDecoration decoration = _rootDecoration(tester);
        expect(decoration.color, entry.value.$1, reason: entry.key.name);
        expect(
          _iconThemeOf(tester, Icons.info).color,
          entry.value.$2,
          reason: entry.key.name,
        );
      }
      await tester.pumpWidget(
        _host(
          const SeedCallout(
            tone: SeedCalloutTone.magic,
            description: 'Magic dark',
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(
        _gradientColors(_rootDecoration(tester)),
        <Color>[Color(0xFF2D252D), Color(0xFF3A312B), Color(0xFF333232)],
      );
    });

    testWidgets(
        'flows title, description, and link inline with source typography',
        (WidgetTester tester) async {
      int linkTaps = 0;
      await tester.pumpWidget(
        _host(
          SeedCallout(
            tone: SeedCalloutTone.warning,
            title: 'Title',
            description: 'Description',
            linkLabel: 'Try',
            onLinkPressed: () => linkTaps++,
            prefixIcon: const Icon(Icons.star, size: 16),
          ),
        ),
      );
      final Text rich = _richTextWidget(tester);
      final TextSpan rootSpan = rich.textSpan! as TextSpan;
      final List<InlineSpan> spans = rootSpan.children!;
      expect(spans.length, 3);
      final TextSpan titleSpan = spans[0] as TextSpan;
      expect(titleSpan.text, 'Title  ');
      expect(titleSpan.style?.fontSize, 14);
      expect(titleSpan.style?.height, closeTo(19 / 14, 0.000001));
      expect(titleSpan.style?.fontWeight, FontWeight.w700);
      expect(titleSpan.style?.color, SeedColors.light.fgWarningContrast);
      final TextSpan descriptionSpan = spans[1] as TextSpan;
      expect(descriptionSpan.text, 'Description  ');
      expect(descriptionSpan.style?.fontSize, 14);
      expect(descriptionSpan.style?.height, closeTo(19 / 14, 0.000001));
      expect(descriptionSpan.style?.fontWeight, FontWeight.w400);
      expect(descriptionSpan.style?.color, SeedColors.light.fgWarningContrast);
      final WidgetSpan linkSpan = spans[2] as WidgetSpan;
      final Text linkText = tester.widget<Text>(
        find.descendant(
          of: find.byWidget(linkSpan.child),
          matching: find.byType(Text),
        ),
      );
      expect(linkText.data, 'Try');
      expect(linkText.style?.fontSize, 14);
      expect(linkText.style?.fontWeight, FontWeight.w400);
      expect(linkText.style?.color, SeedColors.light.fgWarningContrast);
      expect(linkText.style?.decoration, TextDecoration.underline);
      expect(
        _iconThemeOf(tester, Icons.star).color,
        SeedColors.light.fgWarningContrast,
      );
      expect(tester.getSize(find.byIcon(Icons.star)), const Size(16, 16));
      await tester.tap(find.text('Try'));
      await tester.pump();
      expect(linkTaps, 1);
    });

    testWidgets('prefix slot accepts custom illustration widgets at 16px',
        (WidgetTester tester) async {
      const Key illustrationKey = ValueKey<String>('illustration');
      await tester.pumpWidget(
        _host(
          const SeedCallout(
            description: 'With illustration',
            prefixIcon: SizedBox(key: illustrationKey, width: 16, height: 16),
          ),
        ),
      );
      expect(find.byKey(illustrationKey), findsOneWidget);
      expect(tester.getSize(find.byKey(illustrationKey)), const Size(16, 16));
    });

    testWidgets(
        'actionable variant uses press surface, chevron, and pressed tone',
        (WidgetTester tester) async {
      int taps = 0;
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          SeedCallout(
            variant: SeedCalloutVariant.actionable,
            tone: SeedCalloutTone.informative,
            description: 'Open',
            prefixIcon: const Icon(Icons.calendar_today, size: 16),
            focusNode: focusNode,
            onTap: () => taps++,
          ),
        ),
      );
      final SeedPressSurface surface = tester.widget<SeedPressSurface>(
        find.byType(SeedPressSurface),
      );
      expect(surface.isButton, isTrue);
      expect(surface.focusNode, same(focusNode));
      expect(surface.backgroundColor, SeedColors.light.bgInformativeWeak);
      expect(
        surface.pressedBackgroundColor,
        SeedColors.light.bgInformativeWeakPressed,
      );
      expect(surface.borderRadius, BorderRadius.circular(10));
      expect(surface.padding, const EdgeInsets.all(14));
      expect(surface.minHeight, 50);
      expect(surface.cursor, SystemMouseCursors.click);
      final IconThemeData suffixTheme =
          _iconThemeOf(tester, Icons.chevron_right);
      expect(suffixTheme.color, SeedColors.light.fgInformativeContrast);
      expect(suffixTheme.size, 16);
      expect(
        tester.getSize(find.byIcon(Icons.chevron_right)),
        const Size(16, 16),
      );
      expect(tester.getSize(find.byType(SeedCallout)).width, 320);
      expect(
        tester.getSize(find.byType(SeedCallout)).height,
        greaterThanOrEqualTo(50),
      );
      final AnimatedContainer animated = tester.widget<AnimatedContainer>(
        find
            .descendant(
              of: find.byType(SeedPressSurface),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      expect(
        (animated.decoration! as BoxDecoration).color,
        SeedColors.light.bgInformativeWeak,
      );
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(SeedPressSurface)),
      );
      await tester.pump(const Duration(milliseconds: 110));
      final AnimatedContainer pressedAnimated =
          tester.widget<AnimatedContainer>(
        find
            .descendant(
              of: find.byType(SeedPressSurface),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      expect(
        (pressedAnimated.decoration! as BoxDecoration).color,
        SeedColors.light.bgInformativeWeakPressed,
      );
      await gesture.up();
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('display callout with onTap auto-promotes to actionable',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedCallout(
            description: 'Tap me',
            onTap: () {},
          ),
        ),
      );
      expect(find.byType(SeedPressSurface), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('actionable magic uses glow gradient and pressed gradient',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedCallout(
            variant: SeedCalloutVariant.actionable,
            tone: SeedCalloutTone.magic,
            description: 'Magic action',
            onTap: () {},
          ),
        ),
      );
      final SeedPressSurface surface = tester.widget<SeedPressSurface>(
        find.byType(SeedPressSurface),
      );
      expect(surface.backgroundColor, isNull);
      expect(surface.pressedBackgroundColor, isNull);
      expect(surface.padding, EdgeInsets.zero);
      expect(surface.minHeight, 50);
      expect(surface.isButton, isTrue);
      expect(
        _gradientColors(
            _gradientContainer(tester).decoration! as BoxDecoration),
        <Color>[Color(0xFFFEF6F7), Color(0xFFFEF0E7), Color(0xFFF9F7F5)],
      );
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(SeedPressSurface)),
      );
      await tester.pump(const Duration(milliseconds: 110));
      expect(
        _gradientColors(
            _gradientContainer(tester).decoration! as BoxDecoration),
        <Color>[Color(0xFFFBF0F2), Color(0xFFFFE8DB), Color(0xFFF5F2EF)],
      );
      await gesture.up();
      await tester.pump();
      expect(
        _gradientColors(
            _gradientContainer(tester).decoration! as BoxDecoration),
        <Color>[Color(0xFFFEF6F7), Color(0xFFFEF0E7), Color(0xFFF9F7F5)],
      );

      await tester.pumpWidget(
        _host(
          SeedCallout(
            key: const ValueKey<String>('magic-dark'),
            variant: SeedCalloutVariant.actionable,
            tone: SeedCalloutTone.magic,
            description: 'Magic dark',
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(
        _gradientColors(
            _gradientContainer(tester).decoration! as BoxDecoration),
        <Color>[Color(0xFF2D252D), Color(0xFF3A312B), Color(0xFF333232)],
      );
      final TestGesture darkGesture = await tester.startGesture(
        tester.getCenter(find.byType(SeedPressSurface)),
      );
      await tester.pump(const Duration(milliseconds: 110));
      expect(
        _gradientColors(
            _gradientContainer(tester).decoration! as BoxDecoration),
        <Color>[Color(0xFF3E333E), Color(0xFF51453E), Color(0xFF434242)],
      );
      await darkGesture.up();
      await tester.pump();
    });

    testWidgets('actionable magic hover uses pressed gradient',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedCallout(
            variant: SeedCalloutVariant.actionable,
            tone: SeedCalloutTone.magic,
            description: 'Magic hover',
            onTap: () {},
          ),
        ),
      );
      final TestGesture mouse =
          await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(SeedPressSurface)));
      await tester.pump(const Duration(milliseconds: 110));
      expect(
        _gradientColors(
          _gradientContainer(tester).decoration! as BoxDecoration,
        ),
        <Color>[Color(0xFFFBF0F2), Color(0xFFFFE8DB), Color(0xFFF5F2EF)],
      );
      await mouse.moveTo(Offset.zero);
      await tester.pump(const Duration(milliseconds: 110));
      expect(
        _gradientColors(
          _gradientContainer(tester).decoration! as BoxDecoration,
        ),
        <Color>[Color(0xFFFEF6F7), Color(0xFFFEF0E7), Color(0xFFF9F7F5)],
      );
    });

    testWidgets('dismissible variant renders source close button and dismisses',
        (WidgetTester tester) async {
      int dismissCount = 0;
      int closeCount = 0;
      await tester.pumpWidget(
        _host(
          SeedCallout(
            variant: SeedCalloutVariant.dismissible,
            tone: SeedCalloutTone.critical,
            description: 'Dismiss me',
            onDismiss: () => dismissCount++,
            onClose: () => closeCount++,
          ),
        ),
      );
      expect(find.byType(SeedPressSurface), findsOneWidget);
      final SeedPressSurface closeSurface = tester.widget<SeedPressSurface>(
        find.byType(SeedPressSurface),
      );
      expect(closeSurface.backgroundColor, SeedColors.light.bgTransparent);
      expect(
        closeSurface.pressedBackgroundColor,
        SeedColors.light.bgTransparentPressed,
      );
      expect(closeSurface.borderRadius, BorderRadius.circular(8));
      expect(closeSurface.minWidth, 40);
      expect(closeSurface.minHeight, 40);
      expect(closeSurface.padding, EdgeInsets.zero);
      expect(closeSurface.isButton, isTrue);
      expect(closeSurface.semanticLabel, 'Close');
      final IconThemeData closeTheme = _iconThemeOf(tester, Icons.close);
      expect(closeTheme.color, SeedColors.light.fgCriticalContrast);
      expect(closeTheme.size, 16);
      final Rect closeRect = tester.getRect(find.byType(SeedPressSurface));
      final Rect rootRect = tester.getRect(find.byType(SeedCallout));
      expect(closeRect.size, const Size(40, 40));
      expect(closeRect.right, closeTo(rootRect.right - 2, 0.001));
      expect(closeRect.center.dy, closeTo(rootRect.center.dy, 0.001));
      final BoxDecoration decoration = _rootDecoration(tester);
      expect(decoration.color, SeedColors.light.bgCriticalWeak);
      expect(decoration.borderRadius, BorderRadius.circular(10));
      await tester.tap(find.byType(SeedPressSurface));
      await tester.pumpAndSettle();
      expect(dismissCount, 1);
      expect(closeCount, 1);
      expect(find.byType(SeedPressSurface), findsNothing);
      expect(tester.getSize(find.byType(SeedCallout)).height, 0);
    });

    testWidgets('display callout with onDismiss auto-promotes to dismissible',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedCallout(
            description: 'Dismiss me',
            onDismiss: () {},
          ),
        ),
      );
      expect(find.byType(SeedPressSurface), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('dismissible magic uses glow gradient and custom close props',
        (WidgetTester tester) async {
      int dismissCount = 0;
      await tester.pumpWidget(
        _host(
          SeedCallout(
            variant: SeedCalloutVariant.dismissible,
            tone: SeedCalloutTone.magic,
            description: 'Magic dismiss',
            closeButtonSemanticLabel: 'Dismiss notice',
            closeIcon: const Icon(Icons.cancel),
            onDismiss: () => dismissCount++,
          ),
        ),
      );
      final BoxDecoration decoration = _rootDecoration(tester);
      expect(decoration.color, isNull);
      expect(
        _gradientColors(decoration),
        <Color>[Color(0xFFFEF6F7), Color(0xFFFEF0E7), Color(0xFFF9F7F5)],
      );
      final SeedPressSurface closeSurface = tester.widget<SeedPressSurface>(
        find.byType(SeedPressSurface),
      );
      expect(closeSurface.semanticLabel, 'Dismiss notice');
      expect(find.byIcon(Icons.cancel), findsOneWidget);
      await tester.tap(find.byType(SeedPressSurface));
      await tester.pumpAndSettle();
      expect(dismissCount, 1);
    });

    testWidgets('supports content and child slots alongside inline text',
        (WidgetTester tester) async {
      const Key contentKey = ValueKey<String>('custom-content');
      await tester.pumpWidget(
        _host(
          const SeedCallout(
            title: 'Notice',
            description: 'Details',
            content: SizedBox(
              key: contentKey,
              height: 24,
              child: Text('Custom content'),
            ),
          ),
        ),
      );
      expect(find.byKey(contentKey), findsOneWidget);
      expect(find.text('Custom content'), findsOneWidget);
      expect(find.byType(RichText), findsWidgets);
      final TextSpan span = _richTextWidget(tester).textSpan! as TextSpan;
      expect(span.children!.length, 2);
      expect((span.children![0] as TextSpan).text, 'Notice  ');
      expect((span.children![1] as TextSpan).text, 'Details');

      await tester.pumpWidget(
        _host(
          const SeedCallout(
            child: Text('Child content'),
          ),
        ),
      );
      expect(find.text('Child content'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SeedCallout),
          matching: find.byWidgetPredicate(
            (Widget widget) => widget is Text && widget.textSpan != null,
          ),
        ),
        findsNothing,
      );
    });

    testWidgets('rejects invalid slot combinations',
        (WidgetTester tester) async {
      expect(
        () => SeedCallout(),
        throwsAssertionError,
      );
      expect(
        () => SeedCallout(
          description: 'Description',
          content: const Text('Content'),
          child: const Text('Child'),
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedCallout(
          description: 'Description',
          onLinkPressed: () {},
        ),
        throwsAssertionError,
      );
    });
  });
}
