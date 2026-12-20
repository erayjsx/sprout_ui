import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout_ui/sprout_ui.dart';

const ValueKey<String> _heartKey =
    ValueKey<String>('seed_image_frame_reaction_heart');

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

class _ErrorImageProvider extends ImageProvider<_ErrorImageProvider> {
  const _ErrorImageProvider();

  @override
  Future<_ErrorImageProvider> obtainKey(ImageConfiguration configuration) {
    return Future<_ErrorImageProvider>.value(this);
  }

  @override
  ImageStreamCompleter loadImage(
    _ErrorImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return OneFrameImageStreamCompleter(
      Future<ImageInfo>.error(StateError('image failed')),
    );
  }
}

class _ImmediateImageProvider extends ImageProvider<_ImmediateImageProvider> {
  _ImmediateImageProvider(this.image);

  final ui.Image image;

  @override
  Future<_ImmediateImageProvider> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture<_ImmediateImageProvider>(this);
  }

  @override
  ImageStreamCompleter loadImage(
    _ImmediateImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return OneFrameImageStreamCompleter(
      SynchronousFuture<ImageInfo>(ImageInfo(image: image)),
    );
  }
}

ui.Image _createTestImage() {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 1, 1),
    Paint()..color = const Color(0xFF336699),
  );
  return recorder.endRecording().toImageSync(1, 1);
}

Semantics _toggleSemantics(WidgetTester tester) {
  return tester
      .widgetList<Semantics>(
        find.descendant(
          of: find.byType(SeedImageFrameReactionButton),
          matching: find.byType(Semantics),
        ),
      )
      .firstWhere(
        (Semantics semantics) => semantics.properties.toggled != null,
      );
}

SeedPressSurface _reactionSurface(WidgetTester tester) {
  return tester.widget<SeedPressSurface>(
    find.descendant(
      of: find.byType(SeedImageFrameReactionButton),
      matching: find.byType(SeedPressSurface),
    ),
  );
}

