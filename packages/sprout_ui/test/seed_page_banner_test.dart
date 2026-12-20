import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
  double width = 320,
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
              alignment: Alignment.topCenter,
              child: SizedBox(width: width, child: child),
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
      of: find.byType(SeedPageBanner),
      matching: find.byType(Container),
    ),
  );
  for (final Container container in containers) {
    final Decoration? decoration = container.decoration;
    if (decoration is BoxDecoration &&
        (decoration.color != null || decoration.gradient != null)) {
      return container;
    }
  }
  throw StateError('PageBanner root Container not found');
}

BoxDecoration _rootDecoration(WidgetTester tester) {
  return _rootContainer(tester).decoration! as BoxDecoration;
}

Text _richTextWidget(WidgetTester tester) {
  return tester.widget<Text>(
    find
        .descendant(
          of: find.byType(SeedPageBanner),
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
      of: find.byType(SeedPageBanner),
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

class _ToneCase {
  const _ToneCase(this.tone, this.variant);

  final SeedPageBannerTone tone;
  final SeedPageBannerVariant variant;
}

Color _expectedBackground(
  SeedColors colors,
  SeedPageBannerTone tone,
  SeedPageBannerVariant variant,
) {
  final bool solid = variant == SeedPageBannerVariant.solid;
  switch (tone) {
    case SeedPageBannerTone.neutral:
      return solid ? colors.bgNeutralSolid : colors.bgNeutralWeak;
    case SeedPageBannerTone.informative:
      return solid ? colors.bgInformativeSolid : colors.bgInformativeWeak;
    case SeedPageBannerTone.positive:
      return solid ? colors.bgPositiveSolid : colors.bgPositiveWeak;
    case SeedPageBannerTone.warning:
      return solid ? colors.bgWarningSolid : colors.bgWarningWeak;
    case SeedPageBannerTone.critical:
      return solid ? colors.bgCriticalSolid : colors.bgCriticalWeak;
    case SeedPageBannerTone.magic:
      return Colors.transparent;
  }
}

Color _expectedContent(
  SeedColors colors,
  SeedPageBannerTone tone,
  SeedPageBannerVariant variant,
) {
  final bool solid = variant == SeedPageBannerVariant.solid;
  switch (tone) {
    case SeedPageBannerTone.neutral:
      return solid ? colors.fgOnNeutralSolid : colors.fgNeutral;
    case SeedPageBannerTone.informative:
      return solid ? colors.fgOnInformativeSolid : colors.fgInformativeContrast;
    case SeedPageBannerTone.positive:
      return solid ? colors.fgOnPositiveSolid : colors.fgPositiveContrast;
    case SeedPageBannerTone.warning:
      return solid ? colors.fgOnWarningSolid : colors.fgWarningContrast;
    case SeedPageBannerTone.critical:
      return solid ? colors.fgOnCriticalSolid : colors.fgCriticalContrast;
    case SeedPageBannerTone.magic:
      return colors.fgNeutral;
  }
}

void main() {
  group('SeedPageBanner', () {
    testWidgets('renders source defaults for neutral weak display',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedPageBanner(description: '사업자 정보를 등록해주세요.')),
      );
      final SeedColors colors = SeedColors.light;
      final BoxDecoration decoration = _rootDecoration(tester);
      expect(decoration.color, colors.bgNeutralWeak);
      expect(decoration.gradient, isNull);
      expect(decoration.borderRadius, isNull);
      expect(tester.getSize(find.byType(SeedPageBanner)), const Size(320, 39));
      final Text text = _richTextWidget(tester);
      final TextSpan rootSpan = text.textSpan! as TextSpan;
      expect(rootSpan.style?.fontSize, 14);
      expect(rootSpan.style?.height, closeTo(19 / 14, 0.000001));
      expect(rootSpan.style?.fontWeight, FontWeight.w500);
      expect(rootSpan.style?.color, colors.fgNeutral);
      expect(rootSpan.toPlainText(), '사업자 정보를 등록해주세요.');
      expect(
        find.descendant(
          of: find.byType(SeedPageBanner),
          matching: find.byWidgetPredicate(
            (Widget widget) =>
                widget is Padding &&
                widget.padding == const EdgeInsets.fromLTRB(16, 10, 16, 10),
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('renders inline bold title with two spaces and icon slot',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedPageBanner(
            title: '미노출',
            description: '사업자 정보를 등록해주세요.',
            prefixIcon: Icon(Icons.info),
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      final TextSpan rootSpan = _richTextWidget(tester).textSpan! as TextSpan;
      final List<InlineSpan> spans = rootSpan.children!;
      expect(spans.length, 2);
      final TextSpan titleSpan = spans[0] as TextSpan;
      final TextSpan descriptionSpan = spans[1] as TextSpan;
      expect(titleSpan.text, '미노출  ');
      expect(titleSpan.style?.fontSize, 14);
      expect(titleSpan.style?.height, closeTo(19 / 14, 0.000001));
      expect(titleSpan.style?.fontWeight, FontWeight.w700);
      expect(titleSpan.style?.color, colors.fgNeutral);
      expect(descriptionSpan.text, '사업자 정보를 등록해주세요.');
      expect(descriptionSpan.style?.fontWeight, FontWeight.w500);
      final IconThemeData iconTheme = _iconThemeOf(tester, Icons.info);
      expect(iconTheme.color, colors.fgNeutral);
      expect(iconTheme.size, 16);
      expect(
        tester.getTopLeft(find.byIcon(Icons.info)).dy,
        closeTo(10 + 1.5, 0.001),
      );
    });

    testWidgets('applies all tone and variant colors in light and dark themes',
        (WidgetTester tester) async {
      const List<_ToneCase> cases = <_ToneCase>[
        _ToneCase(SeedPageBannerTone.neutral, SeedPageBannerVariant.weak),
        _ToneCase(SeedPageBannerTone.neutral, SeedPageBannerVariant.solid),
        _ToneCase(SeedPageBannerTone.informative, SeedPageBannerVariant.weak),
        _ToneCase(SeedPageBannerTone.informative, SeedPageBannerVariant.solid),
        _ToneCase(SeedPageBannerTone.positive, SeedPageBannerVariant.weak),
        _ToneCase(SeedPageBannerTone.positive, SeedPageBannerVariant.solid),
        _ToneCase(SeedPageBannerTone.warning, SeedPageBannerVariant.weak),
        _ToneCase(SeedPageBannerTone.warning, SeedPageBannerVariant.solid),
        _ToneCase(SeedPageBannerTone.critical, SeedPageBannerVariant.weak),
        _ToneCase(SeedPageBannerTone.critical, SeedPageBannerVariant.solid),
      ];
      for (final Brightness brightness in <Brightness>[
        Brightness.light,
        Brightness.dark,
      ]) {
        final ThemeData theme = brightness == Brightness.dark
            ? SeedTheme.dark()
            : SeedTheme.light();
        final SeedColors expectedColors =
            brightness == Brightness.dark ? SeedColors.dark : SeedColors.light;
        for (final _ToneCase entry in cases) {
          await tester.pumpWidget(
            _host(
              SeedPageBanner(
                key: ValueKey<String>(
                  '${brightness.name}-${entry.tone.name}-${entry.variant.name}',
                ),
                tone: entry.tone,
                variant: entry.variant,
                description: 'Tone',
                prefixIcon: const Icon(Icons.info),
              ),
              theme: theme,
            ),
          );
          final BoxDecoration decoration = _rootDecoration(tester);
          expect(
            decoration.color,
            _expectedBackground(expectedColors, entry.tone, entry.variant),
            reason:
                '${brightness.name}-${entry.tone.name}-${entry.variant.name}',
          );
          final Color content =
              _expectedContent(expectedColors, entry.tone, entry.variant);
          expect(_iconThemeOf(tester, Icons.info).color, content);
          expect(
            (_richTextWidget(tester).textSpan! as TextSpan).style?.color,
            content,
          );
        }
      }
    });

    testWidgets('renders magic weak gradient in light and dark themes',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedPageBanner(
            tone: SeedPageBannerTone.magic,
            description: 'Magic',
            prefixIcon: Icon(Icons.auto_awesome),
          ),
        ),
      );
      BoxDecoration decoration = _rootDecoration(tester);
      expect(decoration.color, isNull);
      expect(
        _gradientColors(decoration),
        <Color>[Color(0xFFFEF6F7), Color(0xFFFEF0E7), Color(0xFFF9F7F5)],
      );
      final LinearGradient gradient = decoration.gradient! as LinearGradient;
      expect(gradient.stops, <double>[0, 0.8, 1]);
      expect(_iconThemeOf(tester, Icons.auto_awesome).color,
          SeedColors.light.fgNeutral);
      expect(
        (_richTextWidget(tester).textSpan! as TextSpan).style?.color,
        SeedColors.light.fgNeutral,
      );

      await tester.pumpWidget(
        _host(
          const SeedPageBanner(
            tone: SeedPageBannerTone.magic,
            description: 'Magic',
            prefixIcon: Icon(Icons.auto_awesome),
          ),
          theme: SeedTheme.dark(),
        ),
      );
      decoration = _rootDecoration(tester);
      expect(decoration.color, isNull);
      expect(
        _gradientColors(decoration),
        <Color>[Color(0xFF2D252D), Color(0xFF3A312B), Color(0xFF333232)],
      );
      expect(_iconThemeOf(tester, Icons.auto_awesome).color,
          SeedColors.dark.fgNeutral);
      expect(
        (_richTextWidget(tester).textSpan! as TextSpan).style?.color,
        SeedColors.dark.fgNeutral,
      );
    });

    testWidgets('renders action button and keeps single line height',
        (WidgetTester tester) async {
      int actionCount = 0;
      await tester.pumpWidget(
        _host(
          SeedPageBanner(
            description: '사업자 정보를 등록해주세요.',
            actionLabel: '등록하기',
            onAction: () => actionCount++,
          ),
        ),
      );
      expect(find.byType(SeedPageBannerButton), findsOneWidget);
      expect(find.text('등록하기'), findsOneWidget);
      final Text actionText = tester.widget<Text>(find.text('등록하기'));
      expect(actionText.style?.fontSize, 13);
      expect(actionText.style?.height, closeTo(18 / 13, 0.000001));
      expect(actionText.style?.fontWeight, FontWeight.w700);
      expect(actionText.style?.color, SeedColors.light.fgNeutral);
      expect(tester.getSize(find.byType(SeedPageBanner)).height, 39);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(SeedPageBannerButton));
      await tester.pump();
      expect(actionCount, 1);
    });

    testWidgets('wraps the action button below long content on narrow widths',
        (WidgetTester tester) async {
      const String description =
          '아주 긴 안내 문구가 페이지 배너의 좁은 너비를 가득 채워서 액션 버튼이 다음 줄로 내려가야 합니다.';
      await tester.pumpWidget(
        _host(
          const SeedPageBanner(
            description: description,
            actionLabel: '자세히 보기',
          ),
          width: 180,
        ),
      );
      expect(tester.takeException(), isNull);
      final Finder body = find.byWidget(_richTextWidget(tester));
      final double actionTop = tester.getTopLeft(find.text('자세히 보기')).dy;
      final double bodyBottom = tester.getBottomLeft(body).dy;
      expect(actionTop, greaterThan(bodyBottom));
      expect(
          tester.getSize(find.byType(SeedPageBanner)).height, greaterThan(39));
    });

    testWidgets('clips oversized explicit prefix and close icons to slots',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedPageBanner(
            description: 'Icons',
            prefixIcon: const Icon(Icons.info, size: 32),
            closeIcon: const Icon(Icons.close, size: 32),
            onDismiss: () {},
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byIcon(Icons.info)), const Size(16, 16));
      expect(tester.getSize(find.byIcon(Icons.close)), const Size(16, 16));
      for (final IconData icon in <IconData>[Icons.info, Icons.close]) {
        final Finder clip = find
            .ancestor(of: find.byIcon(icon), matching: find.byType(ClipRect))
            .first;
        expect(tester.getSize(clip), const Size(16, 16));
      }
    });

    testWidgets('highlights actionable banner and close button on hover',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedPageBanner(
            description: 'Hover',
            onTap: () {},
          ),
        ),
      );
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(SeedPageBanner)));
      await tester.pump();
      SeedPressSurface surface =
          tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
      expect(surface.backgroundColor, SeedColors.light.bgNeutralWeakPressed);
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      surface = tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
      expect(surface.backgroundColor, SeedColors.light.bgNeutralWeak);

      await tester.pumpWidget(
        _host(
          SeedPageBanner(
            key: const ValueKey<String>('close-hover'),
            description: 'Hover close',
            onDismiss: () {},
          ),
        ),
      );
      await mouse.moveTo(tester.getCenter(find.byIcon(Icons.close)));
      await tester.pump();
      surface = tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
      expect(
        surface.backgroundColor,
        SeedColors.light.bgTransparentPressed,
      );
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      surface = tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
      expect(surface.backgroundColor, SeedColors.light.bgTransparent);
    });

    testWidgets('supports custom suffix slot', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedPageBanner(
            description: '내용',
            suffix: Text('사용자 지정'),
          ),
        ),
      );
      expect(find.text('사용자 지정'), findsOneWidget);
      expect(find.byType(SeedPageBannerButton), findsNothing);
    });

    testWidgets('dismisses on close and calls callbacks',
        (WidgetTester tester) async {
      int dismissCount = 0;
      int closeCount = 0;
      await tester.pumpWidget(
        _host(
          SeedPageBanner(
            description: '닫을 수 있는 배너',
            onDismiss: () => dismissCount++,
            onClose: () => closeCount++,
            closeButtonSemanticLabel: '배너 닫기',
          ),
        ),
      );
      final SemanticsHandle semantics = tester.ensureSemantics();
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.bySemanticsLabel('배너 닫기'), findsOneWidget);
      expect(find.byType(SeedPressSurface), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      expect(dismissCount, 1);
      expect(closeCount, 1);
      expect(find.text('닫을 수 있는 배너'), findsNothing);
      expect(find.byType(SeedPressSurface), findsNothing);
      semantics.dispose();
    });

    testWidgets('supports controlled and default open state',
        (WidgetTester tester) async {
      int dismissCount = 0;
      await tester.pumpWidget(
        _host(
          SeedPageBanner(
            description: '숨김',
            open: false,
            onDismiss: () => dismissCount++,
          ),
        ),
      );
      expect(find.text('숨김'), findsNothing);

      await tester.pumpWidget(
        _host(
          SeedPageBanner(
            key: const ValueKey<String>('default-closed'),
            description: '기본 숨김',
            defaultOpen: false,
            onDismiss: () => dismissCount++,
          ),
        ),
      );
      expect(find.text('기본 숨김'), findsNothing);

      await tester.pumpWidget(
        _host(
          SeedPageBanner(
            key: const ValueKey<String>('controlled'),
            description: '제어 상태',
            open: true,
            onDismiss: () => dismissCount++,
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      expect(dismissCount, 1);
      expect(find.text('제어 상태'), findsOneWidget);
    });

    testWidgets('actionable banner shows chevron, presses content, and taps',
        (WidgetTester tester) async {
      int tapCount = 0;
      await tester.pumpWidget(
        _host(
          SeedPageBanner(
            description: '전체 영역을 탭할 수 있습니다.',
            onTap: () => tapCount++,
            semanticLabel: '안내 배너',
          ),
        ),
      );
      final SemanticsHandle semantics = tester.ensureSemantics();
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
      final IconThemeData chevronTheme =
          _iconThemeOf(tester, Icons.chevron_right);
      expect(chevronTheme.color, SeedColors.light.fgNeutral);
      expect(chevronTheme.size, 16);
      expect(find.byType(SeedPressSurface), findsOneWidget);
      final SeedPressSurface surface =
          tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
      expect(surface.backgroundColor, SeedColors.light.bgNeutralWeak);
      expect(surface.pressedBackgroundColor,
          SeedColors.light.bgNeutralWeakPressed);
      expect(surface.isButton, isTrue);
      expect(surface.semanticLabel, '안내 배너');
      expect(find.bySemanticsLabel('안내 배너'), findsOneWidget);
      final TestGesture gesture = await tester
          .startGesture(tester.getCenter(find.byType(SeedPageBanner)));
      await tester.pump();
      expect(
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
        SeedMotion.pressScale,
      );
      await gesture.up();
      await tester.pump();
      expect(tapCount, 1);
      semantics.dispose();
    });

    testWidgets('actionable magic banner switches gradient on hover and press',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedPageBanner(
            tone: SeedPageBannerTone.magic,
            description: 'Magic',
            onTap: () {},
          ),
        ),
      );
      BoxDecoration decoration =
          _gradientContainer(tester).decoration! as BoxDecoration;
      expect(
        _gradientColors(decoration),
        <Color>[Color(0xFFFEF6F7), Color(0xFFFEF0E7), Color(0xFFF9F7F5)],
      );
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(SeedPageBanner)));
      await tester.pump();
      decoration = _gradientContainer(tester).decoration! as BoxDecoration;
      expect(
        _gradientColors(decoration),
        <Color>[Color(0xFFFBF0F2), Color(0xFFFFE8DB), Color(0xFFF5F2EF)],
      );
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      decoration = _gradientContainer(tester).decoration! as BoxDecoration;
      expect(
        _gradientColors(decoration),
        <Color>[Color(0xFFFEF6F7), Color(0xFFFEF0E7), Color(0xFFF9F7F5)],
      );
    });

    testWidgets('actionable magic banner switches to pressed gradient',
        (WidgetTester tester) async {
      int tapCount = 0;
      await tester.pumpWidget(
        _host(
          SeedPageBanner(
            tone: SeedPageBannerTone.magic,
            description: 'Magic',
            onTap: () => tapCount++,
          ),
        ),
      );
      BoxDecoration decoration =
          _gradientContainer(tester).decoration! as BoxDecoration;
      expect(
        _gradientColors(decoration),
        <Color>[Color(0xFFFEF6F7), Color(0xFFFEF0E7), Color(0xFFF9F7F5)],
      );
      final TestGesture gesture = await tester
          .startGesture(tester.getCenter(find.byType(SeedPageBanner)));
      await tester.pump();
      decoration = _gradientContainer(tester).decoration! as BoxDecoration;
      expect(
        _gradientColors(decoration),
        <Color>[Color(0xFFFBF0F2), Color(0xFFFFE8DB), Color(0xFFF5F2EF)],
      );
      await gesture.up();
      await tester.pump();
      expect(tapCount, 1);
      decoration = _gradientContainer(tester).decoration! as BoxDecoration;
      expect(
        _gradientColors(decoration),
        <Color>[Color(0xFFFEF6F7), Color(0xFFFEF0E7), Color(0xFFF9F7F5)],
      );
    });

    testWidgets('respects reduced motion and disabled state',
        (WidgetTester tester) async {
      int tapCount = 0;
      await tester.pumpWidget(
        _host(
          SeedPageBanner(
            description: 'Motion',
            onTap: () => tapCount++,
          ),
          disableAnimations: true,
        ),
      );
      final TestGesture gesture = await tester
          .startGesture(tester.getCenter(find.byType(SeedPageBanner)));
      await tester.pump();
      expect(
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
        1,
      );
      await gesture.up();
      await tester.pump();
      expect(tapCount, 1);
      await tester.pumpWidget(
        _host(
          SeedPageBanner(
            key: const ValueKey<String>('disabled'),
            description: 'Disabled',
            enabled: false,
            onTap: () => tapCount++,
          ),
        ),
      );
      await tester.tap(find.byType(SeedPageBanner));
      await tester.pump();
      expect(tapCount, 1);
    });

    testWidgets('rejects magic tone with solid variant',
        (WidgetTester tester) async {
      expect(
        () => SeedPageBanner(
          tone: SeedPageBannerTone.magic,
          variant: SeedPageBannerVariant.solid,
          description: 'Magic',
        ),
        throwsAssertionError,
      );
    });
  });
}
