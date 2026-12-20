import 'package:material_ui/material_ui.dart';

import 'seed_wheel_picker.dart';

enum _SeedTimeColumn { period, hour, minute }

const int _timePickerMinutesPerDay = 24 * 60;
const double _timePickerHeight = 220;
const double _timePickerItemHeight = 44;
const int _timePickerVisibleItemCount = 5;

class SeedTimePicker extends StatefulWidget {
  const SeedTimePicker({
    super.key,
    TimeOfDay? value,
    TimeOfDay? defaultValue,
    this.onValueChange,
    this.minuteStep = 5,
    this.use24HourFormat = false,
    this.locale = 'ko-KR',
    TimeOfDay? minTime,
    TimeOfDay? maxTime,
    this.disabled = false,
    this.semanticLabel,
    this.periodSemanticLabel,
    this.hourSemanticLabel,
    this.minuteSemanticLabel,
    this.width,
  })  : assert(
          minuteStep == 1 ||
              minuteStep == 5 ||
              minuteStep == 10 ||
              minuteStep == 15 ||
              minuteStep == 30,
          'minuteStep must be 1, 5, 10, 15, or 30.',
        ),
        assert(width == null || width > 0, 'width must be positive.'),
        value = value,
        defaultValue = defaultValue,
        minTime = minTime,
        maxTime = maxTime;

  final TimeOfDay? value;
  final TimeOfDay? defaultValue;
  final ValueChanged<TimeOfDay>? onValueChange;
  final int minuteStep;
  final bool use24HourFormat;
  final String locale;
  final TimeOfDay? minTime;
  final TimeOfDay? maxTime;
  final bool disabled;
  final String? semanticLabel;
  final String? periodSemanticLabel;
  final String? hourSemanticLabel;
  final String? minuteSemanticLabel;
  final double? width;

  @override
  State<SeedTimePicker> createState() => _SeedTimePickerState();
}

class _SeedTimePickerState extends State<SeedTimePicker> {
  late TimeOfDay _uncontrolledValue;

  int get _minMinutes => widget.minTime == null
      ? 0
      : widget.minTime!.hour * 60 + widget.minTime!.minute;

  int get _maxMinutes => widget.maxTime == null
      ? _timePickerMinutesPerDay - 1
      : widget.maxTime!.hour * 60 + widget.maxTime!.minute;

  TimeOfDay get _currentValue => _normalize(widget.value ?? _uncontrolledValue);

  void _validateTime(TimeOfDay? time, String name) {
    if (time == null) {
      return;
    }
    if (time.hour < 0 ||
        time.hour > 23 ||
        time.minute < 0 ||
        time.minute > 59) {
      throw RangeError('$name must have hour 0..23 and minute 0..59.');
    }
  }

