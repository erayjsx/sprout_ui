import 'dart:math' as math;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_haptics.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';

enum SeedWheelPickerSize { small, medium }

enum SeedWheelPickerValueChangeBehavior { auto, smooth }

typedef SeedWheelPickerIndexChangeCallback = void Function(
  int index,
  String value,
);

const double _wheelDimensionX4 = 16;
const int _wheelLoopBufferViewports = 12;
const int _wheelRecenterBufferViewports = 2;
const Duration _wheelAlignmentDuration = Duration(milliseconds: 160);
const double _wheelMediumItemHeight = 44;
const double _wheelSmallItemHeight = 36;
const double _wheelMediumHeight = 220;
const double _wheelSmallHeight = 180;
const double _wheelScrollFogFraction = 0.4;
const double _wheelFocusRingStrokeWidth = 2;
const ValueKey<String> _wheelIndicatorKey =
    ValueKey<String>('seed_wheel_picker_selection_indicator');
const ValueKey<String> _wheelFogTopKey =
    ValueKey<String>('seed_wheel_picker_scroll_fog_top');
const ValueKey<String> _wheelFogBottomKey =
    ValueKey<String>('seed_wheel_picker_scroll_fog_bottom');

class SeedWheelPickerOption {
  const SeedWheelPickerOption({
    required this.value,
    this.label,
    this.child,
    this.semanticLabel,
  }) : assert(
          label != null || child != null,
          'Provide either label or child.',
        );

  final String value;
  final String? label;
  final Widget? child;
  final String? semanticLabel;

  String get resolvedSemanticLabel => semanticLabel ?? label ?? value;
}

class SeedWheelPickerController extends ChangeNotifier {
  SeedWheelPickerController({
    int initialIndex = 0,
    String? initialValue,
  })  : _selectedIndex = initialIndex < 0 ? 0 : initialIndex,
        _selectedValue = initialValue;

  int _selectedIndex;
  String? _selectedValue;
  int? _requestedIndex;
  String? _requestedValue;
  bool _requestAnimate = false;

  int get selectedIndex => _selectedIndex;
  String? get selectedValue => _selectedValue;

  void jumpToIndex(int index) {
    _requestedIndex = index < 0 ? 0 : index;
    _requestedValue = null;
    _requestAnimate = false;
    _selectedIndex = _requestedIndex!;
    notifyListeners();
  }

  void jumpToValue(String value) {
    _requestedIndex = null;
    _requestedValue = value;
    _requestAnimate = false;
    _selectedValue = value;
    notifyListeners();
  }

  void animateToIndex(int index) {
    _requestedIndex = index < 0 ? 0 : index;
    _requestedValue = null;
    _requestAnimate = true;
    _selectedIndex = _requestedIndex!;
    notifyListeners();
  }

  void animateToValue(String value) {
    _requestedIndex = null;
    _requestedValue = value;
    _requestAnimate = true;
    _selectedValue = value;
    notifyListeners();
  }

  void _sync(int index, String value, {required bool notify}) {
    if (_selectedIndex == index && _selectedValue == value) {
      return;
    }
    _selectedIndex = index;
    _selectedValue = value;
    if (notify) {
      notifyListeners();
    }
  }

  void _clearRequest() {
    _requestedIndex = null;
    _requestedValue = null;
    _requestAnimate = false;
  }
}

class SeedWheelPickerColumn {
  const SeedWheelPickerColumn({
    this.id,
    required this.options,
    this.value,
    this.defaultValue,
    this.onValueChange,
    this.onIndexChange,
    this.loop = false,
    this.semanticLabel,
    this.controller,
    this.alignment = Alignment.center,
    this.width,
    this.valueChangeBehavior = SeedWheelPickerValueChangeBehavior.auto,
  }) : assert(width == null || width > 0, 'Column width must be positive.');

  final String? id;
  final List<SeedWheelPickerOption> options;
  final String? value;
  final String? defaultValue;
  final ValueChanged<String>? onValueChange;
  final SeedWheelPickerIndexChangeCallback? onIndexChange;
  final bool loop;
  final String? semanticLabel;
  final SeedWheelPickerController? controller;
  final Alignment alignment;
  final double? width;
  final SeedWheelPickerValueChangeBehavior valueChangeBehavior;
}

class SeedWheelPicker extends StatefulWidget {
  const SeedWheelPicker({
    super.key,
    required List<SeedWheelPickerOption> options,
    this.value,
    this.defaultValue,
    this.onValueChange,
    this.onIndexChange,
    this.controller,
    this.loop = false,
    this.size = SeedWheelPickerSize.medium,
    this.itemHeight,
    this.visibleItemCount = 5,
    this.height,
    this.width,
    this.disabled = false,
    this.readOnly = false,
    this.itemTextStyle,
    this.semanticLabel,
    this.columnSemanticLabel,
    this.alignment = Alignment.center,
    this.columnWidth,
    this.valueChangeBehavior = SeedWheelPickerValueChangeBehavior.auto,
    this.focusNode,
    this.autofocus = false,
  })  : assert(visibleItemCount > 0 && visibleItemCount % 2 == 1,
            'visibleItemCount must be a positive odd number.'),
        assert(itemHeight == null || itemHeight > 0,
            'itemHeight must be positive.'),
        assert(height == null || height > 0, 'height must be positive.'),
        assert(options.length > 0, 'Provide at least one option.'),
        assert(columnWidth == null || columnWidth > 0,
            'columnWidth must be positive.'),
        columns = null,
        options = options;