void main() {
  group('SeedImageFrame', () {
    testWidgets('uses source defaults for ratio, radius, and fallback',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 120,
            child: SeedImageFrame(fallback: Text('Fallback')),
          ),
        ),
      );
      expect(find.text('Fallback'), findsOneWidget);
      expect(tester.getSize(find.byType(SeedImageFrame)), const Size(120, 90));
      final ClipRRect clip = tester.widget<ClipRRect>(
        find
            .descendant(
              of: find.byType(SeedImageFrame),
              matching: find.byType(ClipRRect),
            )
            .first,
      );
      expect(clip.borderRadius, BorderRadius.circular(8));
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).border != null,
        ),
        findsNothing,
      );
      final SeedImageFrame frame = tester.widget<SeedImageFrame>(
        find.byType(SeedImageFrame),
      );
      expect(frame.ratio, closeTo(4 / 3, 0.000001));
      expect(frame.stroke, isFalse);
      expect(frame.fit, BoxFit.cover);
      expect(frame.borderRadius, isNull);
      expect(frame.overlays, isEmpty);
    });

    testWidgets('uses explicit width and height with ratio fallback',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedImageFrame(
            width: 160,
            ratio: 16 / 9,
            fallback: Text('Fallback'),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(SeedImageFrame)),
        const Size(160, 90),
      );
      await tester.pumpWidget(
        _host(
          const SeedImageFrame(
            key: ValueKey<String>('height-only'),
            height: 120,
            ratio: 4 / 3,
            fallback: Text('Fallback'),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(SeedImageFrame)),
        const Size(160, 120),
      );
      await tester.pumpWidget(
        _host(
          const SeedImageFrame(
            key: ValueKey<String>('both'),
            width: 200,
            height: 100,
            fallback: Text('Fallback'),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(SeedImageFrame)),
        const Size(200, 100),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'supports ratio, custom radius, and stroke tokens in both themes',
        (WidgetTester tester) async {
      for (final ThemeData theme in <ThemeData>[
        SeedTheme.light(),
        SeedTheme.dark(),
      ]) {
        await tester.pumpWidget(
          _host(
            SizedBox(
              width: 160,
              child: SeedImageFrame(
                ratio: 16 / 9,
                borderRadius: 12,
                stroke: true,
                fallback: const Text('Fallback'),
              ),
            ),
            theme: theme,
          ),
        );
        expect(
          tester.getSize(find.byType(SeedImageFrame)),
          const Size(160, 90),
        );
        final ClipRRect clip = tester.widget<ClipRRect>(
          find
              .descendant(
                of: find.byType(SeedImageFrame),
                matching: find.byType(ClipRRect),
              )
              .first,
        );
        expect(clip.borderRadius, BorderRadius.circular(12));
        final DecoratedBox strokeBox = tester
            .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(SeedImageFrame),
            matching: find.byType(DecoratedBox),
          ),
        )
            .firstWhere((DecoratedBox box) {
          final Decoration decoration = box.decoration;
          return decoration is BoxDecoration && decoration.border != null;
        });
        final BoxDecoration decoration = strokeBox.decoration as BoxDecoration;
        final Border border = decoration.border! as Border;
        final SeedColors colors = SeedColors.of(
          tester.element(find.byType(SeedImageFrame)),
        );
        expect(border.top.color, colors.strokeNeutralSubtle);
        expect(border.top.width, 1);
        expect(decoration.borderRadius, BorderRadius.circular(12));
      }
      expect(
        SeedColors.light.strokeNeutralSubtle,
        isNot(SeedColors.dark.strokeNeutralSubtle),
      );
    });

    testWidgets('supports image, child, and overlay slots',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 120,
            child: SeedImageFrame(
              image: ColoredBox(color: Color(0xFF112233)),
              overlays: <Widget>[
                SeedImageFrameFloater(
                  placement: SeedImageFrameFloaterPlacement.bottomEnd,
                  child: SeedImageFrameIndicator(label: '+9'),
                ),
              ],
            ),
          ),
        ),
      );
      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is ColoredBox && widget.color == const Color(0xFF112233),
        ),
        findsOneWidget,
      );
      expect(find.text('+9'), findsOneWidget);

      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 120,
            child: SeedImageFrame(
              child: Text('Custom content'),
            ),
          ),
        ),
      );
      expect(find.text('Custom content'), findsOneWidget);

      expect(
        () => SeedImageFrame(
          imageProvider: const _PendingImageProvider(),
          image: const SizedBox(),
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedImageFrame(
          imageProvider: const _PendingImageProvider(),
          child: const SizedBox(),
        ),
        throwsAssertionError,
      );
      expect(
        () => SeedImageFrame(ratio: 0),
        throwsAssertionError,
      );
    });

    testWidgets('shows fallback while loading and invokes loadingBuilder',
        (WidgetTester tester) async {
      int loadCount = 0;
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 120,
            child: SeedImageFrame(
              imageProvider: const _PendingImageProvider(),
              fallback: const Text('Fallback'),
              loadingBuilder: (BuildContext context) => const Text('Loading'),
              onLoad: () {
                loadCount++;
              },
            ),
          ),
        ),
      );
      expect(find.text('Fallback'), findsOneWidget);
      expect(find.text('Loading'), findsOneWidget);
      await tester.pump();
      expect(find.text('Fallback'), findsOneWidget);
      expect(find.text('Loading'), findsOneWidget);
      expect(loadCount, 0);
    });

    testWidgets('hides fallback and reports onLoad when image resolves',
        (WidgetTester tester) async {
      final ui.Image image = _createTestImage();
      addTearDown(image.dispose);
      int loadCount = 0;
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 120,
            child: SeedImageFrame(
              imageProvider: _ImmediateImageProvider(image),
              fallback: const Text('Fallback'),
              onLoad: () {
                loadCount++;
              },
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Fallback'), findsNothing);
      expect(loadCount, 1);
      final Image rendered = tester.widget<Image>(find.byType(Image));
      expect(rendered.fit, BoxFit.cover);
      expect(rendered.excludeFromSemantics, isTrue);
    });

    testWidgets('keeps fallback and reports onError when image fails',
        (WidgetTester tester) async {
      int errorCount = 0;
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 120,
            child: SeedImageFrame(
              imageProvider: const _ErrorImageProvider(),
              fallback: const Text('Fallback'),
              onError: (Object error, StackTrace? stackTrace) {
                errorCount++;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Fallback'), findsOneWidget);
      expect(errorCount, 1);

      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 120,
            child: SeedImageFrame(
              imageProvider: const _ErrorImageProvider(),
              fallback: const Text('Fallback'),
              errorBuilder:
                  (BuildContext context, Object error, StackTrace? stackTrace) {
                return const Text('Error content');
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Error content'), findsOneWidget);
    });

    testWidgets('exposes image semantics and keeps overlay actions accessible',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 180,
            child: SeedImageFrame(
              semanticLabel: 'Landscape',
              fallback: Text('Fallback'),
              overlays: <Widget>[
                SeedImageFrameFloater(
                  placement: SeedImageFrameFloaterPlacement.topStart,
                  child: SeedImageFrameIndicator(label: 'NEW'),
                ),
                SeedImageFrameFloater(
                  placement: SeedImageFrameFloaterPlacement.bottomEnd,
                  child: SeedImageFrameReactionButton(
                    semanticLabel: 'Like image',
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      expect(
          tester.getSemantics(find.byType(SeedImageFrame)).label, 'Landscape');
      expect(find.bySemanticsLabel('Like image'), findsOneWidget);
      expect(find.bySemanticsLabel('NEW'), findsOneWidget);
      handle.dispose();
    });
  });

  group('SeedImageFrameFloater', () {
    testWidgets('uses source default offset and placement geometry',
        (WidgetTester tester) async {
      const Map<SeedImageFrameFloaterPlacement, Offset> expected =
          <SeedImageFrameFloaterPlacement, Offset>{
        SeedImageFrameFloaterPlacement.topStart: Offset(6, 6),
        SeedImageFrameFloaterPlacement.topCenter: Offset(51, 6),
        SeedImageFrameFloaterPlacement.topEnd: Offset(84, 6),
        SeedImageFrameFloaterPlacement.middleStart: Offset(6, 51),
        SeedImageFrameFloaterPlacement.middleCenter: Offset(51, 51),
        SeedImageFrameFloaterPlacement.middleEnd: Offset(84, 51),
        SeedImageFrameFloaterPlacement.bottomStart: Offset(6, 84),
        SeedImageFrameFloaterPlacement.bottomCenter: Offset(51, 84),
        SeedImageFrameFloaterPlacement.bottomEnd: Offset(84, 84),
      };
      expect(SeedImageFrameFloater.defaultOffset, 6);
      for (final SeedImageFrameFloaterPlacement placement
          in SeedImageFrameFloaterPlacement.values) {
        await tester.pumpWidget(
          _host(
            SizedBox(
              key: const ValueKey<String>('floater_stack'),
              width: 100,
              height: 100,
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: SeedImageFrameFloater(
                      placement: placement,
                      child: const SizedBox(
                        key: ValueKey<String>('floater_child'),
                        width: 10,
                        height: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        final Offset origin = tester
            .getTopLeft(find.byKey(const ValueKey<String>('floater_stack')));
        expect(
          tester.getTopLeft(
                  find.byKey(const ValueKey<String>('floater_child'))) -
              origin,
          expected[placement],
          reason: placement.name,
        );
      }
    });

    testWidgets('supports custom offsets', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            key: const ValueKey<String>('floater_stack'),
            width: 100,
            height: 100,
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: SeedImageFrameFloater(
                    placement: SeedImageFrameFloaterPlacement.bottomEnd,
                    offsetX: 0,
                    offsetY: 0,
                    child: const SizedBox(
                      key: ValueKey<String>('floater_child'),
                      width: 10,
                      height: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      Offset origin = tester
          .getTopLeft(find.byKey(const ValueKey<String>('floater_stack')));
      expect(
        tester.getTopLeft(find.byKey(const ValueKey<String>('floater_child'))) -
            origin,
        const Offset(90, 90),
      );
      await tester.pumpWidget(
        _host(
          SizedBox(
            key: const ValueKey<String>('floater_stack'),
            width: 100,
            height: 100,
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: SeedImageFrameFloater(
                    placement: SeedImageFrameFloaterPlacement.topStart,
                    offsetX: 12,
                    offsetY: 12,
                    child: const SizedBox(
                      key: ValueKey<String>('floater_child'),
                      width: 10,
                      height: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      origin = tester
          .getTopLeft(find.byKey(const ValueKey<String>('floater_stack')));
      expect(
        tester.getTopLeft(find.byKey(const ValueKey<String>('floater_child'))) -
            origin,
        const Offset(12, 12),
      );
    });
  });

  group('SeedImageFrameIndicator', () {
    testWidgets('uses source colors, radius, padding, and t1 typography',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SeedImageFrameIndicator(label: '+9')),
      );
      final SeedColors colors = SeedColors.light;
      final DecoratedBox box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(SeedImageFrameIndicator),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final BoxDecoration decoration = box.decoration as BoxDecoration;
      expect(decoration.color, colors.palette.staticBlackAlpha800);
      expect(decoration.borderRadius, BorderRadius.circular(9999));
      final Padding padding = tester.widget<Padding>(
        find
            .descendant(
              of: find.byType(SeedImageFrameIndicator),
              matching: find.byType(Padding),
            )
            .first,
      );
      expect(
        padding.padding,
        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      );
      final Text label = tester.widget<Text>(find.text('+9'));
      expect(label.style?.fontSize, 11);
      expect(label.style?.height, closeTo(15 / 11, 0.000001));
      expect(label.style?.fontWeight, FontWeight.w500);
      expect(label.style?.color, colors.palette.staticWhite);
      expect(label.maxLines, 1);
      expect(
        tester.getSize(find.byType(SeedImageFrameIndicator)).height,
        closeTo(19, 0.000001),
      );
    });

    testWidgets('supports child slot and semantic label',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedImageFrameIndicator(
            semanticLabel: 'Video length',
            child: Text('1:00'),
          ),
        ),
      );
      final DefaultTextStyle defaults = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('1:00'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(defaults.style.fontSize, 11);
      expect(defaults.style.color, SeedColors.dark.palette.staticWhite);
      expect(
        tester.getSemantics(find.byType(SeedImageFrameIndicator)).label,
        'Video length',
      );
      expect(
        () => SeedImageFrameIndicator(label: 'A', child: const Text('B')),
        throwsAssertionError,
      );
      expect(
        () => SeedImageFrameIndicator(),
        throwsAssertionError,
      );
    });
  });

  group('SeedImageFrameReactionButton', () {
    testWidgets('uses source size, target size, radius, and press scale',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedImageFrameReactionButton(semanticLabel: 'Like'),
        ),
      );
      expect(SeedImageFrameReactionButton.visibleSize, 24);
      expect(SeedImageFrameReactionButton.targetSize, 40);
      expect(
        tester.getSize(find.byType(SeedImageFrameReactionButton)),
        const Size(40, 40),
      );
      expect(
        tester.getSize(find.byKey(_heartKey)),
        const Size(24, 24),
      );
      final SeedPressSurface surface = _reactionSurface(tester);
      expect(surface.minWidth, 40);
      expect(surface.minHeight, 40);
      expect(surface.padding, EdgeInsets.zero);
      expect(surface.isButton, isTrue);
      expect(surface.borderRadius, BorderRadius.circular(4));
      expect(surface.enabled, isTrue);
      expect(surface.pressedScale, closeTo(22 / 24, 0.000001));
      final Semantics semantics = _toggleSemantics(tester);
      expect(semantics.properties.toggled, isFalse);
      expect(semantics.properties.enabled, isTrue);
    });

    testWidgets('toggles uncontrolled state and reports changes',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedImageFrameReactionButton(
            semanticLabel: 'Like',
            onPressedChange: changes.add,
          ),
        ),
      );
      expect(_toggleSemantics(tester).properties.toggled, isFalse);
      await tester.tap(find.byType(SeedImageFrameReactionButton));
      await tester.pumpAndSettle();
      expect(changes, <bool>[true]);
      expect(_toggleSemantics(tester).properties.toggled, isTrue);
      final CustomPaint paint = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byKey(_heartKey),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(paint.painter, isNotNull);
      await tester.tap(find.byType(SeedImageFrameReactionButton));
      await tester.pumpAndSettle();
      expect(changes, <bool>[true, false]);
      expect(_toggleSemantics(tester).properties.toggled, isFalse);
    });

    testWidgets('supports controlled pressed state and defaultPressed',
        (WidgetTester tester) async {
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedImageFrameReactionButton(
            semanticLabel: 'Like',
            pressed: true,
            onPressedChange: changes.add,
          ),
        ),
      );
      expect(_toggleSemantics(tester).properties.toggled, isTrue);
      await tester.tap(find.byType(SeedImageFrameReactionButton));
      await tester.pumpAndSettle();
      expect(changes, <bool>[false]);
      expect(_toggleSemantics(tester).properties.toggled, isTrue);
      await tester.pumpWidget(
        _host(
          SeedImageFrameReactionButton(
            semanticLabel: 'Like',
            pressed: false,
            onPressedChange: changes.add,
          ),
        ),
      );
      expect(_toggleSemantics(tester).properties.toggled, isFalse);
      await tester.pumpWidget(_host(const SizedBox()));
      await tester.pumpWidget(
        _host(
          const SeedImageFrameReactionButton(
            semanticLabel: 'Like',
            defaultPressed: true,
          ),
        ),
      );
      expect(_toggleSemantics(tester).properties.toggled, isTrue);
    });

    testWidgets('respects disabled state and focus node',
        (WidgetTester tester) async {
      final FocusNode focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final List<bool> changes = <bool>[];
      await tester.pumpWidget(
        _host(
          SeedImageFrameReactionButton(
            semanticLabel: 'Like',
            enabled: false,
            focusNode: focusNode,
            onPressedChange: changes.add,
          ),
        ),
      );
      final SeedPressSurface surface = _reactionSurface(tester);
      expect(surface.enabled, isFalse);
      expect(surface.onTap, isNull);
      expect(_toggleSemantics(tester).properties.enabled, isFalse);
      final Opacity opacity = tester.widget<Opacity>(
        find
            .descendant(
              of: find.byType(SeedImageFrameReactionButton),
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(opacity.opacity, 0.5);
      await tester.tap(find.byType(SeedImageFrameReactionButton));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      expect(_toggleSemantics(tester).properties.toggled, isFalse);
      await tester.pumpWidget(
        _host(
          SeedImageFrameReactionButton(
            semanticLabel: 'Like',
            focusNode: focusNode,
            onPressedChange: changes.add,
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets('keeps press scale disabled when animations are disabled',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SeedImageFrameReactionButton(semanticLabel: 'Like'),
          disableAnimations: true,
        ),
      );
      await tester.tap(find.byType(SeedImageFrameReactionButton));
      await tester.pump();
      expect(_toggleSemantics(tester).properties.toggled, isTrue);
    });

    testWidgets('renders selected heart gradient along the source vector',
        (WidgetTester tester) async {
      const Key boundaryKey = ValueKey<String>('heart-boundary');
      await tester.pumpWidget(
        _host(
          const RepaintBoundary(
            key: boundaryKey,
            child: SeedImageFrame(
              width: 40,
              height: 40,
              child: Center(
                child: SeedImageFrameReactionButton(defaultPressed: true),
              ),
            ),
          ),
        ),
      );
      final dynamic boundary = tester.renderObject(find.byKey(boundaryKey));
      final dynamic data = await tester.runAsync<dynamic>(() async {
        final ui.Image rendered = await boundary.toImage(pixelRatio: 1.0);
        return rendered.toByteData(format: ui.ImageByteFormat.rawRgba);
      });
      final List<int> bytes = data.buffer.asUint8List() as List<int>;
      final int offset = (15 * 40 + 26) * 4;
      expect(bytes[offset], 255);
      expect(bytes[offset + 1], 102);
      expect(bytes[offset + 2], 0);
      expect(bytes[offset + 3], 255);
    });
  });
}
