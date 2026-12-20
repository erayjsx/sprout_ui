import 'dart:async';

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

class _PendingImageProvider extends ImageProvider<_PendingImageProvider> {
  const _PendingImageProvider();

  @override
  Future<_PendingImageProvider> obtainKey(ImageConfiguration configuration) {
    return Future<_PendingImageProvider>.value(this);
  }

  @override
  ImageStreamCompleter loadImage(
    _PendingImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return OneFrameImageStreamCompleter(Completer<ImageInfo>().future);
  }
}

Color _borderColor(BoxBorder? border) {
  return (border! as Border).top.color;
}

Color? _pressTargetColor(SeedPressSurface surface, WidgetTester tester) {
  final AnimatedContainer container = tester.widget<AnimatedContainer>(
    find.descendant(
      of: find.byWidget(surface),
      matching: find.byType(AnimatedContainer),
    ),
  );
  return (container.decoration! as BoxDecoration).color;
}

SeedPressSurface _surfaceWithLabel(WidgetTester tester, String label) {
  return tester
      .widgetList<SeedPressSurface>(find.byType(SeedPressSurface))
      .firstWhere((SeedPressSurface surface) => surface.semanticLabel == label);
}

Semantics _semanticsWithLabel(WidgetTester tester, String label) {
  return tester
      .widgetList<Semantics>(find.byType(Semantics))
      .firstWhere((Semantics semantics) => semantics.properties.label == label);
}

dynamic _dropzoneBorderPainter(WidgetTester tester) {
  final Iterable<CustomPaint> paints = tester.widgetList<CustomPaint>(
    find.descendant(
      of: find.byType(SeedAttachmentInputDropzone),
      matching: find.byType(CustomPaint),
    ),
  );
  return paints
      .firstWhere(
        (CustomPaint paint) =>
            paint.foregroundPainter != null &&
            paint.foregroundPainter.runtimeType
                .toString()
                .contains('DropzoneBorderPainter'),
      )
      .foregroundPainter;
}

dynamic _itemBorderPainter(WidgetTester tester) {
  final Iterable<CustomPaint> paints = tester.widgetList<CustomPaint>(
    find.descendant(
      of: find.byType(SeedAttachmentInputItem),
      matching: find.byType(CustomPaint),
    ),
  );
  return paints
      .firstWhere(
        (CustomPaint paint) =>
            paint.foregroundPainter != null &&
            paint.foregroundPainter.runtimeType
                .toString()
                .contains('ItemBorderPainter'),
      )
      .foregroundPainter;
}