  const SeedWheelPicker.columns({
    super.key,
    required List<SeedWheelPickerColumn> columns,
    this.size = SeedWheelPickerSize.medium,
    this.itemHeight,
    this.visibleItemCount = 5,
    this.height,
    this.width,
    this.disabled = false,
    this.readOnly = false,
    this.itemTextStyle,
    this.semanticLabel,
  })  : assert(visibleItemCount > 0 && visibleItemCount % 2 == 1,
            'visibleItemCount must be a positive odd number.'),
        assert(itemHeight == null || itemHeight > 0,
            'itemHeight must be positive.'),
        assert(height == null || height > 0, 'height must be positive.'),
        columns = columns,
        options = null,
        value = null,
        defaultValue = null,
        onValueChange = null,
        onIndexChange = null,
        controller = null,
        loop = false,
        columnSemanticLabel = null,
        alignment = Alignment.center,
        columnWidth = null,
        valueChangeBehavior = SeedWheelPickerValueChangeBehavior.auto,
        focusNode = null,
        autofocus = false;

  final List<SeedWheelPickerOption>? options;
  final String? value;
  final String? defaultValue;
  final ValueChanged<String>? onValueChange;
  final SeedWheelPickerIndexChangeCallback? onIndexChange;
  final SeedWheelPickerController? controller;
  final bool loop;
  final SeedWheelPickerSize size;
  final double? itemHeight;
  final int visibleItemCount;
  final double? height;
  final double? width;
  final bool disabled;
  final bool readOnly;
  final TextStyle? itemTextStyle;
  final String? semanticLabel;
  final String? columnSemanticLabel;
  final Alignment alignment;
  final double? columnWidth;
  final SeedWheelPickerValueChangeBehavior valueChangeBehavior;
  final FocusNode? focusNode;
  final bool autofocus;
  final List<SeedWheelPickerColumn>? columns;

  @override
  State<SeedWheelPicker> createState() => _SeedWheelPickerState();
}

class _SeedWheelPickerState extends State<SeedWheelPicker> {
  double get _itemHeight =>
      widget.itemHeight ??
      (widget.size == SeedWheelPickerSize.small
          ? _wheelSmallItemHeight
          : _wheelMediumItemHeight);

  double get _defaultHeight => widget.size == SeedWheelPickerSize.small
      ? _wheelSmallHeight
      : _wheelMediumHeight;

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final double itemHeight = _itemHeight;
    final double resolvedHeight = widget.height ??
        (widget.visibleItemCount == 5 && widget.itemHeight == null
            ? _defaultHeight
            : itemHeight * widget.visibleItemCount);
    assert(
      resolvedHeight >= itemHeight,
      'Resolved picker height must be at least itemHeight.',
    );
    final double fogHeight = math.min(
      resolvedHeight * _wheelScrollFogFraction,
      itemHeight * 3,
    );
    final TextStyle baseItemTextStyle = widget.size == SeedWheelPickerSize.small
        ? SeedTypography.fromScale(7, weight: SeedTypography.medium)
        : SeedTypography.fromScale(10, weight: SeedTypography.medium);
    final TextStyle itemTextStyle = widget.itemTextStyle == null
        ? baseItemTextStyle
        : baseItemTextStyle.merge(widget.itemTextStyle);
    assert(
      widget.columns != null || widget.options != null,
      'Provide options or columns.',
    );
    final List<SeedWheelPickerColumn> resolvedColumns = widget.columns ??
        <SeedWheelPickerColumn>[
          SeedWheelPickerColumn(
            options: widget.options!,
            value: widget.value,
            defaultValue: widget.defaultValue,
            onValueChange: widget.onValueChange,
            onIndexChange: widget.onIndexChange,
            loop: widget.loop,
            semanticLabel: widget.columnSemanticLabel,
            controller: widget.controller,
            alignment: widget.alignment,
            width: widget.columnWidth,
            valueChangeBehavior: widget.valueChangeBehavior,
          ),
        ];
    final bool singleColumn = widget.columns == null;
    assert(resolvedColumns.isNotEmpty, 'Provide at least one column.');

