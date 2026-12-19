import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:seed_ui/seed_ui.dart';

Widget _host(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
  double width = 320,
  double height = 480,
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
              child: SizedBox(
                width: width,
                height: height,
                child: child,
              ),
            ),
          ),
        );
      },
    ),
  );
}

Padding _rootPadding(WidgetTester tester) {
  return tester.widget<Padding>(
    find
        .descendant(
          of: find.byType(SeedResultSection),
          matching: find.byWidgetPredicate(
            (Widget widget) =>
                widget is Padding &&
                widget.padding ==
                    const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
          ),
        )
        .first,
  );
}

void main() {
  group('SeedResultSection', () {
    testWidgets('renders large source typography and root padding',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedResultSection(
            title: '결과 타이틀',
            description: '부가 설명을 적어주세요',
          ),
        ),
      );
      _rootPadding(tester);
      final SeedColors colors = SeedColors.light;
      final Text title = tester.widget<Text>(find.text('결과 타이틀'));
      expect(title.textAlign, TextAlign.center);
      expect(title.style?.fontSize, 22);
      expect(title.style?.height, closeTo(30 / 22, 0.000001));
      expect(title.style?.fontWeight, FontWeight.w700);
      expect(title.style?.color, colors.fgNeutral);
      final Text description = tester.widget<Text>(find.text('부가 설명을 적어주세요'));
      expect(description.textAlign, TextAlign.center);
      expect(description.style?.fontSize, 16);
      expect(description.style?.height, closeTo(22 / 16, 0.000001));
      expect(description.style?.fontWeight, FontWeight.w400);
      expect(description.style?.color, colors.fgNeutralMuted);
      expect(find.byWidgetPredicate((Widget widget) {
        return widget is Padding &&
            widget.padding == const EdgeInsets.only(bottom: 28);
      }), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (Widget widget) => widget is SizedBox && widget.height == 12,
        ),
        findsOneWidget,
      );
      final double centerX =
          tester.getCenter(find.byType(SeedResultSection)).dx;
      expect(tester.getCenter(find.text('결과 타이틀')).dx, closeTo(centerX, 0.001));
    });

    testWidgets('renders medium size metrics', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedResultSection(
            size: SeedResultSectionSize.medium,
            title: '중간 타이틀',
            description: '중간 설명',
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      final Text title = tester.widget<Text>(find.text('중간 타이틀'));
      expect(title.style?.fontSize, 16);
      expect(title.style?.height, closeTo(22 / 16, 0.000001));
      expect(title.style?.fontWeight, FontWeight.w700);
      expect(title.style?.color, colors.fgNeutral);
      final Text description = tester.widget<Text>(find.text('중간 설명'));
      expect(description.style?.fontSize, 14);
      expect(description.style?.height, closeTo(19 / 14, 0.000001));
      expect(description.style?.fontWeight, FontWeight.w400);
      expect(description.style?.color, colors.fgNeutralMuted);
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Padding &&
              widget.padding == const EdgeInsets.only(bottom: 24),
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) => widget is SizedBox && widget.height == 8,
        ),
        findsOneWidget,
      );
    });

    testWidgets('renders asset slot before centered text',
        (WidgetTester tester) async {
      const ValueKey<String> assetKey = ValueKey<String>('result-asset');
      await tester.pumpWidget(
        _host(
          const SeedResultSection(
            asset: SizedBox(
              key: assetKey,
              width: 40,
              height: 40,
              child: ColoredBox(color: Color(0xFF000000)),
            ),
            title: '성공했어요',
            description: '요청이 성공적으로 완료되었습니다',
          ),
        ),
      );
      expect(find.byKey(assetKey), findsOneWidget);
      final Offset assetBottom = tester.getBottomLeft(find.byKey(assetKey));
      final Offset titleTop = tester.getTopLeft(find.text('성공했어요'));
      expect(titleTop.dy, closeTo(assetBottom.dy, 0.001));
      final double centerX =
          tester.getCenter(find.byType(SeedResultSection)).dx;
      expect(tester.getCenter(find.text('성공했어요')).dx, closeTo(centerX, 0.001));
    });

    testWidgets('renders primary and secondary default actions',
        (WidgetTester tester) async {
      int primaryCount = 0;
      int secondaryCount = 0;
      await tester.pumpWidget(
        _host(
          SeedResultSection(
            title: '결과',
            description: '설명',
            primaryActionLabel: 'Primary Action',
            onPrimaryAction: () => primaryCount++,
            secondaryActionLabel: 'Secondary Action',
            onSecondaryAction: () => secondaryCount++,
          ),
        ),
      );
      final List<SeedButton> buttons =
          tester.widgetList<SeedButton>(find.byType(SeedButton)).toList();
      expect(buttons.length, 2);
      expect(buttons[0].variant, SeedButtonVariant.neutralWeak);
      expect(buttons[0].size, SeedButtonSize.medium);
      expect(buttons[0].label, 'Primary Action');
      expect(buttons[1].variant, SeedButtonVariant.ghost);
      expect(buttons[1].size, SeedButtonSize.small);
      expect(buttons[1].label, 'Secondary Action');
      expect(buttons[1].fontWeight, SeedTypography.bold);
      final Offset primaryTop = tester.getTopLeft(find.text('Primary Action'));
      final Offset secondaryTop =
          tester.getTopLeft(find.text('Secondary Action'));
      expect(secondaryTop.dy, greaterThan(primaryTop.dy));
      expect(
        find.byWidgetPredicate(
          (Widget widget) => widget is SizedBox && widget.height == 20,
        ),
        findsOneWidget,
      );
      final double centerX =
          tester.getCenter(find.byType(SeedResultSection)).dx;
      expect(tester.getCenter(find.text('Primary Action')).dx,
          closeTo(centerX, 0.001));
      expect(tester.getCenter(find.text('Secondary Action')).dx,
          closeTo(centerX, 0.001));
      await tester.tap(find.text('Primary Action'));
      await tester.pump();
      expect(primaryCount, 1);
      await tester.tap(find.text('Secondary Action'));
      await tester.pump();
      expect(secondaryCount, 1);
    });

    testWidgets('supports disabled and custom action slots',
        (WidgetTester tester) async {
      int primaryCount = 0;
      await tester.pumpWidget(
        _host(
          SeedResultSection(
            title: '결과',
            primaryActionLabel: 'Primary Action',
            onPrimaryAction: () => primaryCount++,
            primaryActionEnabled: false,
          ),
        ),
      );
      final SeedButton primary =
          tester.widget<SeedButton>(find.byType(SeedButton));
      expect(primary.onPressed, isNull);
      await tester.tap(find.text('Primary Action'));
      await tester.pump();
      expect(primaryCount, 0);

      await tester.pumpWidget(
        _host(
          const SeedResultSection(
            title: '결과',
            primaryAction: SeedButton(
              label: '커스텀 액션',
              variant: SeedButtonVariant.brandSolid,
              size: SeedButtonSize.large,
            ),
            secondaryAction: SizedBox(
              height: 24,
              child: Text('보조 슬롯'),
            ),
          ),
        ),
      );
      final SeedButton custom =
          tester.widget<SeedButton>(find.byType(SeedButton));
      expect(custom.label, '커스텀 액션');
      expect(custom.variant, SeedButtonVariant.brandSolid);
      expect(find.text('보조 슬롯'), findsOneWidget);
    });

    testWidgets('defaults missing callbacks to enabled no-op buttons',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedResultSection(
            title: '결과',
            primaryActionLabel: '확인',
            secondaryActionLabel: '취소',
          ),
        ),
      );
      final List<SeedButton> buttons =
          tester.widgetList<SeedButton>(find.byType(SeedButton)).toList();
      expect(buttons.length, 2);
      expect(buttons[0].onPressed, isNotNull);
      expect(buttons[1].onPressed, isNotNull);
      await tester.tap(find.text('확인'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps bottom text padding even without actions',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedResultSection(description: '설명만 있는 결과'),
        ),
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Padding &&
              widget.padding == const EdgeInsets.only(bottom: 28),
        ),
        findsOneWidget,
      );
      expect(find.byType(SeedButton), findsNothing);
    });

    testWidgets('supports all optional slots empty and unbounded scroll',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const SeedResultSection()));
      expect(find.byType(Text), findsNothing);
      expect(find.byType(SeedButton), findsNothing);
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          home: SingleChildScrollView(
            child: SizedBox(
              width: 320,
              child: const SeedResultSection(
                title: '스크롤 안',
                description: '높이 제한 없음',
              ),
            ),
          ),
        ),
      );
      expect(find.text('스크롤 안'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('applies dark theme colors and semantic label',
        (WidgetTester tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const SeedResultSection(
            title: '성공',
            description: '완료되었습니다',
            semanticLabel: '결과 안내',
          ),
          theme: SeedTheme.dark(),
        ),
      );
      expect(
        tester.widget<Text>(find.text('성공')).style?.color,
        SeedColors.dark.fgNeutral,
      );
      expect(
        tester.widget<Text>(find.text('완료되었습니다')).style?.color,
        SeedColors.dark.fgNeutralMuted,
      );
      expect(find.bySemanticsLabel('결과 안내'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('rejects conflicting action props',
        (WidgetTester tester) async {
      expect(
        () => SeedResultSection(
          primaryActionLabel: '레이블',
          primaryAction: const SizedBox.shrink(),
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedResultSection(onPrimaryAction: () {}),
        throwsAssertionError,
      );
    });
  });
}
