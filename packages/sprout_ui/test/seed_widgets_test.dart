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
          child: Scaffold(body: Center(child: child)),
        );
      },
    ),
  );
}

AnimatedContainer _surfaceContainer(WidgetTester tester) {
  final Finder finder = find.descendant(
    of: find.byType(SeedPressSurface),
    matching: find.byType(AnimatedContainer),
  );
  return tester.widget<AnimatedContainer>(finder.first);
}

Color? _surfaceTargetColor(WidgetTester tester) {
  final AnimatedContainer container = _surfaceContainer(tester);
  final Decoration? decoration = container.decoration;
  return decoration is BoxDecoration ? decoration.color : null;
}

double _surfaceScale(WidgetTester tester) {
  final Finder finder = find.descendant(
    of: find.byType(SeedPressSurface),
    matching: find.byType(Transform),
  );
  final Transform transform = tester.widget<Transform>(finder.first);
  return transform.transform.storage[0];
}

Future<TestGesture> _holdPress(WidgetTester tester, Finder finder) async {
  final TestGesture gesture =
      await tester.startGesture(tester.getCenter(finder));
  await tester.pump(const Duration(milliseconds: 110));
  await tester.pumpAndSettle();
  return gesture;
}

List<CustomPaint> _focusRingPaints(WidgetTester tester) {
  return tester
      .widgetList<CustomPaint>(
    find.descendant(
      of: find.byType(SeedPressSurface),
      matching: find.byType(CustomPaint),
    ),
  )
      .where((CustomPaint paint) {
    final CustomPainter? painter = paint.foregroundPainter;
    return painter != null &&
        painter.runtimeType.toString().contains('SeedFocusRingPainter');
  }).toList();
}

Material? _sheetMaterial(WidgetTester tester, Finder content) {
  final Iterable<Material> materials = tester.widgetList<Material>(
      find.ancestor(of: content, matching: find.byType(Material)));
  for (final Material material in materials) {
    if (material.shape is RoundedRectangleBorder &&
        material.color != null &&
        material.color!.a > 0) {
      return material;
    }
  }
  return null;
}

class _SheetHost extends StatefulWidget {
  const _SheetHost({
    super.key,
    this.showHandle = false,
    this.showCloseButton = true,
    this.isDismissible = true,
    this.enableDrag = true,
    this.headerAlign = SeedBottomSheetHeaderAlign.left,
    this.useBuilder = false,
  });

  final bool showHandle;
  final bool showCloseButton;
  final bool isDismissible;
  final bool enableDrag;
  final SeedBottomSheetHeaderAlign headerAlign;
  final bool useBuilder;

  @override
  State<_SheetHost> createState() => _SheetHostState();
}

class _SheetHostState extends State<_SheetHost> {
  Future<String?>? result;

  void _open() {
    final Future<String?> future = showSeedBottomSheet<String>(
      context: context,
      title: 'Sheet title',
      description: 'Sheet description',
      showHandle: widget.showHandle,
      showCloseButton: widget.showCloseButton,
      isDismissible: widget.isDismissible,
      enableDrag: widget.enableDrag,
      headerAlign: widget.headerAlign,
      body: widget.useBuilder ? null : const Text('Sheet body'),
      builder: widget.useBuilder
          ? (BuildContext context) => const Text('Built body')
          : null,
      footer: Builder(
        builder: (BuildContext footerContext) {
          return SeedButton(
            label: 'Confirm',
            variant: SeedButtonVariant.neutralSolid,
            onPressed: () => Navigator.of(footerContext).pop('confirmed'),
          );
        },
      ),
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
          label: 'Open sheet',
          onPressed: _open,
        ),
      ),
    );
  }
}