    final Widget columnsRow = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int index = 0; index < resolvedColumns.length; index++)
          _SeedWheelColumnWidget(
            key: ValueKey<Object>(
              resolvedColumns[index].id ?? 'seed_wheel_column_$index',
            ),
            column: resolvedColumns[index],
            size: widget.size,
            itemHeight: itemHeight,
            rootHeight: resolvedHeight,
            visibleItemCount: widget.visibleItemCount,
            textStyle: itemTextStyle,
            disabled: widget.disabled,
            readOnly: widget.readOnly,
            focusNode: singleColumn ? widget.focusNode : null,
            autofocus: singleColumn ? widget.autofocus : false,
          ),
      ],
    );

    final Widget stack = Stack(
      clipBehavior: Clip.hardEdge,
      children: <Widget>[
        Positioned(
          left: _wheelDimensionX4,
          right: _wheelDimensionX4,
          top: (resolvedHeight - itemHeight) / 2,
          height: itemHeight,
          child: DecoratedBox(
            key: _wheelIndicatorKey,
            decoration: BoxDecoration(
              color: colors.bgNeutralWeak,
              borderRadius: BorderRadius.circular(radii.r2),
            ),
          ),
        ),
        Positioned.fill(child: columnsRow),
        if (fogHeight > 0) ...<Widget>[
          Positioned(
            key: _wheelFogTopKey,
            left: 0,
            right: 0,
            top: 0,
            height: fogHeight,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      colors.bgLayerFloating,
                      colors.bgLayerFloating.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            key: _wheelFogBottomKey,
            left: 0,
            right: 0,
            bottom: 0,
            height: fogHeight,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: <Color>[
                      colors.bgLayerFloating,
                      colors.bgLayerFloating.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      enabled: !widget.disabled,
      label: widget.semanticLabel,
      child: SizedBox(
        width: widget.width ?? double.infinity,
        height: resolvedHeight,
        child: ClipRRect(
          borderRadius: BorderRadius.zero,
          child: ColoredBox(
            color: colors.bgLayerFloating,
            child: stack,
          ),
        ),
      ),
    );
  }
}

class _SeedWheelColumnWidget extends StatefulWidget {
  const _SeedWheelColumnWidget({
    super.key,
    required this.column,
    required this.size,
    required this.itemHeight,
    required this.rootHeight,
    required this.visibleItemCount,
    required this.textStyle,
    required this.disabled,
    required this.readOnly,
    required this.focusNode,
    required this.autofocus,
  });

  final SeedWheelPickerColumn column;
  final SeedWheelPickerSize size;
  final double itemHeight;
  final double rootHeight;
  final int visibleItemCount;
  final TextStyle textStyle;
  final bool disabled;
  final bool readOnly;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<_SeedWheelColumnWidget> createState() => _SeedWheelColumnWidgetState();
}

class _SeedWheelColumnWidgetState extends State<_SeedWheelColumnWidget> {
  late ScrollController _scrollController;
  late String _uncontrolledValue;
  late int _visualPhysicalIndex;
  late int _lastSettledPhysicalIndex;
  late int _lastLogicalIndex;
  FocusNode? _ownedFocusNode;
  bool _isAligning = false;
  bool _isSyncing = false;
  bool _suppressScrollHandling = false;
  bool _pointerDown = false;
  bool _shouldNotifyIndexChange = false;
  bool _userScrolling = false;
  bool _focused = false;
  bool _focusVisible = false;
  bool _syncingController = false;

  List<SeedWheelPickerOption> get _options => widget.column.options;

  int get _optionCount => _options.length;

  bool get _shouldLoop => widget.column.loop && _optionCount > 1;

  int get _sideCycleCount {
    if (_optionCount <= 1) {
      return 0;
    }
    return (_wheelLoopBufferViewports * widget.visibleItemCount / _optionCount)
        .ceil();
  }

  int get _physicalOptionCount {
    if (!_shouldLoop) {
      return _optionCount;
    }
    return _optionCount * (_sideCycleCount * 2 + 1);
  }

  String get _resolvedValue {
    final String? controlledValue = widget.column.value;
    if (controlledValue != null &&
        _options.any((SeedWheelPickerOption option) =>
            option.value == controlledValue)) {
      return controlledValue;
    }
    if (_options.any(
        (SeedWheelPickerOption option) => option.value == _uncontrolledValue)) {
      return _uncontrolledValue;
    }
    return _options.first.value;
  }

  int get _resolvedLogicalIndex {
    final int index = _options.indexWhere(
        (SeedWheelPickerOption option) => option.value == _resolvedValue);
    return index < 0 ? 0 : index;
  }

  int _toLogicalIndex(int physicalIndex) {
    if (_optionCount == 0) {
      return -1;
    }
    return ((physicalIndex % _optionCount) + _optionCount) % _optionCount;
  }

  int _centralPhysicalIndex(int logicalIndex) {
    if (!_shouldLoop) {
      return logicalIndex;
    }
    return _sideCycleCount * _optionCount + logicalIndex;
  }

  int _clampPhysicalIndex(int index) {
    return index.clamp(0, math.max(_physicalOptionCount - 1, 0));
  }

  double get _centerOffset => (widget.rootHeight - widget.itemHeight) / 2;

  int _nearestPhysicalIndex() {
    if (!_scrollController.hasClients) {
      return _visualPhysicalIndex;
    }
    final int nearest = (_scrollController.offset / widget.itemHeight).round();
    return _clampPhysicalIndex(nearest);
  }

  int _initialLogicalIndex() {
    final String? controlledValue = widget.column.value;
    if (controlledValue != null) {
      final int index = _options.indexWhere(
          (SeedWheelPickerOption option) => option.value == controlledValue);
      if (index >= 0) {
        return index;
      }
    }
    final String? defaultValue = widget.column.defaultValue;
    if (defaultValue != null) {
      final int index = _options.indexWhere(
          (SeedWheelPickerOption option) => option.value == defaultValue);
      if (index >= 0) {
        return index;
      }
    }
    final SeedWheelPickerController? controller = widget.column.controller;
    if (controller != null) {
      final String? controllerValue = controller.selectedValue;
      if (controllerValue != null) {
        final int index = _options.indexWhere(
            (SeedWheelPickerOption option) => option.value == controllerValue);
        if (index >= 0) {
          return index;
        }
      }
      if (controller.selectedIndex >= 0 &&
          controller.selectedIndex < _optionCount) {
        return controller.selectedIndex;
      }
    }
    return 0;
  }

  @override
  void initState() {
    super.initState();
    assert(widget.column.options.isNotEmpty, 'Provide at least one option.');
    if (widget.focusNode == null) {
      _ownedFocusNode = FocusNode();
    }
    final int initialLogical = _initialLogicalIndex();
    _uncontrolledValue = _options[initialLogical].value;
    final int initialPhysical = _centralPhysicalIndex(initialLogical);
    _visualPhysicalIndex = initialPhysical;
    _lastSettledPhysicalIndex = initialPhysical;
    _lastLogicalIndex = initialLogical;
    _scrollController = ScrollController(
      initialScrollOffset: initialPhysical * widget.itemHeight,
    );
    final SeedWheelPickerController? controller = widget.column.controller;
    if (controller != null) {
      controller._sync(initialLogical, _uncontrolledValue, notify: false);
      controller.addListener(_handleControllerChanged);
    }
  }

  @override
  void didUpdateWidget(covariant _SeedWheelColumnWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.column.controller != widget.column.controller) {
      oldWidget.column.controller?.removeListener(_handleControllerChanged);
      final SeedWheelPickerController? controller = widget.column.controller;
      controller?.addListener(_handleControllerChanged);
      if (controller != null) {
        controller._sync(
          _resolvedLogicalIndex,
          _resolvedValue,
          notify: false,
        );
      }
    }
    final bool optionsChanged =
        !_sameOptions(oldWidget.column.options, widget.column.options);
    final bool geometryChanged = oldWidget.itemHeight != widget.itemHeight ||
        oldWidget.visibleItemCount != widget.visibleItemCount ||
        oldWidget.column.loop != widget.column.loop ||
        oldWidget.rootHeight != widget.rootHeight;
    final bool valueChanged = oldWidget.column.value != widget.column.value;
    if (optionsChanged) {
      if (widget.column.value == null &&
          !widget.column.options.any((SeedWheelPickerOption option) =>
              option.value == _uncontrolledValue)) {
        _uncontrolledValue = widget.column.options.first.value;
      }
    }
    if (optionsChanged || geometryChanged || valueChanged) {
      final bool animate = valueChanged &&
          widget.column.valueChangeBehavior ==
              SeedWheelPickerValueChangeBehavior.smooth;
      _scheduleSyncFromWidget(
        animate: animate,
        force: optionsChanged || geometryChanged,
      );
    }
  }

  @override
  void dispose() {
    widget.column.controller?.removeListener(_handleControllerChanged);
    _scrollController.dispose();
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  bool _sameOptions(
    List<SeedWheelPickerOption> oldOptions,
    List<SeedWheelPickerOption> newOptions,
  ) {
    if (identical(oldOptions, newOptions)) {
      return true;
    }
    if (oldOptions.length != newOptions.length) {
      return false;
    }
    for (int index = 0; index < oldOptions.length; index++) {
      final SeedWheelPickerOption oldOption = oldOptions[index];
      final SeedWheelPickerOption newOption = newOptions[index];
      if (oldOption.value != newOption.value ||
          oldOption.label != newOption.label ||
          oldOption.semanticLabel != newOption.semanticLabel ||
          !identical(oldOption.child, newOption.child)) {
        return false;
      }
    }
    return true;
  }

  void _scheduleSyncFromWidget({
    required bool animate,
    required bool force,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (_pointerDown || _isAligning || _isSyncing) {
        return;
      }
      final int logicalIndex = _resolvedLogicalIndex;
      if (!force && logicalIndex == _lastLogicalIndex) {
        return;
      }
      _syncToLogical(logicalIndex, animate: animate);
    });
  }

  Future<void> _syncToLogical(
    int logicalIndex, {
    required bool animate,
  }) async {
    if (!mounted || _optionCount == 0) {
      return;
    }
    final int targetPhysical = _centralPhysicalIndex(logicalIndex);
    final double targetOffset = targetPhysical * widget.itemHeight;
    _isSyncing = true;
    _shouldNotifyIndexChange = false;
    _userScrolling = false;
    if (_scrollController.hasClients) {
      final ScrollPosition position = _scrollController.position;
      final double clampedOffset = targetOffset.clamp(
          position.minScrollExtent, position.maxScrollExtent);
      final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
      if (animate &&
          !reduceMotion &&
          (position.pixels - clampedOffset).abs() > 0.5) {
        try {
          await _scrollController.animateTo(
            clampedOffset,
            duration: _wheelAlignmentDuration,
            curve: Curves.easeOutCubic,
          );
        } catch (_) {
          return;
        }
      } else if ((position.pixels - clampedOffset).abs() > 0.5) {
        _setOffsetSilently(clampedOffset);
      }
    }
    if (!mounted) {
      return;
    }
    _visualPhysicalIndex = targetPhysical;
    _lastSettledPhysicalIndex = targetPhysical;
    _lastLogicalIndex = logicalIndex;
    if (widget.column.value == null) {
      _uncontrolledValue = _options[logicalIndex].value;
    }
    _syncController(logicalIndex, _options[logicalIndex].value);
    _isSyncing = false;
    setState(() {});
  }

  void _setOffsetSilently(double targetOffset) {
    if (!_scrollController.hasClients) {
      return;
    }
    final ScrollPosition position = _scrollController.position;
    _suppressScrollHandling = true;
    try {
      _scrollController.jumpTo(
        targetOffset.clamp(position.minScrollExtent, position.maxScrollExtent),
      );
    } finally {
      _suppressScrollHandling = false;
    }
  }

  void _syncController(int index, String value) {
    final SeedWheelPickerController? controller = widget.column.controller;
    if (controller == null) {
      return;
    }
    _syncingController = true;
    controller._sync(index, value, notify: true);
    _syncingController = false;
  }

  void _handleControllerChanged() {
    if (_syncingController) {
      return;
    }
    final SeedWheelPickerController? controller = widget.column.controller;
    if (controller == null) {
      return;
    }
    final int? requestedIndex = controller._requestedIndex;
    final String? requestedValue = controller._requestedValue;
    final bool animate = controller._requestAnimate;
    if (requestedIndex == null && requestedValue == null) {
      return;
    }
    controller._clearRequest();
    int logicalIndex = _resolvedLogicalIndex;
    if (requestedValue != null) {
      final int found = _options.indexWhere(
          (SeedWheelPickerOption option) => option.value == requestedValue);
      if (found >= 0) {
        logicalIndex = found;
      }
    } else if (requestedIndex != null) {
      logicalIndex = requestedIndex.clamp(0, _optionCount - 1);
    }
    _moveFromController(logicalIndex, animate: animate);
  }

  Future<void> _moveFromController(
    int logicalIndex, {
    required bool animate,
  }) async {
    if (!mounted) {
      return;
    }
    final int targetPhysical = _centralPhysicalIndex(logicalIndex);
    final double targetOffset = targetPhysical * widget.itemHeight;
    _isSyncing = true;
    _shouldNotifyIndexChange = false;
    _userScrolling = false;
    if (_scrollController.hasClients) {
      final ScrollPosition position = _scrollController.position;
      final double clampedOffset = targetOffset.clamp(
          position.minScrollExtent, position.maxScrollExtent);
      final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
      if (animate &&
          !reduceMotion &&
          (position.pixels - clampedOffset).abs() > 0.5) {
        try {
          await _scrollController.animateTo(
            clampedOffset,
            duration: _wheelAlignmentDuration,
            curve: Curves.easeOutCubic,
          );
        } catch (_) {
          return;
        }
      } else if ((position.pixels - clampedOffset).abs() > 0.5) {
        _setOffsetSilently(clampedOffset);
      }
    }
    if (!mounted) {
      return;
    }
    _isSyncing = false;
    _visualPhysicalIndex = targetPhysical;
    _lastSettledPhysicalIndex = targetPhysical;
    _finishSettle(
      targetPhysical,
      notifyValue: true,
      haptic: false,
    );
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0) {
      return false;
    }
    if (_suppressScrollHandling || _isSyncing) {
      return false;
    }
    if (notification is ScrollStartNotification) {
      if (notification.dragDetails != null && !_isAligning) {
        _userScrolling = true;
        _shouldNotifyIndexChange = true;
      }
      return false;
    }
    if (notification is ScrollUpdateNotification) {
      final int nearest = _nearestPhysicalIndex();
      if (!_isAligning) {
        if (notification.dragDetails != null ||
            notification.scrollDelta != null) {
          _userScrolling = true;
          _shouldNotifyIndexChange = true;
        }
      }
      _updateVisualSelection(
        nearest,
        notify: _shouldNotifyIndexChange && !_isAligning
            ? true
            : _shouldNotifyIndexChange,
      );
      return false;
    }
    if (notification is ScrollEndNotification) {
      if (_isAligning || _pointerDown || !_userScrolling) {
        return false;
      }
      _settleFromScroll();
      return false;
    }
    if (notification is OverscrollNotification) {
      return false;
    }
    return false;
  }

  void _updateVisualSelection(
    int physicalIndex, {
    required bool notify,
  }) {
    final int clamped = _clampPhysicalIndex(physicalIndex);
    if (clamped == _visualPhysicalIndex) {
      return;
    }
    final int previous = _visualPhysicalIndex;
    if (notify && _optionCount > 0) {
      final int direction = clamped > previous ? 1 : -1;
      if (direction > 0) {
        for (int index = previous + 1; index <= clamped; index++) {
          final int logical = _toLogicalIndex(index);
          if (logical >= 0 && logical < _optionCount) {
            widget.column.onIndexChange?.call(logical, _options[logical].value);
          }
        }
      } else {
        for (int index = previous - 1; index >= clamped; index--) {
          final int logical = _toLogicalIndex(index);
          if (logical >= 0 && logical < _optionCount) {
            widget.column.onIndexChange?.call(logical, _options[logical].value);
          }
        }
      }
    }
    if (mounted) {
      setState(() {
        _visualPhysicalIndex = clamped;
      });
    } else {
      _visualPhysicalIndex = clamped;
    }
  }

  void _settleFromScroll() {
    if (!mounted || _isAligning || _isSyncing || _pointerDown) {
      return;
    }
    _userScrolling = false;
    if (widget.disabled || widget.readOnly) {
      final int target = _centralPhysicalIndex(_resolvedLogicalIndex);
      _isAligning = true;
      _setOffsetSilently(target * widget.itemHeight);
      _isAligning = false;
      _visualPhysicalIndex = target;
      _lastSettledPhysicalIndex = target;
      _shouldNotifyIndexChange = false;
      if (mounted) {
        setState(() {});
      }
      return;
    }
    final int nearest = _nearestPhysicalIndex();
    _alignToPhysical(
      nearest,
      animate: true,
      notifyValue: true,
      haptic: true,
    );
  }

  Future<void> _alignToPhysical(
    int physicalIndex, {
    required bool animate,
    required bool notifyValue,
    required bool haptic,
  }) async {
    if (!mounted || _isAligning) {
      return;
    }
    final int target = _clampPhysicalIndex(physicalIndex);
    final double targetOffset = target * widget.itemHeight;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool shouldAnimate = animate && !reduceMotion;
    _isAligning = true;
    if (_scrollController.hasClients) {
      final ScrollPosition position = _scrollController.position;
      final double clampedOffset = targetOffset.clamp(
          position.minScrollExtent, position.maxScrollExtent);
      if (shouldAnimate && (position.pixels - clampedOffset).abs() > 0.5) {
        try {
          await _scrollController.animateTo(
            clampedOffset,
            duration: _wheelAlignmentDuration,
            curve: Curves.easeOutCubic,
          );
        } catch (_) {
          _isAligning = false;
          return;
        }
      } else if ((position.pixels - clampedOffset).abs() > 0.5) {
        _setOffsetSilently(clampedOffset);
      }
    }
    if (!mounted) {
      _isAligning = false;
      return;
    }
    _isAligning = false;
    _updateVisualSelection(target, notify: false);
    _finishSettle(target, notifyValue: notifyValue, haptic: haptic);
  }

  void _finishSettle(
    int physicalIndex, {
    required bool notifyValue,
    required bool haptic,
  }) {
    if (!mounted) {
      return;
    }
    final int clamped = _clampPhysicalIndex(physicalIndex);
    final int logical = _toLogicalIndex(clamped);
    final String value = _options[logical].value;
    final String previousValue = _resolvedValue;
    final bool changed = value != previousValue;
    _userScrolling = false;
    if (changed) {
      if (widget.column.value == null) {
        _uncontrolledValue = value;
      }
      _lastLogicalIndex = logical;
    }
    int resolvedPhysical = clamped;
    if (_shouldLoop) {
      final int boundary =
          widget.visibleItemCount * _wheelRecenterBufferViewports;
      final int central = _centralPhysicalIndex(logical);
      if ((clamped <= boundary ||
              clamped >= _physicalOptionCount - 1 - boundary) &&
          clamped != central) {
        _setOffsetSilently(central * widget.itemHeight);
        resolvedPhysical = central;
      }
    }
    _lastSettledPhysicalIndex = resolvedPhysical;
    _visualPhysicalIndex = resolvedPhysical;
    final int resolvedLogical = _toLogicalIndex(resolvedPhysical);
    _lastLogicalIndex = resolvedLogical;
    _syncController(resolvedLogical, _options[resolvedLogical].value);
    _shouldNotifyIndexChange = false;
    if (changed && notifyValue) {
      if (haptic) {
        SeedHaptics.selection();
      }
      widget.column.onValueChange?.call(value);
    }
    setState(() {});
    if (widget.column.value != null && changed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _pointerDown || _isAligning || _isSyncing) {
          return;
        }
        final String? controlled = widget.column.value;
        if (controlled == null) {
          return;
        }
        final int controlledIndex = _options.indexWhere(
            (SeedWheelPickerOption option) => option.value == controlled);
        if (controlledIndex >= 0 && controlledIndex != _lastLogicalIndex) {
          _syncToLogical(controlledIndex, animate: false);
        }
      });
    }
  }

  void _handleItemTap(int physicalIndex) {
    if (widget.disabled || widget.readOnly) {
      return;
    }
    _shouldNotifyIndexChange = true;
    _alignToPhysical(
      physicalIndex,
      animate: true,
      notifyValue: true,
      haptic: true,
    );
  }

  void _handleMove(int delta) {
    if (widget.disabled || widget.readOnly || _optionCount == 0) {
      return;
    }
    final int currentLogical = _resolvedLogicalIndex;
    int targetLogical = currentLogical + delta;
    int currentPhysical = _lastSettledPhysicalIndex;
    if (_shouldLoop) {
      targetLogical = _toLogicalIndex(targetLogical);
    } else {
      targetLogical = targetLogical.clamp(0, _optionCount - 1);
    }
    if (targetLogical == currentLogical && !_shouldLoop) {
      return;
    }
    int targetPhysical;
    if (_shouldLoop) {
      int diff = targetLogical - currentLogical;
      if (diff > _optionCount ~/ 2) {
        diff -= _optionCount;
      } else if (diff < -(_optionCount ~/ 2)) {
        diff += _optionCount;
      }
      if (targetLogical == 0 && currentLogical == _optionCount - 1) {
        diff = 1;
      } else if (targetLogical == _optionCount - 1 && currentLogical == 0) {
        diff = -1;
      }
      targetPhysical = _clampPhysicalIndex(currentPhysical + diff);
      final int boundary =
          widget.visibleItemCount * _wheelRecenterBufferViewports;
      if (targetPhysical <= boundary ||
          targetPhysical >= _physicalOptionCount - 1 - boundary) {
        targetPhysical = _centralPhysicalIndex(targetLogical);
      }
    } else {
      targetPhysical = targetLogical;
    }
    _shouldNotifyIndexChange = true;
    _alignToPhysical(
      targetPhysical,
      animate: true,
      notifyValue: true,
      haptic: true,
    );
  }

  void _handleEdge({required bool end}) {
    if (widget.disabled || widget.readOnly || _optionCount == 0) {
      return;
    }
    final int targetLogical = end ? _optionCount - 1 : 0;
    final int currentLogical = _resolvedLogicalIndex;
    if (targetLogical == currentLogical) {
      return;
    }
    final int currentPhysical = _lastSettledPhysicalIndex;
    int targetPhysical;
    if (_shouldLoop) {
      int diff = targetLogical - currentLogical;
      if (diff > _optionCount ~/ 2) {
        diff -= _optionCount;
      } else if (diff < -(_optionCount ~/ 2)) {
        diff += _optionCount;
      }
      targetPhysical = _clampPhysicalIndex(currentPhysical + diff);
      final int boundary =
          widget.visibleItemCount * _wheelRecenterBufferViewports;
      if (targetPhysical <= boundary ||
          targetPhysical >= _physicalOptionCount - 1 - boundary) {
        targetPhysical = _centralPhysicalIndex(targetLogical);
      }
    } else {
      targetPhysical = targetLogical;
    }
    _shouldNotifyIndexChange = true;
    _alignToPhysical(
      targetPhysical,
      animate: true,
      notifyValue: true,
      haptic: true,
    );
  }

  String _semanticValue() {
    if (_optionCount == 0) {
      return '';
    }
    final SeedWheelPickerOption option = _options[_resolvedLogicalIndex];
    return option.resolvedSemanticLabel;
  }

  String _semanticNeighborValue(int delta) {
    if (_optionCount == 0) {
      return '';
    }
    final int current = _resolvedLogicalIndex;
    final int target = _shouldLoop
        ? _toLogicalIndex(current + delta)
        : (current + delta).clamp(0, _optionCount - 1);
    return _options[target].resolvedSemanticLabel;
  }

  double _measureTextWidth(
    BuildContext context,
    String text,
    TextStyle style,
  ) {
    final TextPainter painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    return painter.width;
  }

  double _measureLabelWidth(
    BuildContext context,
    SeedWheelPickerOption option,
    TextStyle style,
  ) {
    final String? label = option.label;
    if (label != null) {
      return _measureTextWidth(context, label, style);
    }
    final Widget? child = option.child;
    if (child is Text) {
      final String? text = child.data ?? child.textSpan?.toPlainText();
      if (text != null) {
        return _measureTextWidth(
          context,
          text,
          child.style == null ? style : style.merge(child.style),
        );
      }
    }
    if (child is Icon) {
      return child.size ?? 24;
    }
    return 24;
  }

  double _resolveColumnWidth(BuildContext context, TextStyle baseStyle) {
    final double? explicitWidth = widget.column.width;
    if (explicitWidth != null) {
      return explicitWidth;
    }
    double maxLabelWidth = 0;
    for (final SeedWheelPickerOption option in _options) {
      maxLabelWidth = math.max(
        maxLabelWidth,
        _measureLabelWidth(context, option, baseStyle),
      );
    }
    return math.max(maxLabelWidth + _wheelDimensionX4 * 2, 40);
  }

  Widget _buildLabel(
    SeedWheelPickerOption option,
    TextStyle style,
  ) {
    final Widget? child = option.child;
    if (child != null) {
      return DefaultTextStyle(
        style: style,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        child: IconTheme(
          data: IconThemeData(color: style.color, size: 24),
          child: child,
        ),
      );
    }
    return Text(
      option.label!,
      style: style,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
    );
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final TextStyle baseStyle = widget.textStyle;
    final double columnWidth = _resolveColumnWidth(context, baseStyle);
    final bool interactive = !widget.disabled && !widget.readOnly;
    final FocusNode? focusNode = widget.focusNode ?? _ownedFocusNode;
    final int physicalCount = _physicalOptionCount;
    final String semanticValue = _semanticValue();
    final String increasedValue = _semanticNeighborValue(1);
    final String decreasedValue = _semanticNeighborValue(-1);

    final Widget listView = ListView.builder(
      controller: _scrollController,
      physics: widget.disabled || widget.readOnly
          ? const NeverScrollableScrollPhysics()
          : const ClampingScrollPhysics(),
      padding: EdgeInsets.symmetric(vertical: _centerOffset),
      itemExtent: widget.itemHeight,
      scrollCacheExtent: const ScrollCacheExtent.pixels(0),
      itemCount: physicalCount,
      itemBuilder: (BuildContext context, int physicalIndex) {
        final int logicalIndex = _toLogicalIndex(physicalIndex);
        final SeedWheelPickerOption option = _options[logicalIndex];
        final bool isSelected = physicalIndex == _visualPhysicalIndex;
        final Color itemColor = widget.disabled
            ? colors.fgDisabled
            : isSelected
                ? colors.fgNeutral
                : colors.fgDisabled;
        final TextStyle itemStyle = baseStyle.copyWith(color: itemColor);
        final Widget label = _buildLabel(option, itemStyle);
        final Widget content = SizedBox(
          width: columnWidth,
          height: widget.itemHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _wheelDimensionX4),
            child: Align(
              alignment: widget.column.alignment,
              child: label,
            ),
          ),
        );
        final Widget decorated = isSelected && _focusVisible && !widget.disabled
            ? DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radii.r2),
                  border: Border.all(
                    color: colors.strokeFocusRing,
                    width: _wheelFocusRingStrokeWidth,
                  ),
                ),
                child: content,
              )
            : content;
        return ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: interactive ? () => _handleItemTap(physicalIndex) : null,
            child: decorated,
          ),
        );
      },
    );

    final Widget scrollable = NotificationListener<ScrollNotification>(
      onNotification: _handleScrollNotification,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (PointerDownEvent event) {
          if (!interactive) {
            return;
          }
          _pointerDown = true;
          _shouldNotifyIndexChange = true;
        },
        onPointerUp: (PointerUpEvent event) {
          _pointerDown = false;
        },
        onPointerCancel: (PointerCancelEvent event) {
          _pointerDown = false;
        },
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            scrollbars: false,
            overscroll: false,
          ),
          child: listView,
        ),
      ),
    );

    final Widget focusable = FocusableActionDetector(
      focusNode: focusNode,
      autofocus: widget.autofocus,
      enabled: !widget.disabled,
      includeFocusSemantics: false,
      mouseCursor: widget.disabled || widget.readOnly
          ? SystemMouseCursors.basic
          : SystemMouseCursors.grab,
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowUp): _WheelMoveIntent(-1),
        SingleActivator(LogicalKeyboardKey.arrowDown): _WheelMoveIntent(1),
        SingleActivator(LogicalKeyboardKey.home): _WheelEdgeIntent(end: false),
        SingleActivator(LogicalKeyboardKey.end): _WheelEdgeIntent(end: true),
      },
      actions: <Type, Action<Intent>>{
        _WheelMoveIntent: CallbackAction<_WheelMoveIntent>(
          onInvoke: (_WheelMoveIntent intent) {
            _handleMove(intent.delta);
            return null;
          },
        ),
        _WheelEdgeIntent: CallbackAction<_WheelEdgeIntent>(
          onInvoke: (_WheelEdgeIntent intent) {
            _handleEdge(end: intent.end);
            return null;
          },
        ),
      },
      onShowFocusHighlight: (bool value) {
        if (_focusVisible != value) {
          setState(() {
            _focusVisible = value;
          });
        }
      },
      onFocusChange: (bool focused) {
        if (_focused != focused || (!focused && _focusVisible)) {
          setState(() {
            _focused = focused;
            if (!focused) {
              _focusVisible = false;
            }
          });
        }
      },
      child: scrollable,
    );

    return SizedBox(
      width: columnWidth,
      child: Semantics(
        container: true,
        enabled: !widget.disabled,
        readOnly: widget.readOnly,
        focused: _focused,
        label: widget.column.semanticLabel,
        value: semanticValue,
        increasedValue: increasedValue,
        decreasedValue: decreasedValue,
        onIncrease:
            widget.disabled || widget.readOnly ? null : () => _handleMove(1),
        onDecrease:
            widget.disabled || widget.readOnly ? null : () => _handleMove(-1),
        child: focusable,
      ),
    );
  }
}

class _WheelMoveIntent extends Intent {
  const _WheelMoveIntent(this.delta);

  final int delta;
}

class _WheelEdgeIntent extends Intent {
  const _WheelEdgeIntent({required this.end});

  final bool end;
}