  void _validateConfiguration() {
    _validateTime(widget.value, 'value');
    _validateTime(widget.defaultValue, 'defaultValue');
    _validateTime(widget.minTime, 'minTime');
    _validateTime(widget.maxTime, 'maxTime');
    if (widget.minTime != null && widget.maxTime != null) {
      final int min = widget.minTime!.hour * 60 + widget.minTime!.minute;
      final int max = widget.maxTime!.hour * 60 + widget.maxTime!.minute;
      if (min > max) {
        throw RangeError('minTime must not be later than maxTime.');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _validateConfiguration();
    _uncontrolledValue = _normalize(
      widget.defaultValue ?? const TimeOfDay(hour: 0, minute: 0),
    );
  }

  @override
  void didUpdateWidget(covariant SeedTimePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    _validateConfiguration();
    final bool constraintsChanged = oldWidget.minuteStep != widget.minuteStep ||
        oldWidget.minTime != widget.minTime ||
        oldWidget.maxTime != widget.maxTime;
    if (constraintsChanged) {
      _uncontrolledValue = _normalize(_uncontrolledValue);
    }
  }

  TimeOfDay _normalize(TimeOfDay raw) {
    final int step = widget.minuteStep;
    final int rawTotal = raw.hour * 60 + raw.minute;
    int rounded = (rawTotal / step).round() * step;
    rounded = rounded % _timePickerMinutesPerDay;
    if (rounded < 0) {
      rounded += _timePickerMinutesPerDay;
    }
    final int min = _minMinutes;
    final int max = _maxMinutes;
    if (rounded < min) {
      int candidate = ((min + step - 1) ~/ step) * step;
      if (candidate > max) {
        candidate = (max ~/ step) * step;
      }
      if (candidate < min) {
        candidate = min;
      }
      rounded = candidate;
    } else if (rounded > max) {
      int candidate = (max ~/ step) * step;
      if (candidate < min) {
        candidate = ((min + step - 1) ~/ step) * step;
      }
      if (candidate > max) {
        candidate = max;
      }
      rounded = candidate;
    }
    return TimeOfDay(hour: rounded ~/ 60, minute: rounded % 60);
  }

  String _language() {
    return widget.locale.replaceAll('_', '-').split('-').first.toLowerCase();
  }

  _SeedTimeLabels _labels() {
    switch (_language()) {
      case 'ko':
        return const _SeedTimeLabels(
          root: '\uC2DC\uAC04 \uC120\uD0DD',
          period: '\uC624\uC804/\uC624\uD6C4',
          hour: '\uC2DC',
          minute: '\uBD84',
          am: '\uC624\uC804',
          pm: '\uC624\uD6C4',
        );
      case 'ja':
        return const _SeedTimeLabels(
          root: '\u6642\u523B\u3092\u9078\u629E',
          period: '\u5348\u524D/\u5348\u5F8C',
          hour: '\u6642',
          minute: '\u5206',
          am: '\u5348\u524D',
          pm: '\u5348\u5F8C',
        );
      default:
        return const _SeedTimeLabels(
          root: 'Select time',
          period: 'AM/PM',
          hour: 'Hour',
          minute: 'Minute',
          am: 'AM',
          pm: 'PM',
        );
    }
  }

  List<_SeedTimeColumn> _columnOrder() {
    if (widget.use24HourFormat) {
      return const <_SeedTimeColumn>[
        _SeedTimeColumn.hour,
        _SeedTimeColumn.minute,
      ];
    }
    final String language = _language();
    if (language == 'ko' || language == 'ja') {
      return const <_SeedTimeColumn>[
        _SeedTimeColumn.period,
        _SeedTimeColumn.hour,
        _SeedTimeColumn.minute,
      ];
    }
    return const <_SeedTimeColumn>[
      _SeedTimeColumn.hour,
      _SeedTimeColumn.minute,
      _SeedTimeColumn.period,
    ];
  }

  String _periodOf(int hour) => hour < 12 ? 'am' : 'pm';

  int _displayHour(int hour) {
    final int value = hour % 12;
    return value == 0 ? 12 : value;
  }

  int _hourFromPeriod(int displayHour, String period) {
    if (displayHour == 12) {
      return period == 'am' ? 0 : 12;
    }
    return period == 'am' ? displayHour : displayHour + 12;
  }

  List<SeedWheelPickerOption> _periodOptions(_SeedTimeLabels labels) {
    return <SeedWheelPickerOption>[
      SeedWheelPickerOption(
        value: 'am',
        label: labels.am,
        semanticLabel: labels.am,
      ),
      SeedWheelPickerOption(
        value: 'pm',
        label: labels.pm,
        semanticLabel: labels.pm,
      ),
    ];
  }

  List<SeedWheelPickerOption> _hourOptions() {
    if (widget.use24HourFormat) {
      return <SeedWheelPickerOption>[
        for (int hour = 0; hour < 24; hour++)
          SeedWheelPickerOption(
            value: '$hour',
            label: '$hour',
            semanticLabel: '$hour',
          ),
      ];
    }
    return <SeedWheelPickerOption>[
      for (int hour = 1; hour <= 12; hour++)
        SeedWheelPickerOption(
          value: '$hour',
          label: '$hour',
          semanticLabel: '$hour',
        ),
    ];
  }

  List<SeedWheelPickerOption> _minuteOptions(int currentMinute) {
    final List<int> values = <int>[
      for (int minute = 0; minute < 60; minute += widget.minuteStep) minute,
    ];
    if (!values.contains(currentMinute)) {
      values.add(currentMinute);
      values.sort();
    }
    return <SeedWheelPickerOption>[
      for (final int minute in values)
        SeedWheelPickerOption(
          value: '$minute',
          label: minute.toString().padLeft(2, '0'),
          semanticLabel: minute.toString().padLeft(2, '0'),
        ),
    ];
  }

  void _commit(TimeOfDay candidate) {
    final TimeOfDay current = _currentValue;
    final TimeOfDay next = _normalize(candidate);
    if (next.hour == current.hour && next.minute == current.minute) {
      return;
    }
    if (widget.value == null) {
      setState(() {
        _uncontrolledValue = next;
      });
    }
    widget.onValueChange?.call(next);
  }

  void _handlePeriodChange(String period) {
    if (widget.disabled) {
      return;
    }
    final TimeOfDay current = _currentValue;
    if (_periodOf(current.hour) == period) {
      return;
    }
    final int nextHour = period == 'am'
        ? (current.hour >= 12 ? current.hour - 12 : current.hour)
        : (current.hour < 12 ? current.hour + 12 : current.hour);
    _commit(TimeOfDay(hour: nextHour, minute: current.minute));
  }

  void _handleHourChange(String value) {
    if (widget.disabled) {
      return;
    }
    final int? hour = int.tryParse(value);
    if (hour == null) {
      return;
    }
    final TimeOfDay current = _currentValue;
    if (widget.use24HourFormat) {
      if (hour < 0 || hour > 23) {
        return;
      }
      _commit(TimeOfDay(hour: hour, minute: current.minute));
      return;
    }
    if (hour < 1 || hour > 12) {
      return;
    }
    final int oldDisplay = _displayHour(current.hour);
    if (hour == oldDisplay) {
      return;
    }
    int delta = hour - oldDisplay;
    if (delta > 6) {
      delta -= 12;
    } else if (delta < -6) {
      delta += 12;
    }
    final int nextHour;
    if (delta == 6 || delta == -6) {
      nextHour = _hourFromPeriod(hour, _periodOf(current.hour));
    } else {
      nextHour = ((current.hour + delta) % 24 + 24) % 24;
    }
    _commit(TimeOfDay(hour: nextHour, minute: current.minute));
  }

  void _handleMinuteChange(String value) {
    if (widget.disabled) {
      return;
    }
    final int? minute = int.tryParse(value);
    if (minute == null || minute < 0 || minute > 59) {
      return;
    }
    final TimeOfDay current = _currentValue;
    _commit(TimeOfDay(hour: current.hour, minute: minute));
  }

  @override
  Widget build(BuildContext context) {
    final _SeedTimeLabels labels = _labels();
    final TimeOfDay current = _currentValue;
    final List<SeedWheelPickerColumn> columns = <SeedWheelPickerColumn>[];
    for (final _SeedTimeColumn columnType in _columnOrder()) {
      switch (columnType) {
        case _SeedTimeColumn.period:
          columns.add(
            SeedWheelPickerColumn(
              id: 'period',
              options: _periodOptions(labels),
              value: _periodOf(current.hour),
              onValueChange: _handlePeriodChange,
              semanticLabel: widget.periodSemanticLabel ?? labels.period,
              loop: false,
              alignment: Alignment.center,
              valueChangeBehavior: SeedWheelPickerValueChangeBehavior.smooth,
            ),
          );
        case _SeedTimeColumn.hour:
          columns.add(
            SeedWheelPickerColumn(
              id: 'hour',
              options: _hourOptions(),
              value: widget.use24HourFormat
                  ? '${current.hour}'
                  : '${_displayHour(current.hour)}',
              onValueChange: _handleHourChange,
              semanticLabel: widget.hourSemanticLabel ?? labels.hour,
              loop: !widget.use24HourFormat,
              alignment: Alignment.centerRight,
              valueChangeBehavior: SeedWheelPickerValueChangeBehavior.auto,
            ),
          );
        case _SeedTimeColumn.minute:
          columns.add(
            SeedWheelPickerColumn(
              id: 'minute',
              options: _minuteOptions(current.minute),
              value: '${current.minute}',
              onValueChange: _handleMinuteChange,
              semanticLabel: widget.minuteSemanticLabel ?? labels.minute,
              loop: true,
              alignment: Alignment.center,
              valueChangeBehavior: SeedWheelPickerValueChangeBehavior.auto,
            ),
          );
      }
    }
    return SeedWheelPicker.columns(
      columns: columns,
      disabled: widget.disabled,
      semanticLabel: widget.semanticLabel ?? labels.root,
      height: _timePickerHeight,
      itemHeight: _timePickerItemHeight,
      visibleItemCount: _timePickerVisibleItemCount,
      width: widget.width,
      itemTextStyle: const TextStyle(
        fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
      ),
    );
  }
}

class _SeedTimeLabels {
  const _SeedTimeLabels({
    required this.root,
    required this.period,
    required this.hour,
    required this.minute,
    required this.am,
    required this.pm,
  });

  final String root;
  final String period;
  final String hour;
  final String minute;
  final String am;
  final String pm;
}