void main() {
  group('SeedPressSurface', () {
    testWidgets('uses NoSplash and disables default ripple',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedPressSurface(
            onTap: () {},
            backgroundColor: SeedColors.light.bgLayer,
            pressedBackgroundColor: SeedColors.light.bgLayerDefaultPressed,
            padding: const EdgeInsets.all(16),
            child: const Text('Press me'),
          ),
        ),
      );
      final InkWell inkWell = tester.widget<InkWell>(
        find.descendant(
            of: find.byType(SeedPressSurface), matching: find.byType(InkWell)),
      );
      expect(inkWell.splashFactory, same(NoSplash.splashFactory));
      expect(inkWell.splashColor, Colors.transparent);
      expect(inkWell.highlightColor, Colors.transparent);
      expect(inkWell.hoverColor, Colors.transparent);
      expect(inkWell.focusColor, Colors.transparent);
      expect(
          inkWell.overlayColor?.resolve(<WidgetState>{}), Colors.transparent);
    });

    testWidgets('scales down while pressed and returns on release',
        (WidgetTester tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        _host(
          SeedPressSurface(
            onTap: () => tapped = true,
            backgroundColor: SeedColors.light.bgLayer,
            pressedBackgroundColor: SeedColors.light.bgLayerDefaultPressed,
            child: const SizedBox(width: 120, height: 48),
          ),
        ),
      );
      expect(_surfaceScale(tester), closeTo(1, 0.0001));
      expect(_surfaceTargetColor(tester), SeedColors.light.bgLayer);

      final TestGesture gesture =
          await _holdPress(tester, find.byType(SeedPressSurface));
      expect(_surfaceScale(tester), closeTo(46 / 48, 0.001));
      expect(
          _surfaceTargetColor(tester), SeedColors.light.bgLayerDefaultPressed);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(_surfaceScale(tester), closeTo(1, 0.0001));
      expect(_surfaceTargetColor(tester), SeedColors.light.bgLayer);
      expect(tapped, isTrue);
    });

    testWidgets('starts press scale immediately inside a scroll view',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SeedTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  const SizedBox(height: 300),
                  SeedPressSurface(
                    onTap: () {},
                    child: const SizedBox(width: 120, height: 48),
                  ),
                  const SizedBox(height: 900),
                ],
              ),
            ),
          ),
        ),
      );
      final TestGesture gesture = await tester
          .startGesture(tester.getCenter(find.byType(SeedPressSurface)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 32));
      expect(_surfaceScale(tester), lessThan(1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_surfaceScale(tester), closeTo(1, 0.0001));
    });

    testWidgets('uses pressed background on mouse hover without scaling',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedPressSurface(
            onTap: () {},
            backgroundColor: SeedColors.light.bgLayer,
            pressedBackgroundColor: SeedColors.light.bgLayerDefaultPressed,
            child: const SizedBox(width: 120, height: 48),
          ),
        ),
      );
      final TestGesture mouse =
          await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(SeedPressSurface)));
      await tester.pumpAndSettle();
      expect(
        _surfaceTargetColor(tester),
        SeedColors.light.bgLayerDefaultPressed,
      );
      expect(_surfaceScale(tester), closeTo(1, 0.0001));
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_surfaceTargetColor(tester), SeedColors.light.bgLayer);
    });

    testWidgets('supports explicit pressed scale override',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedPressSurface(
            onTap: () {},
            pressedScale: 0.9,
            child: const SizedBox(width: 120, height: 48),
          ),
        ),
      );
      final TestGesture gesture =
          await _holdPress(tester, find.byType(SeedPressSurface));
      expect(_surfaceScale(tester), closeTo(0.9, 0.001));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_surfaceScale(tester), closeTo(1, 0.0001));
    });

    testWidgets('does not scale when disableAnimations is true',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedPressSurface(
            onTap: () {},
            backgroundColor: SeedColors.light.bgLayer,
            pressedBackgroundColor: SeedColors.light.bgLayerDefaultPressed,
            child: const SizedBox(width: 120, height: 48),
          ),
          disableAnimations: true,
        ),
      );
      final TestGesture gesture =
          await _holdPress(tester, find.byType(SeedPressSurface));
      expect(_surfaceScale(tester), closeTo(1, 0.0001));
      expect(
          _surfaceTargetColor(tester), SeedColors.light.bgLayerDefaultPressed);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_surfaceScale(tester), closeTo(1, 0.0001));
    });

    testWidgets('ignores taps when disabled', (WidgetTester tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        _host(
          SeedPressSurface(
            onTap: () => tapped = true,
            enabled: false,
            child: const SizedBox(width: 120, height: 48),
          ),
        ),
      );
      await tester.tap(find.byType(SeedPressSurface));
      await tester.pump();
      expect(tapped, isFalse);
      expect(_surfaceScale(tester), closeTo(1, 0.0001));
      final InkWell inkWell = tester.widget<InkWell>(
        find.descendant(
            of: find.byType(SeedPressSurface), matching: find.byType(InkWell)),
      );
      expect(inkWell.onTap, isNull);
    });

    testWidgets('renders a focus ring while focused and removes it on unfocus',
        (WidgetTester tester) async {
      final FocusHighlightStrategy previous =
          FocusManager.instance.highlightStrategy;
      addTearDown(() {
        FocusManager.instance.highlightStrategy = previous;
      });
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          SeedPressSurface(
            focusNode: focusNode,
            onTap: () {},
            borderRadius: BorderRadius.circular(8),
            child: const SizedBox(width: 120, height: 48),
          ),
        ),
      );
      expect(_focusRingPaints(tester), isEmpty);
      focusNode.requestFocus();
      await tester.pump();
      final List<CustomPaint> paints = _focusRingPaints(tester);
      expect(paints, hasLength(1));
      final dynamic painter = paints.single.foregroundPainter;
      expect(painter.color, SeedColors.light.strokeFocusRing);
      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isFalse);
      expect(_focusRingPaints(tester), isEmpty);
    });

    testWidgets('hides focus ring while highlight mode is touch',
        (WidgetTester tester) async {
      final FocusHighlightStrategy previous =
          FocusManager.instance.highlightStrategy;
      addTearDown(() {
        FocusManager.instance.highlightStrategy = previous;
      });
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          SeedPressSurface(
            focusNode: focusNode,
            onTap: () {},
            borderRadius: BorderRadius.circular(8),
            child: const SizedBox(width: 120, height: 48),
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
      expect(_focusRingPaints(tester), isEmpty);
    });
  });

  group('SeedButton hover', () {
    testWidgets('uses pressed background on hover and restores on exit',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedButton(
            label: 'Hover',
            variant: SeedButtonVariant.brandSolid,
            onPressed: () {},
          ),
        ),
      );
      final TestGesture mouse =
          await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('Hover')));
      await tester.pumpAndSettle();
      expect(
        _surfaceTargetColor(tester),
        SeedColors.light.bgBrandSolidPressed,
      );
      expect(_surfaceScale(tester), closeTo(1, 0.0001));
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_surfaceTargetColor(tester), SeedColors.light.bgBrandSolid);
    });
  });

  group('SeedButton', () {
    testWidgets('renders label, uses source defaults, and handles taps',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(SeedButton(label: 'Continue', onPressed: () => taps++)),
      );
      expect(find.text('Continue'), findsOneWidget);
      final SeedPressSurface surface =
          tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
      expect(surface.backgroundColor, SeedColors.light.bgBrandSolid);
      expect(
          surface.pressedBackgroundColor, SeedColors.light.bgBrandSolidPressed);
      expect(surface.minHeight, 40);
      expect(surface.minWidth, isNull);
      expect(surface.padding,
          const EdgeInsets.symmetric(horizontal: 16, vertical: 10));
      expect(surface.borderRadius, BorderRadius.circular(8));
      expect(surface.isButton, isTrue);
      final Text label = tester.widget<Text>(find.text('Continue'));
      expect(label.style?.fontSize, 14);
      expect(label.style?.height, closeTo(19 / 14, 0.000001));
      expect(label.style?.fontWeight, FontWeight.w700);
      expect(label.style?.color, SeedColors.light.fgOnBrandSolid);
      await tester.tap(find.text('Continue'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('renders every variant with source-backed colors',
        (WidgetTester tester) async {
      final SeedColors colors = SeedColors.light;
      final Map<SeedButtonVariant, (Color, Color)> expected =
          <SeedButtonVariant, (Color, Color)>{
        SeedButtonVariant.brandSolid: (
          colors.bgBrandSolid,
          colors.bgBrandSolidPressed
        ),
        SeedButtonVariant.neutralSolid: (
          colors.bgNeutralSolid,
          colors.bgNeutralSolidPressed
        ),
        SeedButtonVariant.neutralWeak: (
          colors.bgNeutralWeak,
          colors.bgNeutralWeakPressed
        ),
        SeedButtonVariant.criticalSolid: (
          colors.bgCriticalSolid,
          colors.bgCriticalSolidPressed
        ),
        SeedButtonVariant.neutralOutline: (
          colors.bgTransparent,
          colors.bgTransparentPressed
        ),
        SeedButtonVariant.brandOutline: (
          colors.bgTransparent,
          colors.bgTransparentPressed
        ),
        SeedButtonVariant.ghost: (
          colors.bgTransparent,
          colors.bgTransparentPressed
        ),
      };
      for (final SeedButtonVariant variant in SeedButtonVariant.values) {
        await tester.pumpWidget(
          _host(
            SeedButton(
              key: ValueKey<SeedButtonVariant>(variant),
              label: variant.name,
              variant: variant,
              onPressed: () {},
            ),
          ),
        );
        final SeedPressSurface surface =
            tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
        expect(surface.backgroundColor, expected[variant]!.$1,
            reason: variant.name);
        expect(surface.pressedBackgroundColor, expected[variant]!.$2,
            reason: variant.name);
        final bool hasBorder = variant == SeedButtonVariant.neutralOutline ||
            variant == SeedButtonVariant.brandOutline;
        expect(surface.border != null, hasBorder, reason: variant.name);
        expect(
          tester.getSize(find.byType(SeedPressSurface)).height,
          40,
          reason: variant.name,
        );
      }
    });

    testWidgets('renders every size and layout with correct metrics',
        (WidgetTester tester) async {
      const Map<SeedButtonSize, (double, double, double, double, double)>
          expected = <SeedButtonSize, (double, double, double, double, double)>{
        SeedButtonSize.xsmall: (32, 14, 6, 4, 14),
        SeedButtonSize.small: (36, 14, 8, 4, 14),
        SeedButtonSize.medium: (40, 16, 10, 6, 16),
        SeedButtonSize.large: (52, 20, 14, 8, 22),
      };
      for (final SeedButtonSize size in SeedButtonSize.values) {
        await tester.pumpWidget(
          _host(
            SeedButton(
              key: ValueKey<SeedButtonSize>(size),
              label: size.name,
              prefixIcon: const Icon(Icons.add),
              size: size,
              onPressed: () {},
            ),
          ),
        );
        final SeedPressSurface surface =
            tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
        final (
          double minHeight,
          double paddingX,
          double paddingY,
          double gap,
          double iconSize
        ) = expected[size]!;
        expect(surface.minHeight, minHeight, reason: size.name);
        expect(
          tester.getSize(find.byType(SeedPressSurface)).height,
          minHeight,
          reason: size.name,
        );
        expect(
          surface.padding,
          EdgeInsets.symmetric(horizontal: paddingX, vertical: paddingY),
          reason: size.name,
        );
        expect(find.byType(Icon), findsOneWidget, reason: size.name);
        expect(tester.getSize(find.byType(Icon)), Size(iconSize, iconSize),
            reason: size.name);
        final double iconRight = tester.getTopRight(find.byType(Icon)).dx;
        final double labelLeft = tester.getTopLeft(find.text(size.name)).dx;
        expect(labelLeft - iconRight, closeTo(gap, 0.01), reason: size.name);

        await tester.pumpWidget(
          _host(
            SeedButton(
              key: ValueKey<String>('suffix-${size.name}'),
              label: size.name,
              suffixIcon: const Icon(Icons.arrow_forward),
              size: size,
              onPressed: () {},
            ),
          ),
        );
        expect(find.byType(Icon), findsOneWidget, reason: size.name);
        expect(tester.getSize(find.byType(Icon)), Size(iconSize, iconSize),
            reason: size.name);
        final double labelRight = tester.getTopRight(find.text(size.name)).dx;
        final double iconLeft = tester.getTopLeft(find.byType(Icon)).dx;
        expect(iconLeft - labelRight, closeTo(gap, 0.01), reason: size.name);
      }
      for (final SeedButtonSize size in SeedButtonSize.values) {
        await tester.pumpWidget(
          _host(
            SeedButton(
              key: ValueKey<String>('icon-${size.name}'),
              icon: const Icon(Icons.add),
              layout: SeedButtonLayout.iconOnly,
              semanticLabel: 'Add ${size.name}',
              size: size,
              onPressed: () {},
            ),
          ),
        );
        final SeedPressSurface surface =
            tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
        expect(surface.minWidth, expected[size]!.$1, reason: size.name);
        expect(surface.minHeight, expected[size]!.$1, reason: size.name);
        expect(find.byType(Text), findsNothing, reason: size.name);
      }
    });

    testWidgets('auto selects iconOnly layout when only icon is provided',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedButton(
            icon: const Icon(Icons.add),
            semanticLabel: 'Add item',
            onPressed: () {},
          ),
        ),
      );
      final SeedPressSurface surface =
          tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
      expect(surface.minWidth, 40);
      expect(surface.minHeight, 40);
      expect(find.byType(Icon), findsOneWidget);
      expect(find.text('Add item'), findsNothing);
    });

    testWidgets('disabled button uses disabled colors and does not fire',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedButton(
            label: 'Disabled',
            onPressed: () => taps++,
            enabled: false,
          ),
        ),
      );
      final SeedPressSurface surface =
          tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
      expect(surface.enabled, isFalse);
      expect(surface.onTap, isNull);
      expect(surface.backgroundColor, SeedColors.light.bgDisabled);
      expect(surface.pressedBackgroundColor, SeedColors.light.bgDisabled);
      final Text label = tester.widget<Text>(find.text('Disabled'));
      expect(label.style?.color, SeedColors.light.fgDisabled);
      await tester.tap(find.text('Disabled'));
      await tester.pump();
      expect(taps, 0);

      await tester.pumpWidget(
        _host(
          SeedButton(
            key: const ValueKey<String>('null-callback'),
            label: 'No callback',
            onPressed: null,
          ),
        ),
      );
      final SeedPressSurface nullCallbackSurface =
          tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
      expect(nullCallbackSurface.enabled, isFalse);
      expect(nullCallbackSurface.backgroundColor, SeedColors.light.bgDisabled);
    });

    testWidgets(
        'loading button shows progress, blocks presses, and keeps loading background',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedButton(
            label: 'Saving',
            variant: SeedButtonVariant.neutralSolid,
            isLoading: true,
            onPressed: () => taps++,
          ),
        ),
      );
      expect(find.text('Saving'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final SeedPressSurface surface =
          tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
      expect(surface.enabled, isFalse);
      expect(surface.onTap, isNull);
      expect(surface.backgroundColor, SeedColors.light.bgNeutralSolidPressed);
      expect(surface.pressedBackgroundColor,
          SeedColors.light.bgNeutralSolidPressed);
      final CircularProgressIndicator progress =
          tester.widget<CircularProgressIndicator>(
              find.byType(CircularProgressIndicator));
      expect(progress.value, isNull);
      expect(progress.strokeCap, StrokeCap.round);
      expect(progress.backgroundColor,
          SeedColors.light.palette.staticWhiteAlpha300);
      expect(progress.valueColor?.value, SeedColors.light.fgOnNeutralSolid);
      await tester.tap(find.byType(SeedPressSurface), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
      expect(find.byType(Opacity), findsWidgets);

      await tester.pumpWidget(
        _host(
          SeedButton(
            key: const ValueKey<String>('loading-alias'),
            label: 'Loading alias',
            loading: true,
            onPressed: () {},
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpWidget(
        _host(
          SeedButton(
            key: const ValueKey<String>('disabled-loading'),
            label: 'Disabled loading',
            enabled: false,
            isLoading: true,
            onPressed: () {},
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final SeedPressSurface disabledLoadingSurface =
          tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
      expect(
          disabledLoadingSurface.backgroundColor, SeedColors.light.bgDisabled);
      expect(disabledLoadingSurface.enabled, isFalse);
      final Text disabledLoadingLabel =
          tester.widget<Text>(find.text('Disabled loading'));
      expect(disabledLoadingLabel.style?.color, SeedColors.light.fgDisabled);
    });

    testWidgets('press updates background and scale then restores on release',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedButton(
            label: 'Pressed',
            variant: SeedButtonVariant.neutralSolid,
            size: SeedButtonSize.large,
            onPressed: () {},
          ),
        ),
      );
      expect(_surfaceTargetColor(tester), SeedColors.light.bgNeutralSolid);
      final TestGesture gesture =
          await _holdPress(tester, find.byType(SeedPressSurface));
      expect(
          _surfaceTargetColor(tester), SeedColors.light.bgNeutralSolidPressed);
      expect(_surfaceScale(tester), lessThan(1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_surfaceTargetColor(tester), SeedColors.light.bgNeutralSolid);
      expect(_surfaceScale(tester), closeTo(1, 0.0001));
    });

    testWidgets('light and dark themes switch token-driven colors',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedButton(
            label: 'Theme switch',
            variant: SeedButtonVariant.neutralSolid,
            onPressed: () {},
          ),
        ),
      );
      expect(
        tester
            .widget<SeedPressSurface>(find.byType(SeedPressSurface))
            .backgroundColor,
        SeedColors.light.bgNeutralSolid,
      );
      await tester.pumpWidget(
        _host(
          SeedButton(
            key: const ValueKey<String>('dark'),
            label: 'Theme switch',
            variant: SeedButtonVariant.neutralSolid,
            onPressed: () {},
          ),
          theme: SeedTheme.dark(),
        ),
      );
      await tester.pumpAndSettle();
      final SeedPressSurface darkSurface =
          tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
      expect(darkSurface.backgroundColor, SeedColors.dark.bgNeutralSolid);
      expect(darkSurface.pressedBackgroundColor,
          SeedColors.dark.bgNeutralSolidPressed);
      final Text darkLabel = tester.widget<Text>(find.text('Theme switch'));
      expect(darkLabel.style?.color, SeedColors.dark.fgOnNeutralSolid);
    });

    testWidgets(
        'supports custom child, fontWeight override, padding, and radius',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedButton(
            variant: SeedButtonVariant.ghost,
            fontWeight: FontWeight.w500,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            borderRadius: 20,
            onPressed: () {},
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.star),
                SizedBox(width: 4),
                Text('Custom')
              ],
            ),
          ),
        ),
      );
      final SeedPressSurface surface =
          tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
      expect(surface.padding,
          const EdgeInsets.symmetric(horizontal: 24, vertical: 12));
      expect(surface.borderRadius, BorderRadius.circular(20));
      expect(find.text('Custom'), findsOneWidget);
      final DefaultTextStyle defaultStyle = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
                of: find.text('Custom'),
                matching: find.byType(DefaultTextStyle))
            .first,
      );
      expect(defaultStyle.style.fontWeight, FontWeight.w500);
      expect(defaultStyle.style.color, SeedColors.light.fgNeutral);
    });
  });

  group('SeedCard', () {
    testWidgets('renders source-backed default surface when not tappable',
        (WidgetTester tester) async {
      await tester
          .pumpWidget(_host(const SeedCard(child: Text('Card content'))));
      expect(find.text('Card content'), findsOneWidget);
      expect(find.byType(SeedPressSurface), findsNothing);
      final Container container = tester.widget<Container>(
        find.descendant(
            of: find.byType(SeedCard), matching: find.byType(Container)),
      );
      final BoxDecoration decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, SeedColors.light.bgNeutralWeak);
      expect(decoration.borderRadius, BorderRadius.circular(16));
      expect(decoration.border, isNull);
      expect(container.foregroundDecoration, isNull);
      expect(container.padding, const EdgeInsets.all(16));
    });

    testWidgets('tappable card uses SeedPressSurface without ripple',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedCard(
            onTap: () => taps++,
            child: const Text('Tappable card'),
          ),
        ),
      );
      final SeedPressSurface surface =
          tester.widget<SeedPressSurface>(find.byType(SeedPressSurface));
      expect(surface.backgroundColor, SeedColors.light.bgNeutralWeak);
      expect(surface.pressedBackgroundColor,
          SeedColors.light.bgNeutralWeakPressed);
      expect(surface.borderRadius, BorderRadius.circular(16));
      expect(surface.border, isNull);
      expect(surface.scaleOnPress, isTrue);
      final InkWell inkWell = tester.widget<InkWell>(
        find.descendant(
            of: find.byType(SeedPressSurface), matching: find.byType(InkWell)),
      );
      expect(inkWell.splashFactory, same(NoSplash.splashFactory));
      await tester.tap(find.text('Tappable card'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('supports custom colors, radius, padding, and disabled state',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedCard(
            onTap: () => taps++,
            enabled: false,
            backgroundColor: const Color(0xFF101010),
            pressedBackgroundColor: const Color(0xFF202020),
            borderColor: const Color(0xFF303030),
            borderWidth: 2,
            borderRadius: BorderRadius.circular(24),
            padding: const EdgeInsets.all(8),
            margin: const EdgeInsets.all(12),
            width: 200,
            height: 100,
            child: const Text('Custom card'),
          ),
        ),
      );
      expect(find.byType(SeedPressSurface), findsNothing);
      final Container container = tester.widget<Container>(
        find.descendant(
            of: find.byType(SeedCard), matching: find.byType(Container)),
      );
      final BoxDecoration decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, const Color(0xFF101010));
      expect(decoration.borderRadius, BorderRadius.circular(24));
      final BoxDecoration foreground =
          container.foregroundDecoration! as BoxDecoration;
      expect((foreground.border! as Border).top.color, const Color(0xFF303030));
      expect((foreground.border! as Border).top.width, 2);
      expect(container.padding, const EdgeInsets.all(8));
      expect(
          tester.getSize(find.descendant(
              of: find.byType(SeedCard), matching: find.byType(Container))),
          const Size(200, 100));
      await tester.tap(find.text('Custom card'));
      await tester.pump();
      expect(taps, 0);
    });
  });

  group('showSeedBottomSheet', () {
    testWidgets(
        'opens with source-backed header, body, footer, and resolves result',
        (WidgetTester tester) async {
      final GlobalKey<_SheetHostState> key = GlobalKey<_SheetHostState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          home: _SheetHost(key: key),
        ),
      );
      await tester.tap(find.text('Open sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Sheet title'), findsOneWidget);
      expect(find.text('Sheet description'), findsOneWidget);
      expect(find.text('Sheet body'), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);

      final Text title = tester.widget<Text>(find.text('Sheet title'));
      expect(title.style?.fontSize, 22);
      expect(title.style?.height, closeTo(30 / 22, 0.000001));
      expect(title.style?.fontWeight, FontWeight.w700);
      expect(title.style?.color, SeedColors.light.fgNeutral);
      expect(title.textAlign, TextAlign.start);
      final Text description =
          tester.widget<Text>(find.text('Sheet description'));
      expect(description.style?.fontSize, 16);
      expect(description.style?.color, SeedColors.light.fgNeutralMuted);

      final Material? sheet = _sheetMaterial(tester, find.text('Sheet title'));
      expect(sheet, isNotNull);
      expect(sheet!.color, SeedColors.light.bgLayerFloating);
      final RoundedRectangleBorder shape =
          sheet.shape! as RoundedRectangleBorder;
      expect(
          shape.borderRadius, BorderRadius.vertical(top: Radius.circular(24)));
      expect(tester.getSize(find.byWidget(sheet)).width, 480);
      expect(find.text('Open sheet'), findsOneWidget);

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(find.text('Sheet title'), findsNothing);
      expect(await key.currentState!.result, 'confirmed');
    });

    testWidgets('closes with close button and barrier tap',
        (WidgetTester tester) async {
      final GlobalKey<_SheetHostState> key = GlobalKey<_SheetHostState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          home: _SheetHost(key: key, showHandle: true),
        ),
      );
      await tester.tap(find.text('Open sheet'));
      await tester.pumpAndSettle();
      expect(find.text('Sheet title'), findsOneWidget);

      Finder handleBar(Color color) => find.byWidgetPredicate(
            (Widget widget) =>
                widget is AnimatedContainer &&
                widget.decoration is BoxDecoration &&
                (widget.decoration! as BoxDecoration).color == color,
          );
      final Finder handleFinder = handleBar(SeedColors.light.palette.gray400);
      expect(handleFinder, findsOneWidget);
      expect(tester.getSize(handleFinder), const Size(36, 4));

      final TestGesture handleGesture =
          await tester.startGesture(tester.getCenter(handleFinder));
      await tester.pump();
      expect(handleBar(SeedColors.light.palette.gray500), findsOneWidget);
      await handleGesture.cancel();
      await tester.pumpAndSettle();
      expect(handleFinder, findsOneWidget);

      final Finder closeSurfaceFinder = find
          .ancestor(
            of: find.byIcon(Icons.close),
            matching: find.byType(SeedPressSurface),
          )
          .first;
      final SeedPressSurface closeSurface =
          tester.widget<SeedPressSurface>(closeSurfaceFinder);
      expect(closeSurface.pressedScale, closeTo(26 / 28, 0.000001));
      final Finder closeCircleFinder = find.descendant(
        of: closeSurfaceFinder,
        matching: find.byWidgetPredicate(
          (Widget widget) =>
              widget is AnimatedContainer &&
              widget.decoration is BoxDecoration &&
              (widget.decoration! as BoxDecoration).shape == BoxShape.circle,
        ),
      );
      expect(
        (tester.widget<AnimatedContainer>(closeCircleFinder).decoration!
                as BoxDecoration)
            .color,
        SeedColors.light.bgNeutralWeak,
      );
      final TestGesture closeGesture =
          await tester.startGesture(tester.getCenter(find.byIcon(Icons.close)));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(
        (tester.widget<AnimatedContainer>(closeCircleFinder).decoration!
                as BoxDecoration)
            .color,
        SeedColors.light.bgNeutralWeakPressed,
      );
      await closeGesture.cancel();
      await tester.pumpAndSettle();
      expect(find.text('Sheet title'), findsOneWidget);
      expect(
        (tester.widget<AnimatedContainer>(closeCircleFinder).decoration!
                as BoxDecoration)
            .color,
        SeedColors.light.bgNeutralWeak,
      );

      final InkWell closeInkWell = tester.widget<InkWell>(
        find
            .ancestor(
                of: find.byIcon(Icons.close), matching: find.byType(InkWell))
            .first,
      );
      expect(closeInkWell.splashFactory, same(NoSplash.splashFactory));
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('Sheet title'), findsNothing);
      expect(await key.currentState!.result, isNull);

      await tester.tap(find.text('Open sheet'));
      await tester.pumpAndSettle();
      expect(find.text('Sheet title'), findsOneWidget);
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.text('Sheet title'), findsNothing);
    });

    testWidgets(
        'supports center alignment, builder body, and hidden close button',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.dark(),
          home: const _SheetHost(
            headerAlign: SeedBottomSheetHeaderAlign.center,
            showCloseButton: false,
            useBuilder: true,
          ),
        ),
      );
      await tester.tap(find.text('Open sheet'));
      await tester.pumpAndSettle();
      final Text title = tester.widget<Text>(find.text('Sheet title'));
      expect(title.textAlign, TextAlign.center);
      final Padding titlePadding = tester.widget<Padding>(
        find
            .ancestor(
                of: find.text('Sheet title'), matching: find.byType(Padding))
            .first,
      );
      expect(titlePadding.padding, const EdgeInsets.only(left: 16, right: 16));
      expect(find.text('Built body'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byIcon(Icons.close), findsNothing);
      final Material? sheet = _sheetMaterial(tester, find.text('Sheet title'));
      expect(sheet!.color, SeedColors.dark.bgLayerFloating);
      final Text description =
          tester.widget<Text>(find.text('Sheet description'));
      expect(description.textAlign, TextAlign.center);
      expect(description.style?.color, SeedColors.dark.fgNeutralMuted);
      final Text body = tester.widget<Text>(find.text('Built body'));
      expect(body.data, 'Built body');
    });

    testWidgets('honors isDismissible false', (WidgetTester tester) async {
      final GlobalKey<_SheetHostState> key = GlobalKey<_SheetHostState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: SeedTheme.light(),
          home: _SheetHost(key: key, isDismissible: false, enableDrag: false),
        ),
      );
      await tester.tap(find.text('Open sheet'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.text('Sheet title'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('Sheet title'), findsNothing);
    });

    testWidgets('does not overflow on tight height with large keyboard inset',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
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
          home: _SheetHost(key: GlobalKey<_SheetHostState>(), showHandle: true),
        ),
      );
      await tester.tap(find.text('Open sheet'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Sheet title'), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);
      final Material? sheet = _sheetMaterial(tester, find.text('Sheet title'));
      expect(sheet, isNotNull);
      expect(
          tester.getSize(find.byWidget(sheet!)).height, lessThanOrEqualTo(100));
    });

    testWidgets('scrolls long body while keeping header and footer fixed',
        (WidgetTester tester) async {
      late BuildContext captured;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (BuildContext context) {
              captured = context;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      showSeedBottomSheet<void>(
        context: captured,
        title: 'Long sheet',
        description: 'Scrollable body',
        body: Column(
          children: List<Widget>.generate(
            40,
            (int index) => Text('Row ${index + 1}'),
          ),
        ),
        footer: const Text('Sheet footer'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Long sheet'), findsOneWidget);
      final Finder scrollView = find.byType(SingleChildScrollView);
      expect(scrollView, findsOneWidget);
      final double headerBefore = tester.getTopLeft(find.text('Long sheet')).dy;
      final double footerBefore =
          tester.getTopLeft(find.text('Sheet footer')).dy;
      final double firstRowBefore = tester.getTopLeft(find.text('Row 1')).dy;
      await tester.drag(scrollView, const Offset(0, -200));
      await tester.pump();
      expect(tester.getTopLeft(find.text('Long sheet')).dy, headerBefore);
      expect(tester.getTopLeft(find.text('Sheet footer')).dy, footerBefore);
      expect(
          tester.getTopLeft(find.text('Row 1')).dy, lessThan(firstRowBefore));
    });
  });
}