void main() {
  test('exposes public enums', () {
    expect(SeedAttachmentInputVariant.values, <SeedAttachmentInputVariant>[
      SeedAttachmentInputVariant.file,
      SeedAttachmentInputVariant.image,
    ]);
    expect(SeedAttachmentInputStatus.values, <SeedAttachmentInputStatus>[
      SeedAttachmentInputStatus.pending,
      SeedAttachmentInputStatus.uploading,
      SeedAttachmentInputStatus.success,
      SeedAttachmentInputStatus.error,
    ]);
  });

  group('SeedAttachmentInputTrigger', () {
    testWidgets('renders source defaults, icon, count and border',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputTrigger(
            count: 0,
            maxCount: 3,
            onPressed: () {},
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(tester.getSize(find.byType(SeedAttachmentInputTrigger)),
          const Size(80, 80));
      final SeedPressSurface surface =
          _surfaceWithLabel(tester, '\uD30C\uC77C \uC120\uD0DD');
      expect(surface.enabled, isTrue);
      expect(surface.backgroundColor, colors.bgTransparent);
      expect(surface.pressedBackgroundColor, colors.bgTransparentPressed);
      expect(surface.borderRadius, BorderRadius.circular(12));
      expect(_borderColor(surface.border), colors.strokeNeutralWeak);
      expect((surface.border! as Border).top.width, 1);
      expect(surface.padding, EdgeInsets.zero);
      expect(surface.minWidth, 80);
      expect(surface.minHeight, 80);
      expect(surface.isButton, isTrue);
      expect(surface.focusNode, isNull);
      expect(find.byIcon(Icons.attach_file), findsOneWidget);
      expect(
          tester.getSize(find.byIcon(Icons.attach_file)), const Size(24, 24));
      final IconTheme iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.attach_file),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(iconTheme.data.color, colors.fgNeutralSubtle);
      expect(iconTheme.data.size, 24);
      final Text count = tester.widget<Text>(find.text('0'));
      final Text max = tester.widget<Text>(find.text('/3'));
      expect(count.style?.fontSize, 12);
      expect(count.style?.height, closeTo(16 / 12, 0.000001));
      expect(count.style?.fontWeight, FontWeight.w400);
      expect(count.style?.color, colors.fgNeutralSubtle);
      expect(max.style?.color, colors.fgNeutralSubtle);
      expect(find.text('/3'), findsOneWidget);
    });

    testWidgets('uses neutral count color when files exist',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputTrigger(
            count: 2,
            maxCount: 5,
            onPressed: () {},
          ),
        ),
      );
      expect(tester.widget<Text>(find.text('2')).style?.color,
          SeedColors.light.fgNeutral);
      expect(tester.widget<Text>(find.text('/5')).style?.color,
          SeedColors.light.fgNeutralSubtle);
    });

    testWidgets('handles variant icons and custom icon slots',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputTrigger(
            variant: SeedAttachmentInputVariant.image,
            onPressed: () {},
          ),
        ),
      );
      expect(find.byIcon(Icons.camera_alt), findsOneWidget);
      expect(find.byIcon(Icons.attach_file), findsNothing);

      const ValueKey<String> customIconKey = ValueKey<String>('custom-icon');
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputTrigger(
            variant: SeedAttachmentInputVariant.image,
            imageIcon: const Icon(Icons.photo, key: customIconKey),
            onPressed: () {},
          ),
        ),
      );
      expect(find.byKey(customIconKey), findsOneWidget);

      await tester.pumpWidget(
        _host(
          SeedAttachmentInputTrigger(
            icon: const Icon(Icons.attach_file, key: customIconKey),
            onPressed: () {},
          ),
        ),
      );
      expect(find.byKey(customIconKey), findsOneWidget);
    });

    testWidgets('supports tap, pressed background and semantics',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputTrigger(
            onPressed: () => taps++,
            semanticLabel: 'Add file',
          ),
        ),
      );
      final SeedPressSurface surface = _surfaceWithLabel(tester, 'Add file');
      final Semantics semantics = _semanticsWithLabel(tester, 'Add file');
      expect(semantics.properties.button, isTrue);
      expect(semantics.properties.enabled, isTrue);
      expect(semantics.properties.label, 'Add file');
      expect(
          _pressTargetColor(surface, tester), SeedColors.light.bgTransparent);
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byWidget(surface)),
      );
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_pressTargetColor(surface, tester),
          SeedColors.light.bgTransparentPressed);
      await gesture.up();
      await tester.pump();
      expect(taps, 1);
      expect(
          _pressTargetColor(surface, tester), SeedColors.light.bgTransparent);
    });

    testWidgets('disabled and max-reached states block interactions',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputTrigger(
            enabled: false,
            count: 1,
            maxCount: 3,
            onPressed: () => taps++,
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      final SeedPressSurface surface =
          _surfaceWithLabel(tester, '\uD30C\uC77C \uC120\uD0DD');
      expect(surface.enabled, isFalse);
      expect(surface.onTap, isNull);
      expect(surface.cursor, SystemMouseCursors.forbidden);
      expect(
          tester.widget<Text>(find.text('1')).style?.color, colors.fgDisabled);
      expect(
          tester.widget<Text>(find.text('/3')).style?.color, colors.fgDisabled);
      final IconTheme iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.attach_file),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(iconTheme.data.color, colors.fgDisabled);
      await tester.tap(find.byWidget(surface), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);

      await tester.pumpWidget(
        _host(
          SeedAttachmentInputTrigger(
            count: 3,
            maxCount: 3,
            onPressed: () => taps++,
          ),
        ),
      );
      final SeedPressSurface maxSurface =
          _surfaceWithLabel(tester, '\uD30C\uC77C \uC120\uD0DD');
      expect(maxSurface.enabled, isFalse);
      expect(maxSurface.onTap, isNull);
      expect(
          tester.widget<Text>(find.text('3')).style?.color, colors.fgDisabled);
      await tester.tap(find.byWidget(maxSurface), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);

      await tester.pumpWidget(
        _host(
          SeedAttachmentInputTrigger(
            count: 3,
            maxCount: 3,
            showCount: false,
            onPressed: () {},
          ),
        ),
      );
      expect(find.byType(Text), findsNothing);
    });

    testWidgets('loading shows progress circle and blocks taps',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputTrigger(
            loading: true,
            onPressed: () => taps++,
          ),
        ),
      );
      expect(find.byType(SeedProgressCircle), findsOneWidget);
      final SeedProgressCircle progress =
          tester.widget<SeedProgressCircle>(find.byType(SeedProgressCircle));
      expect(progress.size, SeedProgressCircleSize.size24);
      expect(progress.tone, SeedProgressCircleTone.neutral);
      expect(find.byIcon(Icons.attach_file), findsNothing);
      final SeedPressSurface surface =
          _surfaceWithLabel(tester, '\uD30C\uC77C \uC120\uD0DD');
      expect(surface.enabled, isFalse);
      expect(surface.onTap, isNull);
      await tester.tap(find.byWidget(surface), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('supports focus ring and dark theme tokens',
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
          SeedAttachmentInputTrigger(
            focusNode: focusNode,
            onPressed: () {},
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedColors colors = SeedColors.dark;
      final SeedPressSurface surface =
          _surfaceWithLabel(tester, '\uD30C\uC77C \uC120\uD0DD');
      expect(surface.focusNode, same(focusNode));
      expect(_borderColor(surface.border), colors.strokeNeutralWeak);
      expect(surface.backgroundColor, colors.bgTransparent);
      expect(surface.pressedBackgroundColor, colors.bgTransparentPressed);
      final IconTheme iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.attach_file),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(iconTheme.data.color, colors.fgNeutralSubtle);
      expect(tester.widget<Text>(find.text('0')).style?.color,
          colors.fgNeutralSubtle);
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);
      final bool hasFocusRing = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.byWidget(surface),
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
    });

    testWidgets('rejects negative counts', (WidgetTester tester) async {
      expect(
        () => SeedAttachmentInputTrigger(count: -1),
        throwsAssertionError,
      );
      expect(
        () => SeedAttachmentInputTrigger(maxCount: -1),
        throwsAssertionError,
      );
    });
  });

  group('SeedAttachmentInputDropzone', () {
    testWidgets('renders default action, label and dashed source metrics',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputDropzone(
            label: 'Drop here',
            actionLabel: 'Choose',
            onTap: () => taps++,
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(
          tester.getSize(find.byType(SeedAttachmentInputDropzone)).height, 120);
      final dynamic painter = _dropzoneBorderPainter(tester);
      expect(painter.color, colors.palette.gray500);
      expect(painter.dashed, isTrue);
      expect(painter.radius, 12);
      final Text label = tester.widget<Text>(find.text('Drop here'));
      expect(label.textAlign, TextAlign.center);
      expect(label.style?.fontSize, 14);
      expect(label.style?.height, 1);
      expect(label.style?.fontWeight, FontWeight.w500);
      expect(label.style?.color, colors.fgNeutralSubtle);
      final SeedButton action =
          tester.widget<SeedButton>(find.byType(SeedButton));
      expect(action.label, 'Choose');
      expect(action.variant, SeedButtonVariant.neutralWeak);
      expect(action.size, SeedButtonSize.small);
      expect(action.onPressed, isNotNull);
      await tester.tap(find.byType(SeedButton));
      await tester.pump();
      expect(taps, 1);
      final bool hasHorizontalPadding = tester
          .widgetList<Padding>(
            find.descendant(
              of: find.byType(SeedAttachmentInputDropzone),
              matching: find.byType(Padding),
            ),
          )
          .any((Padding padding) =>
              padding.padding == const EdgeInsets.symmetric(horizontal: 16));
      expect(hasHorizontalPadding, isTrue);
    });

    testWidgets('draggingOver switches to solid neutral-solid border',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedAttachmentInputDropzone()),
      );
      dynamic painter = _dropzoneBorderPainter(tester);
      expect(painter.color, SeedColors.light.palette.gray500);
      expect(painter.dashed, isTrue);
      await tester.pumpWidget(
        _host(const SeedAttachmentInputDropzone(draggingOver: true)),
      );
      await tester.pumpAndSettle();
      painter = _dropzoneBorderPainter(tester);
      expect(painter.color, SeedColors.light.strokeNeutralSolid);
      expect(painter.dashed, isFalse);
    });

    testWidgets('disabled state blocks action and uses disabled label color',
        (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputDropzone(
            label: 'Disabled dropzone',
            actionLabel: 'Choose',
            enabled: false,
            onTap: () => taps++,
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(tester.widget<Text>(find.text('Disabled dropzone')).style?.color,
          colors.fgDisabled);
      final SeedButton action =
          tester.widget<SeedButton>(find.byType(SeedButton));
      expect(action.enabled, isFalse);
      expect(action.onPressed, isNull);
      final bool hasForbiddenCursor = tester
          .widgetList<MouseRegion>(
            find.descendant(
              of: find.byType(SeedAttachmentInputDropzone),
              matching: find.byType(MouseRegion),
            ),
          )
          .any((MouseRegion region) =>
              region.cursor == SystemMouseCursors.forbidden);
      expect(hasForbiddenCursor, isTrue);
      await tester.tap(find.byType(SeedButton), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('supports custom action, child and hidden slots',
        (WidgetTester tester) async {
      const ValueKey<String> actionKey = ValueKey<String>('custom-action');
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputDropzone(
            label: 'Drop here',
            action: const SizedBox(key: actionKey, width: 30, height: 12),
          ),
        ),
      );
      expect(find.byKey(actionKey), findsOneWidget);
      expect(find.byType(SeedButton), findsNothing);
      expect(find.text('Drop here'), findsOneWidget);

      const ValueKey<String> childKey = ValueKey<String>('custom-child');
      await tester.pumpWidget(
        _host(
          const SeedAttachmentInputDropzone(
            label: 'Ignored',
            child: SizedBox(key: childKey, width: 20, height: 20),
          ),
        ),
      );
      expect(find.byKey(childKey), findsOneWidget);
      expect(find.text('Ignored'), findsNothing);
      expect(find.byType(SeedButton), findsNothing);

      await tester.pumpWidget(
        _host(
          const SeedAttachmentInputDropzone(
            label: null,
            actionLabel: null,
          ),
        ),
      );
      expect(find.byType(SeedButton), findsNothing);
      expect(find.byType(Text), findsNothing);

      await tester.pumpWidget(
        _host(
          SeedAttachmentInputDropzone(
            label: null,
            actionLabel: 'Pick',
            actionIcon: const Icon(Icons.add),
            semanticLabel: 'Upload zone',
            onTap: () {},
          ),
        ),
      );
      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.byType(SeedButton), findsOneWidget);
      expect(
        _semanticsWithLabel(tester, 'Upload zone').properties.label,
        'Upload zone',
      );
    });

    testWidgets('uses dark theme colors', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedAttachmentInputDropzone(label: 'Drop here'),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedColors colors = SeedColors.dark;
      final dynamic painter = _dropzoneBorderPainter(tester);
      expect(painter.color, colors.palette.gray500);
      expect(tester.widget<Text>(find.text('Drop here')).style?.color,
          colors.fgNeutralSubtle);
    });

    testWidgets('validates height', (WidgetTester tester) async {
      expect(
        () => SeedAttachmentInputDropzone(height: 0),
        throwsAssertionError,
      );
    });
  });

  group('SeedAttachmentInputItem file', () {
    testWidgets('renders source file layout, styles and slots',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            name: 'document.pdf',
            meta: '12 KB',
            onRemove: () {},
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(tester.getSize(find.byType(SeedAttachmentInputItem)),
          const Size(160, 80));
      final dynamic painter = _itemBorderPainter(tester);
      expect(painter.color, colors.strokeNeutralWeak);
      expect(painter.radius, 12);
      expect(painter.cutout, isTrue);
      final Finder thumbnailFinder = find.byWidgetPredicate(
        (Widget widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).color == colors.bgNeutralWeak,
      );
      final Container thumbnail = tester.widget<Container>(thumbnailFinder);
      expect(tester.getSize(find.byWidget(thumbnail)), const Size(48, 48));
      final BoxDecoration decoration = thumbnail.decoration! as BoxDecoration;
      expect(decoration.color, colors.bgNeutralWeak);
      expect(decoration.borderRadius, BorderRadius.circular(8));
      expect(find.byIcon(Icons.attach_file), findsOneWidget);
      expect(
          tester.getSize(find.byIcon(Icons.attach_file)), const Size(24, 24));
      final IconTheme iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.attach_file),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(iconTheme.data.color, colors.fgNeutralSubtle);
      expect(iconTheme.data.size, 24);
      final Text name = tester.widget<Text>(find.text('document.pdf'));
      expect(name.maxLines, 2);
      expect(name.style?.fontSize, 12);
      expect(name.style?.height, closeTo(16 / 12, 0.000001));
      expect(name.style?.fontWeight, FontWeight.w500);
      expect(name.style?.color, colors.fgNeutral);
      final Text meta = tester.widget<Text>(find.text('12 KB'));
      expect(meta.maxLines, 1);
      expect(meta.style?.fontSize, 11);
      expect(meta.style?.height, closeTo(15 / 11, 0.000001));
      expect(meta.style?.fontWeight, FontWeight.w400);
      expect(meta.style?.color, colors.fgNeutralSubtle);
      final Row row = tester.widget<Row>(
        find
            .descendant(
              of: find.byType(SeedAttachmentInputItem),
              matching: find.byType(Row),
            )
            .first,
      );
      expect(row.spacing, 10);
      expect(row.crossAxisAlignment, CrossAxisAlignment.center);
      final bool hasPadding = tester
          .widgetList<Padding>(
            find.descendant(
              of: find.byType(SeedAttachmentInputItem),
              matching: find.byType(Padding),
            ),
          )
          .any((Padding padding) =>
              padding.padding == const EdgeInsets.symmetric(horizontal: 16));
      expect(hasPadding, isTrue);
    });

    testWidgets('remove button exposes source metrics, position and feedback',
        (WidgetTester tester) async {
      int removes = 0;
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            name: 'document.pdf',
            onRemove: () => removes++,
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      final SeedPressSurface surface =
          _surfaceWithLabel(tester, '\uD30C\uC77C \uC81C\uAC70');
      expect(surface.enabled, isTrue);
      expect(surface.minWidth, 20);
      expect(surface.minHeight, 20);
      expect(surface.padding, EdgeInsets.zero);
      expect(surface.borderRadius, BorderRadius.circular(9999));
      expect(_borderColor(surface.border), colors.strokeNeutralWeak);
      expect(surface.backgroundColor, colors.bgLayerDefault);
      expect(surface.pressedBackgroundColor, colors.bgLayerDefaultPressed);
      expect(surface.isButton, isTrue);
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(tester.getSize(find.byIcon(Icons.close)), const Size(10, 10));
      final IconTheme iconTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.close),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(iconTheme.data.color, colors.fgNeutral);
      expect(iconTheme.data.size, 10);
      final Offset itemTopLeft =
          tester.getTopLeft(find.byType(SeedAttachmentInputItem));
      final Offset removeTopLeft = tester.getTopLeft(find.byWidget(surface));
      expect(removeTopLeft - itemTopLeft, const Offset(144, -4));
      final Semantics semantics =
          _semanticsWithLabel(tester, '\uD30C\uC77C \uC81C\uAC70');
      expect(semantics.properties.button, isTrue);
      expect(semantics.properties.label, '\uD30C\uC77C \uC81C\uAC70');
      expect(_pressTargetColor(surface, tester), colors.bgLayerDefault);
      final TestGesture gesture =
          await tester.startGesture(tester.getCenter(find.byWidget(surface)));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump();
      expect(_pressTargetColor(surface, tester), colors.bgLayerDefaultPressed);
      await gesture.up();
      await tester.pump();
      expect(removes, 1);
      expect(_pressTargetColor(surface, tester), colors.bgLayerDefault);
    });

    testWidgets('readOnly, disabled and dragging states match source colors',
        (WidgetTester tester) async {
      int removes = 0;
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            name: 'document.pdf',
            meta: '12 KB',
            readOnly: true,
            onRemove: () => removes++,
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(tester.widget<Text>(find.text('document.pdf')).style?.color,
          colors.fgDisabled);
      expect(tester.widget<Text>(find.text('12 KB')).style?.color,
          colors.fgDisabled);
      final IconTheme thumbnailTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.attach_file),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(thumbnailTheme.data.color, colors.fgDisabled);
      final SeedPressSurface removeSurface =
          _surfaceWithLabel(tester, '\uD30C\uC77C \uC81C\uAC70');
      expect(removeSurface.enabled, isFalse);
      expect(removeSurface.onTap, isNull);
      final IconTheme removeTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.close),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(removeTheme.data.color, colors.fgDisabled);
      await tester.tap(find.byWidget(removeSurface), warnIfMissed: false);
      await tester.pump();
      expect(removes, 0);

      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            name: 'document.pdf',
            enabled: false,
            onRemove: () => removes++,
          ),
        ),
      );
      expect(tester.widget<Text>(find.text('document.pdf')).style?.color,
          colors.fgDisabled);

      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            name: 'document.pdf',
            meta: '12 KB',
            dragging: true,
            onRemove: () => removes++,
          ),
        ),
      );
      expect(find.byIcon(Icons.close), findsNothing);
      expect(tester.widget<Text>(find.text('document.pdf')).style?.color,
          colors.fgDisabled);
      expect(tester.widget<Text>(find.text('12 KB')).style?.color,
          colors.fgDisabled);
      expect(_itemBorderPainter(tester).cutout, isFalse);
      final AnimatedScale scale = tester.widget<AnimatedScale>(
        find
            .descendant(
              of: find.byType(SeedAttachmentInputItem),
              matching: find.byType(AnimatedScale),
            )
            .first,
      );
      expect(scale.scale,
          closeTo(SeedMotion.scaleForSize(const Size(160, 80)), 0.000001));
      expect(scale.duration, SeedMotion.pressDown);
    });

    testWidgets('dragging respects reduced motion',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            name: 'document.pdf',
            dragging: true,
          ),
          disableAnimations: true,
        ),
      );
      final AnimatedScale scale = tester.widget<AnimatedScale>(
        find
            .descendant(
              of: find.byType(SeedAttachmentInputItem),
              matching: find.byType(AnimatedScale),
            )
            .first,
      );
      expect(scale.scale, 1);
      expect(scale.duration, Duration.zero);
    });

    testWidgets('uploading status shows progress and hides file content',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            name: 'document.pdf',
            meta: '12 KB',
            status: SeedAttachmentInputStatus.uploading,
            progress: 40,
            onRemove: () {},
          ),
        ),
      );
      expect(find.text('document.pdf'), findsNothing);
      expect(find.byIcon(Icons.attach_file), findsNothing);
      final SeedProgressCircle progress =
          tester.widget<SeedProgressCircle>(find.byType(SeedProgressCircle));
      expect(progress.size, SeedProgressCircleSize.size24);
      expect(progress.tone, SeedProgressCircleTone.neutral);
      expect(progress.value, 40);
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is ColoredBox &&
              widget.color == SeedColors.light.bgOverlay,
        ),
        findsNothing,
      );
      expect(find.byIcon(Icons.close), findsOneWidget);

      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            name: 'document.pdf',
            loading: true,
          ),
        ),
      );
      expect(find.byType(SeedProgressCircle), findsOneWidget);
      expect(find.text('document.pdf'), findsNothing);

      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            name: 'document.pdf',
            status: SeedAttachmentInputStatus.pending,
          ),
        ),
      );
      expect(find.text('document.pdf'), findsOneWidget);
      expect(find.byType(SeedProgressCircle), findsNothing);
    });

    testWidgets('error status shows retry action and invokes callback',
        (WidgetTester tester) async {
      int retries = 0;
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            name: 'document.pdf',
            meta: '12 KB',
            status: SeedAttachmentInputStatus.error,
            onRetry: () => retries++,
            onRemove: () {},
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(find.text('document.pdf'), findsNothing);
      expect(find.text('12 KB'), findsNothing);
      final Text retryLabel =
          tester.widget<Text>(find.text('\uC7AC\uC2DC\uB3C4'));
      expect(retryLabel.style?.fontSize, 12);
      expect(retryLabel.style?.height, closeTo(16 / 12, 0.000001));
      expect(retryLabel.style?.fontWeight, FontWeight.w500);
      expect(retryLabel.style?.color, colors.fgNeutralSubtle);
      expect(find.byIcon(Icons.refresh), findsOneWidget);
      expect(tester.getSize(find.byIcon(Icons.refresh)), const Size(24, 24));
      final IconTheme retryTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.refresh),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(retryTheme.data.color, colors.fgNeutralSubtle);
      expect(retryTheme.data.size, 24);
      final SeedPressSurface retrySurface =
          _surfaceWithLabel(tester, '\uC7AC\uC2DC\uB3C4');
      expect(retrySurface.isButton, isTrue);
      expect(retrySurface.enabled, isTrue);
      await tester.tap(find.byWidget(retrySurface));
      await tester.pump();
      expect(retries, 1);

      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            name: 'document.pdf',
            status: SeedAttachmentInputStatus.error,
            readOnly: true,
            retryLabel: 'Try again',
            retryIcon: const Icon(Icons.autorenew),
            retrySemanticLabel: 'Retry upload',
            onRetry: () => retries++,
          ),
        ),
      );
      expect(find.text('Try again'), findsOneWidget);
      expect(find.byIcon(Icons.autorenew), findsOneWidget);
      expect(tester.widget<Text>(find.text('Try again')).style?.color,
          colors.fgDisabled);
      final SeedPressSurface disabledRetry =
          _surfaceWithLabel(tester, 'Retry upload');
      expect(disabledRetry.enabled, isFalse);
      expect(disabledRetry.onTap, isNull);
      await tester.tap(find.byWidget(disabledRetry), warnIfMissed: false);
      await tester.pump();
      expect(retries, 1);

      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            name: 'document.pdf',
            status: SeedAttachmentInputStatus.error,
          ),
        ),
      );
      expect(tester.widget<Text>(find.text('\uC7AC\uC2DC\uB3C4')).style?.color,
          colors.fgDisabled);
      final SeedPressSurface retryWithoutCallback =
          _surfaceWithLabel(tester, '\uC7AC\uC2DC\uB3C4');
      expect(retryWithoutCallback.enabled, isFalse);
      expect(retryWithoutCallback.onTap, isNull);
      expect(tester.getSize(find.byWidget(retryWithoutCallback)),
          const Size(160, 80));
    });

    testWidgets('supports custom slots and validates conflicting slots',
        (WidgetTester tester) async {
      const ValueKey<String> thumbnailKey = ValueKey<String>('thumb');
      const ValueKey<String> nameKey = ValueKey<String>('name');
      const ValueKey<String> metaKey = ValueKey<String>('meta');
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            thumbnail: const SizedBox(key: thumbnailKey, width: 48, height: 48),
            nameWidget: const SizedBox(key: nameKey, width: 40, height: 16),
            metaWidget: const SizedBox(key: metaKey, width: 40, height: 12),
            thumbnailIcon: const Icon(Icons.add),
            onRemove: () {},
          ),
        ),
      );
      expect(find.byKey(thumbnailKey), findsOneWidget);
      expect(tester.getSize(find.byKey(thumbnailKey)), const Size(48, 48));
      expect(find.byKey(nameKey), findsOneWidget);
      expect(find.byKey(metaKey), findsOneWidget);
      expect(find.byIcon(Icons.attach_file), findsNothing);

      const ValueKey<String> overlayKey = ValueKey<String>('overlay');
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            name: 'document.pdf',
            statusOverlay: const SizedBox(
              key: overlayKey,
              width: 20,
              height: 20,
            ),
          ),
        ),
      );
      expect(find.byKey(overlayKey), findsOneWidget);
      expect(find.text('document.pdf'), findsNothing);

      expect(
        () => SeedAttachmentInputItem(
          name: 'a',
          nameWidget: const SizedBox(),
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedAttachmentInputItem(
          meta: 'a',
          metaWidget: const SizedBox(),
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedAttachmentInputItem(
          image: const SizedBox(),
          imageProvider: const _PendingImageProvider(),
        ),
        throwsAssertionError,
      );
    });

    testWidgets('uses dark theme tokens', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            name: 'document.pdf',
            meta: '12 KB',
            onRemove: () {},
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedColors colors = SeedColors.dark;
      expect(_itemBorderPainter(tester).color, colors.strokeNeutralWeak);
      expect(tester.widget<Text>(find.text('document.pdf')).style?.color,
          colors.fgNeutral);
      expect(tester.widget<Text>(find.text('12 KB')).style?.color,
          colors.fgNeutralSubtle);
      final Finder thumbnailFinder = find.byWidgetPredicate(
        (Widget widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).color == colors.bgNeutralWeak,
      );
      final Container thumbnail = tester.widget<Container>(thumbnailFinder);
      expect(
          (thumbnail.decoration! as BoxDecoration).color, colors.bgNeutralWeak);
      final SeedPressSurface removeSurface =
          _surfaceWithLabel(tester, '\uD30C\uC77C \uC81C\uAC70');
      expect(removeSurface.backgroundColor, colors.bgLayerDefault);
      expect(
          removeSurface.pressedBackgroundColor, colors.bgLayerDefaultPressed);
      expect(_borderColor(removeSurface.border), colors.strokeNeutralWeak);
    });
  });

  group('SeedAttachmentInputItem image', () {
    testWidgets('renders image layout, border and preview',
        (WidgetTester tester) async {
      const _PendingImageProvider provider = _PendingImageProvider();
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            variant: SeedAttachmentInputVariant.image,
            name: 'photo.png',
            meta: '2 MB',
            imageProvider: provider,
            imageSemanticLabel: 'Photo preview',
            onRemove: () {},
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(tester.getSize(find.byType(SeedAttachmentInputItem)),
          const Size(80, 80));
      expect(find.text('photo.png'), findsNothing);
      expect(find.text('2 MB'), findsNothing);
      expect(find.byIcon(Icons.attach_file), findsNothing);
      final dynamic painter = _itemBorderPainter(tester);
      expect(painter.color, colors.strokeNeutralSubtle);
      expect(painter.radius, 12);
      expect(painter.cutout, isTrue);
      final Image image = tester.widget<Image>(find.byType(Image));
      expect(image.image, same(provider));
      expect(image.fit, BoxFit.cover);
      expect(image.semanticLabel, 'Photo preview');
      expect(image.excludeFromSemantics, isFalse);
      expect(tester.getSize(find.byType(Image)), const Size(80, 80));
      final SeedPressSurface surface =
          _surfaceWithLabel(tester, '\uD30C\uC77C \uC81C\uAC70');
      final Offset itemTopLeft =
          tester.getTopLeft(find.byType(SeedAttachmentInputItem));
      expect(tester.getTopLeft(find.byWidget(surface)) - itemTopLeft,
          const Offset(64, -4));
    });

    testWidgets('supports custom image widget and fit fallback',
        (WidgetTester tester) async {
      const ValueKey<String> imageKey = ValueKey<String>('image-widget');
      await tester.pumpWidget(
        _host(
          const SeedAttachmentInputItem(
            variant: SeedAttachmentInputVariant.image,
            image: SizedBox(key: imageKey),
          ),
        ),
      );
      expect(find.byKey(imageKey), findsOneWidget);
      expect(tester.getSize(find.byKey(imageKey)), const Size(80, 80));
      expect(find.byType(Image), findsNothing);

      const ValueKey<String> thumbKey = ValueKey<String>('thumb-fallback');
      await tester.pumpWidget(
        _host(
          const SeedAttachmentInputItem(
            variant: SeedAttachmentInputVariant.image,
            thumbnail: SizedBox(key: thumbKey),
          ),
        ),
      );
      expect(find.byKey(thumbKey), findsOneWidget);
      expect(tester.getSize(find.byKey(thumbKey)), const Size(80, 80));

      await tester.pumpWidget(
        _host(
          const SeedAttachmentInputItem(
            variant: SeedAttachmentInputVariant.image,
            imageProvider: _PendingImageProvider(),
          ),
        ),
      );
      final Image image = tester.widget<Image>(find.byType(Image));
      expect(image.excludeFromSemantics, isTrue);
    });

    testWidgets('readOnly and dragging apply 0.5 opacity and hide remove',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedAttachmentInputItem(
            variant: SeedAttachmentInputVariant.image,
            readOnly: true,
            image: SizedBox(),
          ),
        ),
      );
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.5);
      expect(find.byIcon(Icons.close), findsOneWidget);

      await tester.pumpWidget(
        _host(
          const SeedAttachmentInputItem(
            variant: SeedAttachmentInputVariant.image,
            dragging: true,
            image: SizedBox(),
          ),
        ),
      );
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.5);
      expect(find.byIcon(Icons.close), findsNothing);
      expect(_itemBorderPainter(tester).cutout, isFalse);
      final AnimatedScale scale = tester.widget<AnimatedScale>(
        find
            .descendant(
              of: find.byType(SeedAttachmentInputItem),
              matching: find.byType(AnimatedScale),
            )
            .first,
      );
      expect(scale.scale,
          closeTo(SeedMotion.scaleForSize(const Size(80, 80)), 0.000001));

      await tester.pumpWidget(
        _host(
          const SeedAttachmentInputItem(
            variant: SeedAttachmentInputVariant.image,
            enabled: false,
            image: SizedBox(),
          ),
        ),
      );
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.5);
    });

    testWidgets('renders badge overlay with source styles and blur',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedAttachmentInputItem(
            variant: SeedAttachmentInputVariant.image,
            badge: '\uB300\uD45C\uC0AC\uC9C4',
            image: SizedBox(),
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      final Text label =
          tester.widget<Text>(find.text('\uB300\uD45C\uC0AC\uC9C4'));
      expect(label.style?.fontSize, 12);
      expect(label.style?.height, closeTo(16 / 12, 0.000001));
      expect(label.style?.fontWeight, FontWeight.w500);
      expect(label.style?.color, colors.palette.staticWhite);
      expect(label.maxLines, 1);
      final Container badge = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('\uB300\uD45C\uC0AC\uC9C4'),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(badge.color, colors.bgOverlay);
      expect(badge.padding, const EdgeInsets.symmetric(horizontal: 4));
      expect(badge.alignment, Alignment.center);
      expect(tester.getSize(find.byWidget(badge)), const Size(80, 24));
      final Offset itemTopLeft =
          tester.getTopLeft(find.byType(SeedAttachmentInputItem));
      expect(tester.getTopLeft(find.byWidget(badge)) - itemTopLeft,
          const Offset(0, 56));
      expect(find.byType(BackdropFilter), findsOneWidget);
    });

    testWidgets('renders duration badge formats and semantics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedAttachmentInputItem(
            variant: SeedAttachmentInputVariant.image,
            durationSeconds: 3725,
            image: SizedBox(),
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      final Text label = tester.widget<Text>(find.text('1:02:05'));
      expect(label.style?.fontSize, 11);
      expect(label.style?.height, closeTo(15 / 11, 0.000001));
      expect(label.style?.fontWeight, FontWeight.w500);
      expect(label.style?.color, colors.palette.staticWhite);
      final Container badge = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('1:02:05'),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(badge.padding,
          const EdgeInsets.symmetric(horizontal: 6, vertical: 2));
      final BoxDecoration decoration = badge.decoration! as BoxDecoration;
      expect(decoration.color, colors.palette.staticBlackAlpha800);
      expect(decoration.borderRadius, BorderRadius.circular(9999));
      final Semantics semantics = tester.widget<Semantics>(
        find
            .ancestor(
              of: find.byWidget(badge),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(semantics.properties.label,
          '\uC7AC\uC0DD\uC2DC\uAC04 1\uC2DC\uAC04 2\uBD84 5\uCD08');
      expect(semantics.properties.image, isTrue);
      final Offset itemTopLeft =
          tester.getTopLeft(find.byType(SeedAttachmentInputItem));
      expect(tester.getTopLeft(find.byWidget(badge)) - itemTopLeft,
          const Offset(6, 6));

      const List<(int, String, String)> cases = <(int, String, String)>[
        (0, '0:00', '\uC7AC\uC0DD\uC2DC\uAC04 0\uCD08'),
        (5, '0:05', '\uC7AC\uC0DD\uC2DC\uAC04 5\uCD08'),
        (60, '1:00', '\uC7AC\uC0DD\uC2DC\uAC04 1\uBD84'),
        (125, '2:05', '\uC7AC\uC0DD\uC2DC\uAC04 2\uBD84 5\uCD08'),
        (3600, '1:00:00', '\uC7AC\uC0DD\uC2DC\uAC04 1\uC2DC\uAC04'),
        (86400, '24:00:00', '\uC7AC\uC0DD\uC2DC\uAC04 24\uC2DC\uAC04'),
        (
          90185,
          '25:03:05',
          '\uC7AC\uC0DD\uC2DC\uAC04 25\uC2DC\uAC04 3\uBD84 5\uCD08'
        ),
        (-5, '0:00', '\uC7AC\uC0DD\uC2DC\uAC04 0\uCD08'),
      ];
      for (final entry in cases) {
        await tester.pumpWidget(
          _host(
            SeedAttachmentInputItem(
              variant: SeedAttachmentInputVariant.image,
              durationSeconds: entry.$1,
              image: const SizedBox(),
            ),
          ),
        );
        expect(find.text(entry.$2), findsOneWidget, reason: '${entry.$1}');
        expect(
          tester
              .widgetList<Semantics>(
                find.ancestor(
                  of: find.text(entry.$2),
                  matching: find.byType(Semantics),
                ),
              )
              .any((Semantics semantics) =>
                  semantics.properties.label == entry.$3),
          isTrue,
          reason: '${entry.$1}',
        );
      }

      await tester.pumpWidget(
        _host(
          const SeedAttachmentInputItem(
            variant: SeedAttachmentInputVariant.image,
            durationSeconds: 3725,
            durationSemanticLabel: 'Duration 1 hour',
            image: SizedBox(),
          ),
        ),
      );
      expect(
        tester
            .widgetList<Semantics>(
              find.ancestor(
                of: find.text('1:02:05'),
                matching: find.byType(Semantics),
              ),
            )
            .any((Semantics semantics) =>
                semantics.properties.label == 'Duration 1 hour'),
        isTrue,
      );
    });

    testWidgets('uploading and error overlays use overlay background and white',
        (WidgetTester tester) async {
      int retries = 0;
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            variant: SeedAttachmentInputVariant.image,
            status: SeedAttachmentInputStatus.uploading,
            progress: 50,
            image: const SizedBox(key: ValueKey<String>('img')),
            onRemove: () {},
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      expect(find.byKey(const ValueKey<String>('img')), findsOneWidget);
      final ColoredBox overlay = tester.widget<ColoredBox>(
        find
            .ancestor(
              of: find.byType(SeedProgressCircle),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(overlay.color, colors.bgOverlay);
      final SeedProgressCircle progress =
          tester.widget<SeedProgressCircle>(find.byType(SeedProgressCircle));
      expect(progress.tone, SeedProgressCircleTone.staticWhite);
      expect(progress.value, 50);

      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            variant: SeedAttachmentInputVariant.image,
            status: SeedAttachmentInputStatus.error,
            retryLabel: 'Retry',
            image: const SizedBox(key: ValueKey<String>('img')),
            onRetry: () => retries++,
            onRemove: () {},
          ),
        ),
      );
      expect(find.byKey(const ValueKey<String>('img')), findsOneWidget);
      expect(tester.widget<Text>(find.text('Retry')).style?.color,
          colors.palette.staticWhite);
      final IconTheme retryTheme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byIcon(Icons.refresh),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(retryTheme.data.color, colors.palette.staticWhite);
      final ColoredBox errorOverlay = tester.widget<ColoredBox>(
        find
            .ancestor(
              of: find.text('Retry'),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(errorOverlay.color, colors.bgOverlay);
      final SeedPressSurface retrySurface = _surfaceWithLabel(tester, 'Retry');
      await tester.tap(find.byWidget(retrySurface));
      await tester.pump();
      expect(retries, 1);

      const ValueKey<String> customOverlayKey =
          ValueKey<String>('custom-overlay');
      await tester.pumpWidget(
        _host(
          SeedAttachmentInputItem(
            variant: SeedAttachmentInputVariant.image,
            statusOverlay: const SizedBox(
              key: customOverlayKey,
              width: 20,
              height: 20,
            ),
            image: const SizedBox(),
          ),
        ),
      );
      expect(find.byKey(customOverlayKey), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is ColoredBox && widget.color == colors.bgOverlay,
        ),
        findsOneWidget,
      );
    });

    testWidgets('uses dark theme tokens for image variant',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedAttachmentInputItem(
            variant: SeedAttachmentInputVariant.image,
            badge: 'Cover',
            durationSeconds: 5,
            image: SizedBox(),
            onRemove: null,
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedColors colors = SeedColors.dark;
      expect(_itemBorderPainter(tester).color, colors.strokeNeutralSubtle);
      expect(tester.widget<Text>(find.text('Cover')).style?.color,
          colors.palette.staticWhite);
      expect(tester.widget<Text>(find.text('0:05')).style?.color,
          colors.palette.staticWhite);
      final Container durationBadge = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('0:05'),
              matching: find.byType(Container),
            )
            .first,
      );
      expect((durationBadge.decoration! as BoxDecoration).color,
          colors.palette.staticBlackAlpha800);
      final SeedPressSurface removeSurface =
          _surfaceWithLabel(tester, '\uD30C\uC77C \uC81C\uAC70');
      expect(removeSurface.backgroundColor, colors.bgLayerDefault);
      expect(removeSurface.enabled, isFalse);
    });
  });

  group('SeedAttachmentInput root', () {
    testWidgets('auto trigger derives count, callbacks, row gap and root gap',
        (WidgetTester tester) async {
      int adds = 0;
      await tester.pumpWidget(
        _host(
          SeedAttachmentInput(
            maxCount: 4,
            onAdd: () => adds++,
            children: const <Widget>[
              SeedAttachmentInputItem(
                name: 'one.pdf',
                meta: '1 KB',
              ),
              SeedAttachmentInputItem(
                name: 'two.pdf',
                meta: '2 KB',
              ),
            ],
            semanticLabel: 'Attachments',
          ),
        ),
      );
      expect(find.byType(SeedAttachmentInputTrigger), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('/4'), findsOneWidget);
      final Row row = tester.widget<Row>(
        find
            .descendant(
              of: find.byType(SeedAttachmentInput),
              matching: find.byType(Row),
            )
            .first,
      );
      expect(row.spacing, 8);
      expect(row.children.length, 3);
      final Column column = tester.widget<Column>(
        find
            .descendant(
              of: find.byType(SeedAttachmentInput),
              matching: find.byType(Column),
            )
            .first,
      );
      expect(column.spacing, 8);
      expect(column.crossAxisAlignment, CrossAxisAlignment.stretch);
      expect(column.mainAxisSize, MainAxisSize.min);
      expect(
        _semanticsWithLabel(tester, 'Attachments').properties.label,
        'Attachments',
      );
      final SeedPressSurface triggerSurface =
          _surfaceWithLabel(tester, '\uD30C\uC77C \uC120\uD0DD');
      await tester.tap(find.byWidget(triggerSurface));
      await tester.pump();
      expect(adds, 1);

      await tester.pumpWidget(
        _host(
          SeedAttachmentInput(
            count: 3,
            maxCount: 4,
            children: const <Widget>[],
            onAdd: () => adds++,
          ),
        ),
      );
      expect(find.text('3'), findsOneWidget);
      expect(find.text('/4'), findsOneWidget);
    });

    testWidgets('dropzone layout, explicit trigger and showTrigger false',
        (WidgetTester tester) async {
      int drops = 0;
      await tester.pumpWidget(
        _host(
          SeedAttachmentInput(
            maxCount: 3,
            dropzone: SeedAttachmentInputDropzone(
              label: 'Drop files',
              actionLabel: 'Browse',
              onTap: () => drops++,
            ),
            children: const <Widget>[
              SeedAttachmentInputItem(name: 'one.pdf'),
            ],
          ),
        ),
      );
      expect(find.byType(SeedAttachmentInputTrigger), findsNothing);
      expect(find.byType(SeedAttachmentInputDropzone), findsOneWidget);
      expect(find.byType(SeedAttachmentInputItem), findsOneWidget);
      await tester.tap(find.byType(SeedButton));
      await tester.pump();
      expect(drops, 1);
      final Column column = tester.widget<Column>(
        find
            .descendant(
              of: find.byType(SeedAttachmentInput),
              matching: find.byType(Column),
            )
            .first,
      );
      expect(column.children.length, 2);
      expect(column.spacing, 8);

      await tester.pumpWidget(
        _host(
          SeedAttachmentInput(
            maxCount: 3,
            dropzone: SeedAttachmentInputDropzone(
              label: 'Drop files',
              onTap: () {},
            ),
            trigger: SeedAttachmentInputTrigger(
              onPressed: () {},
              semanticLabel: 'Explicit trigger',
            ),
            children: const <Widget>[
              SeedAttachmentInputItem(name: 'one.pdf'),
            ],
          ),
        ),
      );
      expect(find.byType(SeedAttachmentInputTrigger), findsOneWidget);
      expect(
        _surfaceWithLabel(tester, 'Explicit trigger'),
        isNotNull,
      );

      await tester.pumpWidget(
        _host(
          SeedAttachmentInput(
            maxCount: 3,
            showTrigger: false,
            children: const <Widget>[
              SeedAttachmentInputItem(name: 'one.pdf'),
            ],
          ),
        ),
      );
      expect(find.byType(SeedAttachmentInputTrigger), findsNothing);
      expect(find.byType(SeedAttachmentInputItem), findsOneWidget);
    });

    testWidgets('max count and readOnly scope disabling across children',
        (WidgetTester tester) async {
      int adds = 0;
      int drops = 0;
      int removes = 0;
      await tester.pumpWidget(
        _host(
          SeedAttachmentInput(
            maxCount: 1,
            onAdd: () => adds++,
            trigger: SeedAttachmentInputTrigger(
              onPressed: () => adds++,
              semanticLabel: 'Add files',
            ),
            dropzone: SeedAttachmentInputDropzone(
              label: 'Drop files',
              onTap: () => drops++,
            ),
            children: <Widget>[
              SeedAttachmentInputItem(
                name: 'one.pdf',
                onRemove: () => removes++,
              ),
            ],
          ),
        ),
      );
      final SeedColors colors = SeedColors.light;
      final SeedPressSurface triggerSurface =
          _surfaceWithLabel(tester, 'Add files');
      expect(triggerSurface.enabled, isFalse);
      expect(
          tester.widget<Text>(find.text('/1')).style?.color, colors.fgDisabled);
      expect(tester.widget<Text>(find.text('Drop files')).style?.color,
          colors.fgDisabled);
      final SeedButton dropzoneButton =
          tester.widget<SeedButton>(find.byType(SeedButton));
      expect(dropzoneButton.enabled, isFalse);
      await tester.tap(find.byWidget(triggerSurface), warnIfMissed: false);
      await tester.pump();
      expect(adds, 0);
      expect(drops, 0);
      final Semantics removeSemantics =
          _semanticsWithLabel(tester, '\uD30C\uC77C \uC81C\uAC70');
      expect(removeSemantics.properties.enabled, isTrue);

      await tester.pumpWidget(
        _host(
          SeedAttachmentInput(
            maxCount: 3,
            readOnly: true,
            onAdd: () => adds++,
            trigger: SeedAttachmentInputTrigger(
              onPressed: () => adds++,
              semanticLabel: 'Readonly trigger',
            ),
            dropzone: SeedAttachmentInputDropzone(
              label: 'Drop files',
              onTap: () => drops++,
            ),
            children: <Widget>[
              SeedAttachmentInputItem(
                name: 'one.pdf',
                meta: '1 KB',
                onRemove: () => removes++,
              ),
            ],
          ),
        ),
      );
      final SeedPressSurface readOnlyTrigger =
          _surfaceWithLabel(tester, 'Readonly trigger');
      expect(readOnlyTrigger.enabled, isFalse);
      expect(tester.widget<Text>(find.text('Drop files')).style?.color,
          colors.fgDisabled);
      expect(tester.widget<Text>(find.text('one.pdf')).style?.color,
          colors.fgDisabled);
      expect(tester.widget<Text>(find.text('1 KB')).style?.color,
          colors.fgDisabled);
      final SeedPressSurface removeSurface =
          _surfaceWithLabel(tester, '\uD30C\uC77C \uC81C\uAC70');
      expect(removeSurface.enabled, isFalse);
      expect(removeSurface.onTap, isNull);
      await tester.tap(find.byWidget(removeSurface), warnIfMissed: false);
      await tester.pump();
      expect(removes, 0);
    });

    testWidgets('loading scope shows trigger spinner and disables add actions',
        (WidgetTester tester) async {
      int adds = 0;
      int drops = 0;
      await tester.pumpWidget(
        _host(
          SeedAttachmentInput(
            maxCount: 3,
            loading: true,
            onAdd: () => adds++,
            dropzone: SeedAttachmentInputDropzone(
              label: 'Drop files',
              actionLabel: 'Browse',
              onTap: () => drops++,
            ),
            children: const <Widget>[
              SeedAttachmentInputItem(name: 'one.pdf'),
            ],
            trigger: SeedAttachmentInputTrigger(
              onPressed: () => adds++,
              count: 0,
              maxCount: 3,
            ),
          ),
        ),
      );
      expect(find.byType(SeedProgressCircle), findsOneWidget);
      final SeedPressSurface triggerSurface =
          _surfaceWithLabel(tester, '\uD30C\uC77C \uC120\uD0DD');
      expect(triggerSurface.enabled, isFalse);
      final SeedButton action =
          tester.widget<SeedButton>(find.byType(SeedButton));
      expect(action.enabled, isFalse);
      expect(action.onPressed, isNull);
      await tester.tap(find.byWidget(triggerSurface), warnIfMissed: false);
      await tester.pump();
      expect(adds, 0);
      expect(drops, 0);
    });

    testWidgets('variant propagates to trigger and items with overrides',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedAttachmentInput(
            variant: SeedAttachmentInputVariant.image,
            maxCount: 3,
            onAdd: () {},
            children: const <Widget>[
              SeedAttachmentInputItem(image: SizedBox()),
              SeedAttachmentInputItem(
                variant: SeedAttachmentInputVariant.file,
                name: 'override.pdf',
              ),
            ],
          ),
        ),
      );
      expect(find.byIcon(Icons.camera_alt), findsOneWidget);
      final Iterable<SeedAttachmentInputItem> items =
          tester.widgetList<SeedAttachmentInputItem>(
        find.byType(SeedAttachmentInputItem),
      );
      expect(items.length, 2);
      expect(tester.getSize(find.byWidget(items.first)), const Size(80, 80));
      expect(tester.getSize(find.byWidget(items.last)), const Size(160, 80));
      expect(find.text('override.pdf'), findsOneWidget);
      final Iterable<dynamic> painters = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.byType(SeedAttachmentInput),
              matching: find.byType(CustomPaint),
            ),
          )
          .where((CustomPaint paint) =>
              paint.foregroundPainter != null &&
              paint.foregroundPainter.runtimeType
                  .toString()
                  .contains('ItemBorderPainter'))
          .map((CustomPaint paint) => paint.foregroundPainter);
      expect(
        painters.map((dynamic painter) => painter.color).toList(),
        <Color>[
          SeedColors.light.strokeNeutralSubtle,
          SeedColors.light.strokeNeutralWeak,
        ],
      );
    });

    testWidgets('supports padding and scroll controller',
        (WidgetTester tester) async {
      final ScrollController controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          SeedAttachmentInput(
            maxCount: 5,
            padding: const EdgeInsets.all(12),
            scrollController: controller,
            children: const <Widget>[
              SeedAttachmentInputItem(name: 'one.pdf'),
            ],
          ),
        ),
      );
      final Padding padded = tester.widget<Padding>(
        find
            .descendant(
              of: find.byType(SeedAttachmentInput),
              matching: find.byType(Padding),
            )
            .first,
      );
      expect(padded.padding, const EdgeInsets.all(12));
      expect(controller.hasClients, isTrue);
      expect(
        () => SeedAttachmentInput(maxCount: -1),
        throwsAssertionError,
      );
      expect(
        () => SeedAttachmentInput(count: -1),
        throwsAssertionError,
      );
    });

    testWidgets('keeps remove buttons inside the horizontal scroll viewport',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedAttachmentInput(
            maxCount: 3,
            children: <Widget>[
              SeedAttachmentInputItem(name: 'one.pdf', onRemove: () {}),
            ],
          ),
        ),
      );
      final SingleChildScrollView scroll = tester.widget<SingleChildScrollView>(
        find.byType(SingleChildScrollView),
      );
      expect(scroll.padding, const EdgeInsets.only(top: 4));
      final SeedPressSurface removeSurface =
          _surfaceWithLabel(tester, '\uD30C\uC77C \uC81C\uAC70');
      expect(
        tester.getRect(find.byWidget(removeSurface)).top,
        greaterThanOrEqualTo(
          tester.getRect(find.byType(SingleChildScrollView)).top,
        ),
      );
    });

    testWidgets('uses dark theme tokens in root layout',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SeedAttachmentInput(
            maxCount: 3,
            onAdd: () {},
            children: const <Widget>[
              SeedAttachmentInputItem(
                name: 'one.pdf',
                meta: '1 KB',
                onRemove: null,
              ),
            ],
          ),
          theme: SeedTheme.dark(),
        ),
      );
      final SeedColors colors = SeedColors.dark;
      expect(
        _borderColor(
          _surfaceWithLabel(tester, '\uD30C\uC77C \uC120\uD0DD').border,
        ),
        colors.strokeNeutralWeak,
      );
      expect(tester.widget<Text>(find.text('one.pdf')).style?.color,
          colors.fgNeutral);
      final Color? countColor =
          tester.widget<Text>(find.text('1')).style?.color;
      expect(countColor, colors.fgNeutral);
    });
  });
}
