import 'dart:math' as math;

import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyDownEvent, KeyRepeatEvent, LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../tokens/seed_colors.dart';
import '../tokens/seed_motion.dart';
import '../tokens/seed_radii.dart';
import '../tokens/seed_typography.dart';
import 'seed_bottom_sheet.dart';
import 'seed_button.dart';
import 'seed_dialog.dart';
import 'seed_press_surface.dart';

const double _headerHeight = 48;
const double _headerLabelPaddingX = 4;
const double _headerLabelGap = 4;
const double _headerIconSize = 20;
const double _weekdayHeight = 48;
const double _weekdayCompactHeight = 24;
const double _dateCellMinHeight = 48;
const double _dateVisualSize = 42;
const double _dateVisualTop = 3;
const double _dateVisualGap = 3;
const double _twoMonthsGap = 24;
const double _wheelContainerHeight = 336;
const double _wheelPopoverWidth = 240;
const double _wheelPopoverTop = 4;
const double _wheelMediumItemSize = 44;
const double _wheelMediumVisibleCount = 7;
const double _wheelMediumViewportHeight =
    _wheelMediumItemSize * _wheelMediumVisibleCount;
const double _wheelMediumFontSize = 26;
const double _wheelMediumLineHeight = 35;
const double _wheelSmallItemSize = 36;
const double _wheelSmallVisibleCount = 5;
const double _wheelSmallViewportHeight =
    _wheelSmallItemSize * _wheelSmallVisibleCount;
const double _wheelSmallFontSize = 20;
const double _wheelSmallLineHeight = 27;
const double _wheelYearColumnWidth = 120;
const double _wheelMonthColumnWidth = 96;
const double _wheelIndicatorInsetX = 16;
const double _wheelItemPaddingX = 16;
const double _twoMonthNavTop = 4;
const Color _wheelShadowLightColor = Color(0x1F000000);
const Color _wheelShadowDarkColor = Color(0xCC000000);
const Color _transparent = Color(0x00000000);

enum SeedDatePickerVisibleRange { month, twoMonths, week, twoWeeks }

enum SeedDatePickerSelectionMode { single, range }

typedef SeedDatePickerPredicate = bool Function(DateTime date);

typedef SeedDatePickerCellBuilder = Widget Function(
  BuildContext context,
  SeedDatePickerCellData data,
);

typedef SeedDatePickerCellSupplementBuilder = Widget Function(
  BuildContext context,
  SeedDatePickerCellData data,
);

@immutable
class SeedDateRange {
  const SeedDateRange({required this.start, this.end});

  final DateTime start;
  final DateTime? end;

  bool get isComplete => end != null;

  SeedDateRange normalized() {
    return SeedDateRange(
      start: seedDateOnly(start),
      end: end == null ? null : seedDateOnly(end!),
    );
  }

  SeedDateRange copyWith({DateTime? start, DateTime? end}) {
    return SeedDateRange(
      start: start ?? this.start,
      end: end ?? this.end,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! SeedDateRange) {
      return false;
    }
    final bool sameEnd =
        (end == null && other.end == null) || seedIsSameDate(end, other.end);
    return seedIsSameDate(other.start, start) && sameEnd;
  }

  @override
  int get hashCode =>
      Object.hash(seedDateKey(start), end == null ? null : seedDateKey(end!));
}

@immutable
class SeedDatePickerCellData {
  const SeedDatePickerCellData({
    required this.date,
    required this.formattedDay,
    required this.isToday,
    required this.isSelected,
    required this.isRangeStart,
    required this.isRangeEnd,
    required this.isInRange,
    required this.isUnavailable,
    required this.isRangeStartReadOnly,
    required this.isFocused,
  });

  final DateTime date;
  final String formattedDay;
  final bool isToday;
  final bool isSelected;
  final bool isRangeStart;
  final bool isRangeEnd;
  final bool isInRange;
  final bool isUnavailable;
  final bool isRangeStartReadOnly;
  final bool isFocused;
}

@immutable
class SeedDatePickerLabels {
  const SeedDatePickerLabels({
    this.root,
    this.previousMonth,
    this.nextMonth,
    this.previousWeek,
    this.nextWeek,
    this.previousTwoWeeks,
    this.nextTwoWeeks,
    this.yearWheel,
    this.monthWheel,
    this.readOnlyRangeStart,
  });

  final String? root;
  final String? previousMonth;
  final String? nextMonth;
  final String? previousWeek;
  final String? nextWeek;
  final String? previousTwoWeeks;
  final String? nextTwoWeeks;
  final String? yearWheel;
  final String? monthWheel;
  final String? readOnlyRangeStart;
}

DateTime seedDateOnly(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}

String seedDateKey(DateTime date) {
  final String year = date.year.toString().padLeft(4, '0');
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

int seedCompareDates(DateTime a, DateTime b) {
  if (a.year != b.year) {
    return a.year.compareTo(b.year);
  }
  if (a.month != b.month) {
    return a.month.compareTo(b.month);
  }
  return a.day.compareTo(b.day);
}

bool seedIsSameDate(DateTime? a, DateTime? b) {
  return a != null && b != null && seedCompareDates(a, b) == 0;
}

SeedDatePickerPredicate seedDateOnOrAfter(DateTime minDate) {
  final DateTime normalized = seedDateOnly(minDate);
  return (DateTime date) => seedCompareDates(date, normalized) >= 0;
}

SeedDatePickerPredicate seedDateOnOrBefore(DateTime maxDate) {
  final DateTime normalized = seedDateOnly(maxDate);
  return (DateTime date) => seedCompareDates(date, normalized) <= 0;
}

SeedDatePickerPredicate seedExcludeDates(SeedDatePickerPredicate predicate) {
  return (DateTime date) => !predicate(seedDateOnly(date));
}

DateTime _addDays(DateTime date, int days) {
  return DateTime(date.year, date.month, date.day + days);
}

DateTime _addMonths(DateTime date, int months) {
  final DateTime firstOfTarget = DateTime(date.year, date.month + months, 1);
  final int day = math.min(
    date.day,
    _daysInMonth(firstOfTarget.year, firstOfTarget.month),
  );
  return DateTime(firstOfTarget.year, firstOfTarget.month, day);
}

DateTime _addYears(DateTime date, int years) {
  final int year = date.year + years;
  final int day = math.min(date.day, _daysInMonth(year, date.month));
  return DateTime(year, date.month, day);
}

DateTime _startOfMonth(DateTime date) {
  return DateTime(date.year, date.month, 1);
}

DateTime _endOfMonth(DateTime date) {
  return DateTime(date.year, date.month, _daysInMonth(date.year, date.month));
}

int _daysInMonth(int year, int month) {
  return DateTime(year, month + 1, 0).day;
}

int _compareYearMonths(DateTime a, DateTime b) {
  if (a.year != b.year) {
    return a.year.compareTo(b.year);
  }
  return a.month.compareTo(b.month);
}

bool _isSameMonth(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month;
}

DateTime _startOfWeek(DateTime date, int weekStartsOn) {
  final int weekday = date.weekday % 7;
  final int distance = (weekday - weekStartsOn + 7) % 7;
  return _addDays(date, -distance);
}

DateTime _endOfWeek(DateTime date, int weekStartsOn) {
  return _addDays(_startOfWeek(date, weekStartsOn), 6);
}

int _dateKeyValue(DateTime date) {
  return date.year * 10000 + date.month * 100 + date.day;
}

bool _isRtlLocale(String locale) {
  final String language = _localeLanguage(locale);
  return language == 'ar' ||
      language == 'fa' ||
      language == 'he' ||
      language == 'ps' ||
      language == 'ur';
}

String _localeLanguage(String locale) {
  final String lower = locale.toLowerCase().replaceAll('_', '-');
  final List<String> parts = lower.split('-');
  return parts.isEmpty ? 'en' : parts.first;
}

String? _localeRegion(String locale) {
  final String lower = locale.toLowerCase().replaceAll('_', '-');
  final List<String> parts = lower.split('-');
  if (parts.length < 2) {
    return null;
  }
  return parts[1];
}

int _resolveWeekStartsOn(String locale, int? override) {
  if (override != null) {
    return override;
  }
  final String language = _localeLanguage(locale);
  final String? region = _localeRegion(locale);
  if (language == 'ko' || language == 'ja' || language == 'zh') {
    return 0;
  }
  if (language == 'en') {
    if (region == 'gb' ||
        region == 'au' ||
        region == 'nz' ||
        region == 'ie' ||
        region == 'in') {
      return 1;
    }
    return 0;
  }
  const Set<String> mondayFirstLanguages = <String>{
    'fr',
    'de',
    'es',
    'it',
    'pt',
    'ru',
    'nl',
    'pl',
    'sv',
    'no',
    'nb',
    'da',
    'fi',
    'tr',
    'uk',
    'cs',
    'sk',
    'hu',
    'ro',
    'bg',
    'el',
    'hr',
    'sl',
    'sr',
    'lt',
    'lv',
    'et',
    'is',
  };
  if (mondayFirstLanguages.contains(language)) {
    return 1;
  }
  return 0;
}

class _SeedLocaleData {
  const _SeedLocaleData(this.language);

  factory _SeedLocaleData.forLocale(String locale) {
    final String language = _localeLanguage(locale);
    if (language == 'ko' || language == 'ja') {
      return _SeedLocaleData(language);
    }
    return const _SeedLocaleData('en');
  }

  final String language;

  static const List<String> _enMonths = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _koWeekdayShort = <String>[
    '일',
    '월',
    '화',
    '수',
    '목',
    '금',
    '토',
  ];

  static const List<String> _koWeekdayLong = <String>[
    '일요일',
    '월요일',
    '화요일',
    '수요일',
    '목요일',
    '금요일',
    '토요일',
  ];

  static const List<String> _jaWeekdayShort = <String>[
    '日',
    '月',
    '火',
    '水',
    '木',
    '金',
    '土',
  ];

  static const List<String> _jaWeekdayLong = <String>[
    '日曜日',
    '月曜日',
    '火曜日',
    '水曜日',
    '木曜日',
    '金曜日',
    '土曜日',
  ];

  static const List<String> _enWeekdayShort = <String>[
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];

  static const List<String> _enWeekdayLong = <String>[
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  String formatYear(int year) {
    switch (language) {
      case 'ko':
        return '$year년';
      case 'ja':
        return '$year年';
      default:
        return year.toString();
    }
  }

  String formatMonth(int month) {
    switch (language) {
      case 'ko':
        return '$month월';
      case 'ja':
        return '$month月';
      default:
        return _enMonths[month - 1];
    }
  }

  String formatYearMonth(int year, int month) {
    switch (language) {
      case 'ko':
        return '$year년 $month월';
      case 'ja':
        return '$year年$month月';
      default:
        return '${_enMonths[month - 1]} $year';
    }
  }

  String weekdayShort(int index) {
    switch (language) {
      case 'ko':
        return _koWeekdayShort[index];
      case 'ja':
        return _jaWeekdayShort[index];
      default:
        return _enWeekdayShort[index];
    }
  }

  String weekdayLong(int index) {
    switch (language) {
      case 'ko':
        return _koWeekdayLong[index];
      case 'ja':
        return _jaWeekdayLong[index];
      default:
        return _enWeekdayLong[index];
    }
  }

  String formatFullDate(DateTime date) {
    final int weekdayIndex = date.weekday % 7;
    final String weekday = weekdayLong(weekdayIndex);
    switch (language) {
      case 'ko':
        return '${date.year}년 ${date.month}월 ${date.day}일 $weekday';
      case 'ja':
        return '${date.year}年${date.month}月${date.day}日$weekday';
      default:
        return '$weekday, ${_enMonths[date.month - 1]} ${date.day}, ${date.year}';
    }
  }

  String get selectLabel {
    switch (language) {
      case 'ko':
        return '선택';
      case 'ja':
        return '選択';
      default:
        return 'Select';
    }
  }

  String get cancelLabel {
    switch (language) {
      case 'ko':
        return '취소';
      case 'ja':
        return 'キャンセル';
      default:
        return 'Cancel';
    }
  }
}

@immutable
class _SeedPickerLabels {
  const _SeedPickerLabels({
    required this.root,
    required this.previousMonth,
    required this.nextMonth,
    required this.previousWeek,
    required this.nextWeek,
    required this.previousTwoWeeks,
    required this.nextTwoWeeks,
    required this.yearWheel,
    required this.monthWheel,
    required this.readOnlyRangeStart,
  });

  final String root;
  final String previousMonth;
  final String nextMonth;
  final String previousWeek;
  final String nextWeek;
  final String previousTwoWeeks;
  final String nextTwoWeeks;
  final String yearWheel;
  final String monthWheel;
  final String readOnlyRangeStart;
}

_SeedPickerLabels _resolvePickerLabels(
  SeedDatePickerLabels? overrides,
  _SeedLocaleData localeData,
) {
  final bool korean = localeData.language == 'ko';
  return _SeedPickerLabels(
    root: overrides?.root ?? (korean ? '날짜 선택' : 'Select date'),
    previousMonth:
        overrides?.previousMonth ?? (korean ? '이전 달' : 'Previous month'),
    nextMonth: overrides?.nextMonth ?? (korean ? '다음 달' : 'Next month'),
    previousWeek:
        overrides?.previousWeek ?? (korean ? '이전 주' : 'Previous week'),
    nextWeek: overrides?.nextWeek ?? (korean ? '다음 주' : 'Next week'),
    previousTwoWeeks: overrides?.previousTwoWeeks ??
        (korean ? '이전 2주' : 'Previous two weeks'),
    nextTwoWeeks:
        overrides?.nextTwoWeeks ?? (korean ? '다음 2주' : 'Next two weeks'),
    yearWheel: overrides?.yearWheel ?? (korean ? '연도' : 'Year'),
    monthWheel: overrides?.monthWheel ?? (korean ? '월' : 'Month'),
    readOnlyRangeStart: overrides?.readOnlyRangeStart ??
        (korean ? '읽기 전용 시작일' : 'read-only start date'),
  );
}

class SeedDatePicker extends StatelessWidget {
  const SeedDatePicker({
    super.key,
    this.value,
    this.defaultValue,
    this.onValueChange,
    this.viewDate,
    this.defaultViewDate,
    this.onViewDateChange,
    this.today,
    this.locale = 'ko-KR',
    this.weekStartsOn,
    this.minDate,
    this.maxDate,
    this.disabledDates = const <DateTime>[],
    this.dateEnabled,
    this.visibleRange = SeedDatePickerVisibleRange.month,
    this.disabled = false,
    this.readOnly = false,
    this.semanticLabel,
    this.labels,
    this.cellBuilder,
    this.cellSupplementBuilder,
    this.focusNode,
    this.autofocus = false,
  })  : assert(
          weekStartsOn == null || (weekStartsOn >= 0 && weekStartsOn <= 6),
          'weekStartsOn must be between 0 and 6.',
        ),
        assert(
          cellBuilder == null || cellSupplementBuilder == null,
          'Provide either cellBuilder or cellSupplementBuilder, not both.',
        );

  final DateTime? value;
  final DateTime? defaultValue;
  final ValueChanged<DateTime>? onValueChange;
  final DateTime? viewDate;
  final DateTime? defaultViewDate;
  final ValueChanged<DateTime>? onViewDateChange;
  final DateTime? today;
  final String locale;
  final int? weekStartsOn;
  final DateTime? minDate;
  final DateTime? maxDate;
  final List<DateTime> disabledDates;
  final SeedDatePickerPredicate? dateEnabled;
  final SeedDatePickerVisibleRange visibleRange;
  final bool disabled;
  final bool readOnly;
  final String? semanticLabel;
  final SeedDatePickerLabels? labels;
  final SeedDatePickerCellBuilder? cellBuilder;
  final SeedDatePickerCellSupplementBuilder? cellSupplementBuilder;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return _SeedDatePickerCore(
      selectionMode: SeedDatePickerSelectionMode.single,
      singleValue: value,
      initialSingleDate: defaultValue,
      onSingleChanged: onValueChange,
      viewDate: viewDate,
      defaultViewDate: defaultViewDate,
      onViewDateChange: onViewDateChange,
      today: today,
      locale: locale,
      weekStartsOn: weekStartsOn,
      minDate: minDate,
      maxDate: maxDate,
      disabledDates: disabledDates,
      dateEnabled: dateEnabled,
      visibleRange: visibleRange,
      disabled: disabled,
      readOnly: readOnly,
      semanticLabel: semanticLabel,
      labels: labels,
      cellBuilder: cellBuilder,
      cellSupplementBuilder: cellSupplementBuilder,
      focusNode: focusNode,
      autofocus: autofocus,
    );
  }
}

class SeedDateRangePicker extends StatelessWidget {
  const SeedDateRangePicker({
    super.key,
    this.value,
    this.defaultValue,
    this.onValueChange,
    this.rangeStartReadOnly = false,
    this.viewDate,
    this.defaultViewDate,
    this.onViewDateChange,
    this.today,
    this.locale = 'ko-KR',
    this.weekStartsOn,
    this.minDate,
    this.maxDate,
    this.disabledDates = const <DateTime>[],
    this.dateEnabled,
    this.visibleRange = SeedDatePickerVisibleRange.month,
    this.disabled = false,
    this.readOnly = false,
    this.semanticLabel,
    this.labels,
    this.cellBuilder,
    this.cellSupplementBuilder,
    this.focusNode,
    this.autofocus = false,
  })  : assert(
          weekStartsOn == null || (weekStartsOn >= 0 && weekStartsOn <= 6),
          'weekStartsOn must be between 0 and 6.',
        ),
        assert(
          cellBuilder == null || cellSupplementBuilder == null,
          'Provide either cellBuilder or cellSupplementBuilder, not both.',
        ),
        assert(
          !rangeStartReadOnly || value != null || defaultValue != null,
          'rangeStartReadOnly requires a value or defaultValue.',
        );

  final SeedDateRange? value;
  final SeedDateRange? defaultValue;
  final ValueChanged<SeedDateRange>? onValueChange;
  final bool rangeStartReadOnly;
  final DateTime? viewDate;
  final DateTime? defaultViewDate;
  final ValueChanged<DateTime>? onViewDateChange;
  final DateTime? today;
  final String locale;
  final int? weekStartsOn;
  final DateTime? minDate;
  final DateTime? maxDate;
  final List<DateTime> disabledDates;
  final SeedDatePickerPredicate? dateEnabled;
  final SeedDatePickerVisibleRange visibleRange;
  final bool disabled;
  final bool readOnly;
  final String? semanticLabel;
  final SeedDatePickerLabels? labels;
  final SeedDatePickerCellBuilder? cellBuilder;
  final SeedDatePickerCellSupplementBuilder? cellSupplementBuilder;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return _SeedDatePickerCore(
      selectionMode: SeedDatePickerSelectionMode.range,
      rangeValue: value,
      initialRange: defaultValue,
      onRangeChanged: onValueChange,
      rangeStartReadOnly: rangeStartReadOnly,
      viewDate: viewDate,
      defaultViewDate: defaultViewDate,
      onViewDateChange: onViewDateChange,
      today: today,
      locale: locale,
      weekStartsOn: weekStartsOn,
      minDate: minDate,
      maxDate: maxDate,
      disabledDates: disabledDates,
      dateEnabled: dateEnabled,
      visibleRange: visibleRange,
      disabled: disabled,
      readOnly: readOnly,
      semanticLabel: semanticLabel,
      labels: labels,
      cellBuilder: cellBuilder,
      cellSupplementBuilder: cellSupplementBuilder,
      focusNode: focusNode,
      autofocus: autofocus,
    );
  }
}

class _SeedDatePickerCore extends StatefulWidget {
  const _SeedDatePickerCore({
    required this.selectionMode,
    required this.locale,
    required this.visibleRange,
    this.singleValue,
    this.initialSingleDate,
    this.onSingleChanged,
    this.rangeValue,
    this.initialRange,
    this.onRangeChanged,
    this.rangeStartReadOnly = false,
    this.viewDate,
    this.defaultViewDate,
    this.onViewDateChange,
    this.today,
    this.weekStartsOn,
    this.minDate,
    this.maxDate,
    this.disabledDates = const <DateTime>[],
    this.dateEnabled,
    this.disabled = false,
    this.readOnly = false,
    this.semanticLabel,
    this.labels,
    this.cellBuilder,
    this.cellSupplementBuilder,
    this.focusNode,
    this.autofocus = false,
  });

  final SeedDatePickerSelectionMode selectionMode;
  final String locale;
  final SeedDatePickerVisibleRange visibleRange;
  final DateTime? singleValue;
  final DateTime? initialSingleDate;
  final ValueChanged<DateTime>? onSingleChanged;
  final SeedDateRange? rangeValue;
  final SeedDateRange? initialRange;
  final ValueChanged<SeedDateRange>? onRangeChanged;
  final bool rangeStartReadOnly;
  final DateTime? viewDate;
  final DateTime? defaultViewDate;
  final ValueChanged<DateTime>? onViewDateChange;
  final DateTime? today;
  final int? weekStartsOn;
  final DateTime? minDate;
  final DateTime? maxDate;
  final List<DateTime> disabledDates;
  final SeedDatePickerPredicate? dateEnabled;
  final bool disabled;
  final bool readOnly;
  final String? semanticLabel;
  final SeedDatePickerLabels? labels;
  final SeedDatePickerCellBuilder? cellBuilder;
  final SeedDatePickerCellSupplementBuilder? cellSupplementBuilder;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<_SeedDatePickerCore> createState() => _SeedDatePickerCoreState();
}

class _SeedDatePickerCoreState extends State<_SeedDatePickerCore> {
  DateTime? _internalSingleDate;
  SeedDateRange? _internalRange;
  late DateTime _internalViewDate;
  late DateTime _focusedDate;
  late FocusNode _gridFocusNode;
  bool _ownsGridFocusNode = false;
  late FocusNode _headerFocusNode;
  bool _gridHasFocus = false;
  bool _pointerFocus = false;
  bool _wheelOpen = false;
  int _wheelYear = 2000;
  int _wheelMonth = 1;
  bool _enterFromRight = true;
  bool _returnFocusToHeader = false;
  bool _returnFocusToGrid = false;

  DateTime get _today {
    return seedDateOnly(widget.today ?? DateTime.now());
  }

  DateTime? get _minDate {
    return widget.minDate == null ? null : seedDateOnly(widget.minDate!);
  }

  DateTime? get _maxDate {
    return widget.maxDate == null ? null : seedDateOnly(widget.maxDate!);
  }

  DateTime get _minMonth {
    final DateTime? min = _minDate;
    if (min != null) {
      return DateTime(min.year, min.month, 1);
    }
    final int fallbackYear = _today.year - 100;
    final DateTime? max = _maxDate;
    final int year =
        max != null && max.year < fallbackYear ? max.year : fallbackYear;
    return DateTime(year, 1, 1);
  }

  DateTime get _maxMonth {
    final DateTime? max = _maxDate;
    if (max != null) {
      return _endOfMonth(DateTime(max.year, max.month, 1));
    }
    final int fallbackYear = _today.year + 100;
    final DateTime? min = _minDate;
    final int year =
        min != null && min.year > fallbackYear ? min.year : fallbackYear;
    return DateTime(year, 12, 31);
  }

  int get _yearRangeStart {
    return _minDate?.year ?? _minMonth.year;
  }

  int get _yearRangeEnd {
    return _maxDate?.year ?? _maxMonth.year;
  }

  int get _resolvedWeekStartsOn {
    return _resolveWeekStartsOn(widget.locale, widget.weekStartsOn);
  }

  bool get _isRtl {
    return _isRtlLocale(widget.locale);
  }

  int? get _visibleWeekCount {
    switch (widget.visibleRange) {
      case SeedDatePickerVisibleRange.week:
        return 1;
      case SeedDatePickerVisibleRange.twoWeeks:
        return 2;
      case SeedDatePickerVisibleRange.month:
      case SeedDatePickerVisibleRange.twoMonths:
        return null;
    }
  }

  bool get _isWeekLayout => _visibleWeekCount != null;

  _SeedLocaleData get _localeData {
    return _SeedLocaleData.forLocale(widget.locale);
  }

  _SeedPickerLabels get _labels {
    return _resolvePickerLabels(widget.labels, _localeData);
  }

  DateTime? get _currentSingleDate {
    if (widget.selectionMode != SeedDatePickerSelectionMode.single) {
      return null;
    }
    final DateTime? raw = widget.singleValue ?? _internalSingleDate;
    return raw == null ? null : seedDateOnly(raw);
  }

  SeedDateRange? get _currentRange {
    if (widget.selectionMode != SeedDatePickerSelectionMode.range) {
      return null;
    }
    final SeedDateRange? raw = widget.rangeValue ?? _internalRange;
    return raw == null ? null : raw.normalized();
  }

  DateTime get _viewDate {
    final DateTime raw = widget.viewDate ?? _internalViewDate;
    return _normalizeViewDate(_clampToMonthRange(seedDateOnly(raw)));
  }

  @override
  void initState() {
    super.initState();
    final DateTime today = _today;
    assert(
      _minDate == null ||
          _maxDate == null ||
          seedCompareDates(_minDate!, _maxDate!) <= 0,
      'minDate must not be after maxDate.',
    );
    _internalSingleDate = widget.initialSingleDate == null
        ? null
        : seedDateOnly(widget.initialSingleDate!);
    final SeedDateRange? initialRange = widget.initialRange?.normalized();
    if (initialRange != null && initialRange.end != null) {
      assert(
        seedCompareDates(initialRange.start, initialRange.end!) <= 0,
        'Range start must not be after range end.',
      );
    }
    _internalRange = initialRange;
    final DateTime? initialSelected = _initialSelectedDate();
    final DateTime initialViewSource =
        widget.viewDate ?? widget.defaultViewDate ?? initialSelected ?? today;
    _internalViewDate =
        _normalizeViewDate(_clampToMonthRange(seedDateOnly(initialViewSource)));
    _focusedDate =
        _clampToMonthRange(seedDateOnly(initialSelected ?? _internalViewDate));
    if (!_isDateVisible(_focusedDate, _internalViewDate)) {
      _focusedDate = _internalViewDate;
    }
    _gridFocusNode =
        widget.focusNode ?? FocusNode(debugLabel: 'SeedDatePickerGrid');
    _ownsGridFocusNode = widget.focusNode == null;
    _gridFocusNode.addListener(_handleGridFocusChanged);
    _gridHasFocus = _gridFocusNode.hasFocus;
    _headerFocusNode = FocusNode(debugLabel: 'SeedDatePickerHeader');
    final DateTime displayMonth = _displayMonthDate(_internalViewDate);
    _wheelYear = displayMonth.year;
    _wheelMonth = displayMonth.month;
  }

  DateTime? _initialSelectedDate() {
    if (widget.selectionMode == SeedDatePickerSelectionMode.single) {
      final DateTime? raw = widget.singleValue ?? widget.initialSingleDate;
      return raw == null ? null : seedDateOnly(raw);
    }
    final SeedDateRange? range = widget.rangeValue ?? widget.initialRange;
    return range == null ? null : seedDateOnly(range.start);
  }

  @override
  void didUpdateWidget(covariant _SeedDatePickerCore oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      _gridFocusNode.removeListener(_handleGridFocusChanged);
      if (_ownsGridFocusNode) {
        _gridFocusNode.dispose();
      }
      _gridFocusNode =
          widget.focusNode ?? FocusNode(debugLabel: 'SeedDatePickerGrid');
      _ownsGridFocusNode = widget.focusNode == null;
      _gridFocusNode.addListener(_handleGridFocusChanged);
      _gridHasFocus = _gridFocusNode.hasFocus;
    }
    if (widget.disabled && _wheelOpen) {
      _wheelOpen = false;
    }
    if (widget.disabled && _gridFocusNode.hasFocus) {
      _gridFocusNode.unfocus();
    }
    final DateTime effectiveView = _viewDate;
    final DateTime clampedView =
        _normalizeViewDate(_clampToMonthRange(effectiveView));
    if (!seedIsSameDate(_internalViewDate, clampedView)) {
      _internalViewDate = clampedView;
    }
    if (!_isDateVisible(_focusedDate, clampedView)) {
      _focusedDate = clampedView;
    } else {
      _focusedDate = _clampToMonthRange(_focusedDate);
    }
  }

  @override
  void dispose() {
    _gridFocusNode.removeListener(_handleGridFocusChanged);
    if (_ownsGridFocusNode) {
      _gridFocusNode.dispose();
    }
    _headerFocusNode.dispose();
    super.dispose();
  }

  void _handleGridFocusChanged() {
    if (!mounted) {
      return;
    }
    final bool focused = _gridFocusNode.hasFocus;
    if (_gridHasFocus != focused || (!focused && _pointerFocus)) {
      setState(() {
        _gridHasFocus = focused;
        if (!focused) {
          _pointerFocus = false;
        }
      });
    }
  }

  bool _isDateVisible(DateTime date, DateTime view) {
    final (DateTime, DateTime) bounds = _visibleBounds(view);
    return seedCompareDates(date, bounds.$1) >= 0 &&
        seedCompareDates(date, bounds.$2) <= 0;
  }

  (DateTime, DateTime) _visibleBounds(DateTime view) {
    final int? weekCount = _visibleWeekCount;
    if (weekCount != null) {
      final DateTime start = _startOfWeek(view, _resolvedWeekStartsOn);
      return (start, _addDays(start, weekCount * 7 - 1));
    }
    final DateTime start = DateTime(view.year, view.month, 1);
    final int monthCount =
        widget.visibleRange == SeedDatePickerVisibleRange.twoMonths ? 2 : 1;
    final DateTime endMonth = _addMonths(start, monthCount - 1);
    return (start, _endOfMonth(endMonth));
  }

  DateTime _normalizeViewDate(DateTime date) {
    if (_visibleWeekCount != null) {
      return _startOfWeek(date, _resolvedWeekStartsOn);
    }
    return _startOfMonth(date);
  }

  DateTime _clampToMonthRange(DateTime date) {
    final DateTime minMonth = _minMonth;
    final DateTime maxMonth = _maxMonth;
    if (_compareYearMonths(date, minMonth) < 0) {
      return DateTime(minMonth.year, minMonth.month, 1);
    }
    if (_compareYearMonths(date, maxMonth) > 0) {
      return _endOfMonth(maxMonth);
    }
    return seedDateOnly(date);
  }

  DateTime _displayMonthDate(DateTime view) {
    if (_visibleWeekCount == null) {
      return view;
    }
    final DateTime weekStart = _startOfWeek(view, _resolvedWeekStartsOn);
    final DateTime weekEnd = _addDays(weekStart, 6);
    if (widget.visibleRange == SeedDatePickerVisibleRange.twoWeeks) {
      final DateTime weekMiddle = _addDays(weekStart, 3);
      if (_compareYearMonths(weekMiddle, _minMonth) < 0) {
        return weekEnd;
      }
      if (_compareYearMonths(weekMiddle, _maxMonth) > 0) {
        return weekStart;
      }
      return weekMiddle;
    }
    return _compareYearMonths(weekEnd, _maxMonth) > 0 ? weekStart : weekEnd;
  }

  bool _isUnavailable(DateTime date) {
    final DateTime normalized = seedDateOnly(date);
    if (_compareYearMonths(normalized, _minMonth) < 0 ||
        _compareYearMonths(normalized, _maxMonth) > 0) {
      return true;
    }
    if (widget.selectionMode == SeedDatePickerSelectionMode.range &&
        widget.rangeStartReadOnly) {
      final SeedDateRange? range = _currentRange;
      if (range != null && seedIsSameDate(date, range.start)) {
        return false;
      }
      if (range != null && seedCompareDates(date, range.start) < 0) {
        return true;
      }
    }
    final DateTime? minDate = _minDate;
    if (minDate != null && seedCompareDates(normalized, minDate) < 0) {
      return true;
    }
    final DateTime? maxDate = _maxDate;
    if (maxDate != null && seedCompareDates(normalized, maxDate) > 0) {
      return true;
    }
    if (widget.disabledDates.isNotEmpty) {
      final int key = _dateKeyValue(normalized);
      for (final DateTime disabledDate in widget.disabledDates) {
        if (_dateKeyValue(disabledDate) == key) {
          return true;
        }
      }
    }
    final SeedDatePickerPredicate? predicate = widget.dateEnabled;
    if (predicate != null && !predicate(normalized)) {
      return true;
    }
    return false;
  }

  _SeedCellSelection _cellSelection(DateTime date) {
    if (widget.selectionMode == SeedDatePickerSelectionMode.single) {
      final bool selected = _currentSingleDate != null &&
          seedIsSameDate(_currentSingleDate, date);
      return _SeedCellSelection(
        isSelected: selected,
        isRangeStart: false,
        isRangeEnd: false,
        isInRange: false,
      );
    }
    final SeedDateRange? range = _currentRange;
    if (range == null) {
      return const _SeedCellSelection.none();
    }
    final bool isStart = seedIsSameDate(range.start, date);
    final bool isEnd = range.end != null && seedIsSameDate(range.end, date);
    final bool isInRange = range.end != null &&
        seedCompareDates(date, range.start) > 0 &&
        seedCompareDates(date, range.end!) < 0;
    final bool isSelected = isStart || isEnd || isInRange;
    return _SeedCellSelection(
      isSelected: isSelected,
      isRangeStart: isStart,
      isRangeEnd: isEnd,
      isInRange: isInRange,
    );
  }

  void _handleDateTap(DateTime date) {
    if (widget.disabled) {
      return;
    }
    setState(() {
      _focusedDate = seedDateOnly(date);
      _pointerFocus = true;
    });
    _selectDate(date);
    if (!_gridFocusNode.hasFocus) {
      _gridFocusNode.requestFocus();
    }
  }

  void _selectDate(DateTime date) {
    if (widget.disabled || widget.readOnly) {
      return;
    }
    final DateTime normalized = seedDateOnly(date);
    if (_isUnavailable(normalized)) {
      return;
    }
    if (widget.selectionMode == SeedDatePickerSelectionMode.single) {
      final DateTime? current = _currentSingleDate;
      if (current != null && seedIsSameDate(current, normalized)) {
        return;
      }
      if (widget.singleValue == null) {
        setState(() {
          _internalSingleDate = normalized;
        });
      }
      widget.onSingleChanged?.call(normalized);
      return;
    }
    final SeedDateRange? range = _currentRange;
    SeedDateRange nextRange;
    if (widget.rangeStartReadOnly) {
      if (range == null || seedCompareDates(normalized, range.start) <= 0) {
        return;
      }
      if (range.end != null && seedIsSameDate(normalized, range.end)) {
        return;
      }
      nextRange = SeedDateRange(start: range.start, end: normalized);
    } else if (range == null ||
        range.end != null ||
        seedCompareDates(normalized, range.start) < 0) {
      nextRange = SeedDateRange(start: normalized);
    } else {
      nextRange = SeedDateRange(start: range.start, end: normalized);
    }
    if (widget.rangeValue == null) {
      setState(() {
        _internalRange = nextRange;
      });
    }
    widget.onRangeChanged?.call(nextRange);
  }

  bool get _canMovePrevious {
    final DateTime view = _viewDate;
    final int? weekCount = _visibleWeekCount;
    if (weekCount == null) {
      return _compareYearMonths(view, _minMonth) > 0;
    }
    final DateTime start = _startOfWeek(view, _resolvedWeekStartsOn);
    final DateTime minStart = DateTime(_minMonth.year, _minMonth.month, 1);
    return seedCompareDates(start, minStart) > 0;
  }

  bool get _canMoveNext {
    final DateTime view = _viewDate;
    final int? weekCount = _visibleWeekCount;
    if (weekCount == null) {
      final DateTime endMonth =
          widget.visibleRange == SeedDatePickerVisibleRange.twoMonths
              ? _addMonths(view, 1)
              : view;
      return _compareYearMonths(endMonth, _maxMonth) < 0;
    }
    final DateTime start = _startOfWeek(view, _resolvedWeekStartsOn);
    final DateTime end = _addDays(start, weekCount * 7 - 1);
    final DateTime maxEnd = _endOfMonth(_maxMonth);
    return seedCompareDates(end, maxEnd) < 0;
  }

  void _moveView(int direction) {
    if (widget.disabled || _wheelOpen) {
      return;
    }
    if (direction < 0 && !_canMovePrevious) {
      return;
    }
    if (direction > 0 && !_canMoveNext) {
      return;
    }
    final DateTime view = _viewDate;
    final int? weekCount = _visibleWeekCount;
    final DateTime next = weekCount != null
        ? _addDays(view, direction * 7 * weekCount)
        : _addMonths(view, direction);
    final DateTime clamped = _clampToMonthRange(next);
    final DateTime normalized = _normalizeViewDate(clamped);
    _enterFromRight = direction > 0 ? !_isRtl : _isRtl;
    _setViewDate(normalized, focusDate: clamped);
  }

  void _setViewDate(DateTime normalized, {DateTime? focusDate}) {
    final DateTime oldView = _viewDate;
    final bool changed = !seedIsSameDate(oldView, normalized);
    final DateTime nextFocus = seedDateOnly(focusDate ?? normalized);
    setState(() {
      if (widget.viewDate == null) {
        _internalViewDate = normalized;
      }
      _focusedDate = nextFocus;
    });
    if (changed) {
      widget.onViewDateChange?.call(normalized);
    }
  }

  void _moveFocus(DateTime rawNext) {
    final DateTime next = _clampToMonthRange(seedDateOnly(rawNext));
    final DateTime view = _viewDate;
    DateTime? nextView;
    if (_visibleWeekCount == null) {
      if (!_isSameMonth(next, view)) {
        nextView = _normalizeViewDate(next);
      }
    } else if (!_isDateVisible(next, view)) {
      nextView = _normalizeViewDate(next);
    }
    if (nextView != null) {
      _enterFromRight = seedCompareDates(next, view) > 0 ? !_isRtl : _isRtl;
      _setViewDate(nextView, focusDate: next);
    } else {
      setState(() {
        _focusedDate = next;
      });
    }
  }

  KeyEventResult _handleGridKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (_pointerFocus) {
      setState(() {
        _pointerFocus = false;
      });
    }
    final LogicalKeyboardKey key = event.logicalKey;
    final DateTime focused = _focusedDate;
    DateTime? next;
    if (key == LogicalKeyboardKey.arrowLeft) {
      next = _addDays(focused, _isRtl ? 1 : -1);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      next = _addDays(focused, _isRtl ? -1 : 1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      next = _addDays(focused, -7);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      next = _addDays(focused, 7);
    } else if (key == LogicalKeyboardKey.home) {
      next = _startOfWeek(focused, _resolvedWeekStartsOn);
    } else if (key == LogicalKeyboardKey.end) {
      next = _endOfWeek(focused, _resolvedWeekStartsOn);
    } else if (key == LogicalKeyboardKey.pageUp) {
      if (HardwareKeyboard.instance.isShiftPressed) {
        next = _addYears(focused, -1);
      } else if (_visibleWeekCount != null) {
        next = _addDays(focused, -7 * _visibleWeekCount!);
      } else {
        next = _addMonths(
          focused,
          widget.visibleRange == SeedDatePickerVisibleRange.twoMonths ? -2 : -1,
        );
      }
    } else if (key == LogicalKeyboardKey.pageDown) {
      if (HardwareKeyboard.instance.isShiftPressed) {
        next = _addYears(focused, 1);
      } else if (_visibleWeekCount != null) {
        next = _addDays(focused, 7 * _visibleWeekCount!);
      } else {
        next = _addMonths(
          focused,
          widget.visibleRange == SeedDatePickerVisibleRange.twoMonths ? 2 : 1,
        );
      }
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      _selectDate(focused);
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.escape) {
      if (_wheelOpen) {
        _closeWheel();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    } else {
      return KeyEventResult.ignored;
    }
    _moveFocus(next);
    return KeyEventResult.handled;
  }

  void _toggleWheel() {
    if (widget.disabled ||
        widget.visibleRange == SeedDatePickerVisibleRange.twoMonths) {
      return;
    }
    if (_wheelOpen) {
      _closeWheel();
      return;
    }
    final DateTime displayMonth = _displayMonthDate(_viewDate);
    _returnFocusToHeader = _headerFocusNode.hasFocus;
    _returnFocusToGrid = _gridFocusNode.hasFocus;
    setState(() {
      _wheelOpen = true;
      _wheelYear = displayMonth.year;
      _wheelMonth = displayMonth.month;
    });
    if (_gridFocusNode.hasFocus) {
      _gridFocusNode.unfocus();
    }
  }

  void _closeWheel() {
    if (!_wheelOpen) {
      return;
    }
    final DateTime currentView = _viewDate;
    final DateTime displayMonth = _displayMonthDate(currentView);
    DateTime? targetView;
    DateTime? targetFocus;
    bool changed = false;
    if (!widget.disabled) {
      final DateTime candidate = DateTime(_wheelYear, _wheelMonth, 1);
      if (!_isSameMonth(candidate, displayMonth)) {
        final DateTime clamped = _clampToMonthRange(candidate);
        final DateTime normalized = _normalizeViewDate(clamped);
        if (!seedIsSameDate(normalized, currentView)) {
          changed = true;
          targetView = normalized;
          targetFocus = seedDateOnly(clamped);
          _enterFromRight = _compareYearMonths(candidate, displayMonth) > 0
              ? !_isRtl
              : _isRtl;
        }
      }
    }
    final bool focusHeader = _returnFocusToHeader;
    final bool focusGrid = _returnFocusToGrid;
    setState(() {
      _wheelOpen = false;
      if (changed) {
        if (widget.viewDate == null) {
          _internalViewDate = targetView!;
        }
        _focusedDate = targetFocus!;
      }
    });
    if (changed) {
      widget.onViewDateChange?.call(targetView!);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (focusHeader) {
        _headerFocusNode.requestFocus();
      } else if (focusGrid) {
        _gridFocusNode.requestFocus();
      }
    });
  }

  List<List<DateTime?>> _buildMonthWeeks(DateTime month) {
    final DateTime first = DateTime(month.year, month.month, 1);
    final DateTime last = _endOfMonth(first);
    final DateTime firstWeek = _startOfWeek(first, _resolvedWeekStartsOn);
    final DateTime lastWeek = _startOfWeek(last, _resolvedWeekStartsOn);
    final List<List<DateTime?>> weeks = <List<DateTime?>>[];
    DateTime cursor = firstWeek;
    while (seedCompareDates(cursor, lastWeek) <= 0) {
      final List<DateTime?> week = <DateTime?>[];
      for (int index = 0; index < 7; index++) {
        final DateTime date = _addDays(cursor, index);
        if (date.year == month.year && date.month == month.month) {
          week.add(seedDateOnly(date));
        } else {
          week.add(null);
        }
      }
      weeks.add(week);
      cursor = _addDays(cursor, 7);
    }
    return weeks;
  }

  List<List<DateTime>> _buildWeekRows(DateTime view) {
    final int weekCount = _visibleWeekCount ?? 1;
    final DateTime firstWeek = _startOfWeek(view, _resolvedWeekStartsOn);
    final List<List<DateTime>> rows = <List<DateTime>>[];
    for (int weekIndex = 0; weekIndex < weekCount; weekIndex++) {
      final List<DateTime> row = <DateTime>[];
      for (int dayIndex = 0; dayIndex < 7; dayIndex++) {
        row.add(
          seedDateOnly(_addDays(firstWeek, weekIndex * 7 + dayIndex)),
        );
      }
      rows.add(row);
    }
    return rows;
  }

  String _previousLabel(_SeedPickerLabels labels) {
    switch (widget.visibleRange) {
      case SeedDatePickerVisibleRange.week:
        return labels.previousWeek;
      case SeedDatePickerVisibleRange.twoWeeks:
        return labels.previousTwoWeeks;
      case SeedDatePickerVisibleRange.month:
      case SeedDatePickerVisibleRange.twoMonths:
        return labels.previousMonth;
    }
  }

  String _nextLabel(_SeedPickerLabels labels) {
    switch (widget.visibleRange) {
      case SeedDatePickerVisibleRange.week:
        return labels.nextWeek;
      case SeedDatePickerVisibleRange.twoWeeks:
        return labels.nextTwoWeeks;
      case SeedDatePickerVisibleRange.month:
      case SeedDatePickerVisibleRange.twoMonths:
        return labels.nextMonth;
    }
  }

  Widget _buildNavButton({
    required bool previous,
    required bool enabled,
    required _SeedPickerLabels labels,
  }) {
    final bool interactive = enabled && !widget.disabled && !_wheelOpen;
    final IconData icon = previous
        ? (_isRtl ? Icons.chevron_right : Icons.chevron_left)
        : (_isRtl ? Icons.chevron_left : Icons.chevron_right);
    return SeedButton(
      icon: Icon(icon),
      variant: SeedButtonVariant.ghost,
      size: SeedButtonSize.medium,
      layout: SeedButtonLayout.iconOnly,
      semanticLabel: previous ? _previousLabel(labels) : _nextLabel(labels),
      enabled: interactive,
      onPressed: interactive ? () => _moveView(previous ? -1 : 1) : null,
    );
  }

  Widget _buildHeader(
    BuildContext context,
    SeedColors colors,
    SeedRadii radii,
    SeedTypography typography,
    bool reduceMotion,
    _SeedPickerLabels labels,
  ) {
    final DateTime displayMonth = _displayMonthDate(_viewDate);
    final String headerLabel = _localeData.formatYearMonth(
      displayMonth.year,
      displayMonth.month,
    );
    final TextStyle headerStyle = SeedTypography.fromScale(
      5,
      weight: SeedTypography.bold,
    ).copyWith(color: colors.fgNeutral);
    final bool canPressHeader = !widget.disabled &&
        widget.visibleRange != SeedDatePickerVisibleRange.twoMonths;
    final Widget headerButton = SeedPressSurface(
      onTap: canPressHeader ? _toggleWheel : null,
      enabled: canPressHeader,
      scaleOnPress: false,
      backgroundColor: colors.bgTransparent,
      pressedBackgroundColor: colors.bgTransparent,
      borderRadius: BorderRadius.circular(radii.r2),
      padding: const EdgeInsets.symmetric(horizontal: _headerLabelPaddingX),
      minHeight: _headerHeight,
      focusNode: _headerFocusNode,
      semanticLabel: headerLabel,
      isButton: true,
      child: SizedBox(
        height: _headerHeight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Flexible(
              fit: FlexFit.loose,
              child: Text(
                headerLabel,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: headerStyle,
              ),
            ),
            const SizedBox(width: _headerLabelGap),
            SizedBox(
              width: _headerIconSize,
              height: _headerIconSize,
              child: AnimatedRotation(
                turns: _wheelOpen ? 0.5 : 0,
                duration: reduceMotion ? Duration.zero : SeedMotion.d3,
                curve: SeedMotion.easing,
                child: Icon(
                  Icons.keyboard_arrow_down,
                  size: _headerIconSize,
                  color: colors.fgNeutral,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return SizedBox(
      height: _headerHeight,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: ExcludeFocus(
                excluding: !canPressHeader,
                child: headerButton,
              ),
            ),
          ),
          ExcludeFocus(
            excluding: widget.disabled || _wheelOpen,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _buildNavButton(
                  previous: true,
                  enabled: _canMovePrevious,
                  labels: labels,
                ),
                _buildNavButton(
                  previous: false,
                  enabled: _canMoveNext,
                  labels: labels,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTwoMonthHeader(
    DateTime month,
    bool isFirst,
    bool isLast,
    SeedColors colors,
    _SeedPickerLabels labels,
  ) {
    final TextStyle labelStyle = SeedTypography.fromScale(
      5,
      weight: SeedTypography.bold,
    ).copyWith(color: colors.fgNeutral);
    final String label = _localeData.formatYearMonth(month.year, month.month);
    final Widget? navButton = isFirst
        ? _buildNavButton(
            previous: true,
            enabled: _canMovePrevious,
            labels: labels,
          )
        : isLast
            ? _buildNavButton(
                previous: false,
                enabled: _canMoveNext,
                labels: labels,
              )
            : null;
    return SizedBox(
      height: _headerHeight,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          SizedBox(
            width: double.infinity,
            height: _headerHeight,
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: labelStyle,
              ),
            ),
          ),
          if (navButton != null)
            Positioned(
              top: _twoMonthNavTop,
              left: isFirst ? 0 : null,
              right: isLast ? 0 : null,
              child: ExcludeFocus(
                excluding: widget.disabled,
                child: navButton,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWeekdayRow(
    SeedColors colors,
    SeedTypography typography,
  ) {
    final double height =
        _isWeekLayout ? _weekdayCompactHeight : _weekdayHeight;
    final TextStyle style = SeedTypography.fromScale(
      4,
      weight: SeedTypography.medium,
    ).copyWith(color: colors.fgNeutralSubtle);
    final List<Widget> children = <Widget>[];
    for (int index = 0; index < 7; index++) {
      final int weekdayIndex = (_resolvedWeekStartsOn + index) % 7;
      children.add(
        Expanded(
          child: Semantics(
            container: true,
            header: true,
            label: _localeData.weekdayLong(weekdayIndex),
            child: ExcludeSemantics(
              child: SizedBox(
                height: height,
                child: Center(
                  child: Text(
                    _localeData.weekdayShort(weekdayIndex),
                    maxLines: 1,
                    softWrap: false,
                    style: style,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return SizedBox(
      height: height,
      child: Row(children: children),
    );
  }

  Widget _buildDateCell(DateTime date) {
    final bool isToday = seedIsSameDate(date, _today);
    final _SeedCellSelection selection = _cellSelection(date);
    final bool unavailable = _isUnavailable(date);
    final SeedDateRange? range = _currentRange;
    final bool rangeComplete =
        widget.selectionMode == SeedDatePickerSelectionMode.range &&
            range?.end != null;
    final bool isReadOnlyStart =
        widget.selectionMode == SeedDatePickerSelectionMode.range &&
            widget.rangeStartReadOnly &&
            range != null &&
            seedIsSameDate(date, range.start);
    final bool isFocused = seedIsSameDate(date, _focusedDate);
    final SeedDatePickerCellData data = SeedDatePickerCellData(
      date: date,
      formattedDay: date.day.toString(),
      isToday: isToday,
      isSelected: selection.isSelected,
      isRangeStart: selection.isRangeStart,
      isRangeEnd: selection.isRangeEnd,
      isInRange: selection.isInRange,
      isUnavailable: unavailable,
      isRangeStartReadOnly: isReadOnlyStart,
      isFocused: isFocused,
    );
    final bool canSelect = !widget.disabled &&
        !widget.readOnly &&
        !unavailable &&
        !isReadOnlyStart;
    final bool semanticEnabled =
        !widget.disabled && !unavailable && !isReadOnlyStart;
    final String baseLabel = _localeData.formatFullDate(date);
    final String semanticLabel = isReadOnlyStart
        ? '$baseLabel, ${_labels.readOnlyRangeStart}'
        : baseLabel;
    _SeedRangeBand band = _SeedRangeBand.none;
    if (rangeComplete) {
      if (selection.isInRange) {
        band = _SeedRangeBand.full;
      } else if (selection.isRangeStart && !selection.isRangeEnd) {
        band = _SeedRangeBand.startHalf;
      } else if (selection.isRangeEnd && !selection.isRangeStart) {
        band = _SeedRangeBand.endHalf;
      }
    }
    final bool strikeThrough =
        unavailable && !(selection.isRangeStart && !rangeComplete);
    return _SeedDateCell(
      key: ValueKey<String>(
        'seed-date-picker-cell-${seedDateKey(date)}',
      ),
      data: data,
      disabled: widget.disabled,
      focused: isFocused &&
          _gridHasFocus &&
          !_pointerFocus &&
          FocusManager.instance.highlightMode == FocusHighlightMode.traditional,
      rangeBand: band,
      strikeThrough: strikeThrough,
      semanticLabel: semanticLabel,
      semanticEnabled: semanticEnabled,
      onTap: canSelect ? () => _handleDateTap(date) : null,
      cellBuilder: widget.cellBuilder,
      cellSupplementBuilder: widget.cellSupplementBuilder,
    );
  }

  Widget _buildWeekRowsGrid(
    List<List<DateTime?>> rows,
  ) {
    final List<Widget> weekWidgets = <Widget>[];
    for (final List<DateTime?> week in rows) {
      final List<Widget> cells = <Widget>[];
      for (final DateTime? date in week) {
        if (date == null) {
          cells
              .add(const Expanded(child: SizedBox(height: _dateCellMinHeight)));
        } else {
          cells.add(
            Expanded(
              child: _buildDateCell(date),
            ),
          );
        }
      }
      weekWidgets.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: cells,
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: weekWidgets,
    );
  }

  Widget _buildAnimatedGrid({
    required String animationKey,
    required Widget grid,
    required bool reduceMotion,
  }) {
    final Duration duration = reduceMotion ? SeedMotion.d3 : SeedMotion.d6;
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: SeedMotion.enter,
      switchOutCurve: SeedMotion.exit,
      layoutBuilder: (
        Widget? currentChild,
        List<Widget> previousChildren,
      ) {
        return Stack(
          alignment: Alignment.topCenter,
          children: <Widget>[
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        );
      },
      transitionBuilder: (Widget child, Animation<double> animation) {
        if (reduceMotion) {
          return FadeTransition(opacity: animation, child: child);
        }
        final Animation<double> slide = Tween<double>(
          begin: _enterFromRight ? 20 : -20,
          end: 0,
        ).animate(
          CurvedAnimation(parent: animation, curve: SeedMotion.enter),
        );
        return FadeTransition(
          opacity: animation,
          child: AnimatedBuilder(
            animation: slide,
            child: child,
            builder: (BuildContext context, Widget? animatedChild) {
              return Transform.translate(
                offset: Offset(slide.value, 0),
                child: animatedChild,
              );
            },
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<String>(animationKey),
        child: grid,
      ),
    );
  }

  Widget _buildMonthGrid(
    DateTime month,
    bool reduceMotion,
  ) {
    final List<List<DateTime?>> weeks = _buildMonthWeeks(month);
    return _buildAnimatedGrid(
      animationKey: seedDateKey(month),
      grid: _buildWeekRowsGrid(weeks),
      reduceMotion: reduceMotion,
    );
  }

  Widget _buildMonthColumn(
    DateTime month,
    bool isFirst,
    bool isLast,
    SeedColors colors,
    SeedTypography typography,
    bool reduceMotion,
    _SeedPickerLabels labels,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _buildTwoMonthHeader(month, isFirst, isLast, colors, labels),
        _buildWeekdayRow(colors, typography),
        _buildMonthGrid(month, reduceMotion),
      ],
    );
  }

  Widget _buildCalendar(
    SeedColors colors,
    SeedTypography typography,
    bool reduceMotion,
    _SeedPickerLabels labels,
  ) {
    final DateTime view = _viewDate;
    if (widget.visibleRange == SeedDatePickerVisibleRange.twoMonths) {
      final DateTime first = DateTime(view.year, view.month, 1);
      final DateTime second = _addMonths(first, 1);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: _buildMonthColumn(
              first,
              true,
              false,
              colors,
              typography,
              reduceMotion,
              labels,
            ),
          ),
          const SizedBox(width: _twoMonthsGap),
          Expanded(
            child: _buildMonthColumn(
              second,
              false,
              true,
              colors,
              typography,
              reduceMotion,
              labels,
            ),
          ),
        ],
      );
    }
    if (_isWeekLayout) {
      final List<List<DateTime?>> rows = _buildWeekRows(view)
          .map((List<DateTime> week) =>
              week.map<DateTime?>((DateTime d) => d).toList())
          .toList();
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildWeekdayRow(colors, typography),
          _buildAnimatedGrid(
            animationKey: seedDateKey(view),
            grid: _buildWeekRowsGrid(rows),
            reduceMotion: reduceMotion,
          ),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _buildWeekdayRow(colors, typography),
        _buildMonthGrid(view, reduceMotion),
      ],
    );
  }

  Widget _buildCalendarFocus(Widget calendar) {
    return Focus(
      focusNode: _gridFocusNode,
      autofocus: widget.autofocus,
      canRequestFocus: !widget.disabled,
      onKeyEvent: _handleGridKeyEvent,
      child: calendar,
    );
  }

  Widget _buildWheel(
    SeedColors colors,
    SeedRadii radii,
    bool reduceMotion,
    _SeedPickerLabels labels,
  ) {
    return _SeedDateWheel(
      year: _wheelYear,
      month: _wheelMonth,
      yearStart: _yearRangeStart,
      yearEnd: _yearRangeEnd,
      localeData: _localeData,
      small: _isWeekLayout,
      fullWidthIndicator: _isWeekLayout,
      disabled: widget.disabled,
      yearSemanticLabel: labels.yearWheel,
      monthSemanticLabel: labels.monthWheel,
      colors: colors,
      radii: radii,
      onYearChanged: (int year) {
        if (!mounted) {
          return;
        }
        setState(() {
          _wheelYear = year;
        });
      },
      onMonthChanged: (int month) {
        if (!mounted) {
          return;
        }
        setState(() {
          _wheelMonth = month;
        });
      },
      onClose: _closeWheel,
    );
  }

  Widget _buildWheelPopover(
    BuildContext context,
    SeedColors colors,
    SeedRadii radii,
    bool reduceMotion,
    _SeedPickerLabels labels,
  ) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color shadowColor =
        dark ? _wheelShadowDarkColor : _wheelShadowLightColor;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bgLayerFloating,
        borderRadius: BorderRadius.circular(radii.r3),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: shadowColor,
            offset: const Offset(0, 4),
            blurRadius: 16,
            spreadRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radii.r3),
        child: SizedBox(
          width: _wheelPopoverWidth,
          child: _buildWheel(colors, radii, reduceMotion, labels),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    SeedColors colors,
    SeedRadii radii,
    SeedTypography typography,
    bool reduceMotion,
    _SeedPickerLabels labels,
  ) {
    final Widget calendar = _buildCalendar(
      colors,
      typography,
      reduceMotion,
      labels,
    );
    if (widget.visibleRange == SeedDatePickerVisibleRange.twoMonths) {
      return _buildCalendarFocus(calendar);
    }
    if (_isWeekLayout) {
      return _buildCalendarFocus(
        Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            calendar,
            if (_wheelOpen)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _closeWheel,
                ),
              ),
            if (_wheelOpen)
              Positioned(
                top: _wheelPopoverTop,
                left: _isRtl ? null : 0,
                right: _isRtl ? 0 : null,
                child: _buildWheelPopover(
                  context,
                  colors,
                  radii,
                  reduceMotion,
                  labels,
                ),
              ),
          ],
        ),
      );
    }
    if (_wheelOpen) {
      return SizedBox(
        height: _wheelContainerHeight,
        width: double.infinity,
        child: ColoredBox(
          color: colors.bgLayerFloating,
          child: Center(
            child: _buildWheel(colors, radii, reduceMotion, labels),
          ),
        ),
      );
    }
    return _buildCalendarFocus(calendar);
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final SeedTypography typography = SeedTypography.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final _SeedPickerLabels labels = _labels;
    final bool hasGlobalHeader =
        widget.visibleRange != SeedDatePickerVisibleRange.twoMonths;
    final Widget body = _buildBody(
      context,
      colors,
      radii,
      typography,
      reduceMotion,
      labels,
    );
    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (hasGlobalHeader)
          _buildHeader(
            context,
            colors,
            radii,
            typography,
            reduceMotion,
            labels,
          ),
        body,
      ],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      enabled: !widget.disabled,
      label: widget.semanticLabel ?? labels.root,
      child: ColoredBox(
        color: colors.bgLayerFloating,
        child: content,
      ),
    );
  }
}

class _SeedCellSelection {
  const _SeedCellSelection({
    required this.isSelected,
    required this.isRangeStart,
    required this.isRangeEnd,
    required this.isInRange,
  });

  const _SeedCellSelection.none()
      : isSelected = false,
        isRangeStart = false,
        isRangeEnd = false,
        isInRange = false;

  final bool isSelected;
  final bool isRangeStart;
  final bool isRangeEnd;
  final bool isInRange;
}

enum _SeedRangeBand { none, full, startHalf, endHalf }

class _SeedDateCell extends StatefulWidget {
  const _SeedDateCell({
    super.key,
    required this.data,
    required this.disabled,
    required this.focused,
    required this.rangeBand,
    required this.strikeThrough,
    required this.semanticLabel,
    required this.semanticEnabled,
    required this.onTap,
    required this.cellBuilder,
    required this.cellSupplementBuilder,
  });

  final SeedDatePickerCellData data;
  final bool disabled;
  final bool focused;
  final _SeedRangeBand rangeBand;
  final bool strikeThrough;
  final String semanticLabel;
  final bool semanticEnabled;
  final VoidCallback? onTap;
  final SeedDatePickerCellBuilder? cellBuilder;
  final SeedDatePickerCellSupplementBuilder? cellSupplementBuilder;

  @override
  State<_SeedDateCell> createState() => _SeedDateCellState();
}

class _SeedDateCellState extends State<_SeedDateCell> {
  bool _pressed = false;
  bool _hovered = false;

  void _handlePressStateChanged(bool pressed) {
    if (!mounted || _pressed == pressed) {
      return;
    }
    setState(() {
      _pressed = pressed;
    });
  }

  void _handleHoverChanged(bool hovered) {
    if (!mounted || _hovered == hovered) {
      return;
    }
    setState(() {
      _hovered = hovered;
    });
  }

  @override
  Widget build(BuildContext context) {
    final SeedColors colors = SeedColors.of(context);
    final SeedRadii radii = SeedRadii.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final SeedDatePickerCellData data = widget.data;
    final bool readOnlyStart = data.isRangeStartReadOnly;
    final bool unavailable = data.isUnavailable;
    final bool active =
        (_pressed || _hovered) && !widget.disabled && !readOnlyStart;

    Color circleColor;
    if (readOnlyStart) {
      circleColor = colors.palette.gray600;
    } else if (data.isInRange) {
      circleColor = colors.bgTransparent;
    } else if (data.isSelected) {
      circleColor = colors.bgNeutralSolid;
    } else if (active) {
      circleColor = colors.bgTransparentPressed;
    } else if (data.isToday) {
      circleColor = colors.bgNeutralWeak;
    } else {
      circleColor = colors.bgTransparent;
    }

    Color textColor;
    if (widget.disabled || unavailable) {
      textColor = colors.fgDisabled;
    } else if (data.isInRange) {
      textColor = colors.fgNeutralMuted;
    } else if (data.isSelected) {
      textColor = colors.fgOnNeutralSolid;
    } else {
      textColor = colors.fgNeutralMuted;
    }

    final TextStyle dayStyle = SeedTypography.fromScale(
      5,
      weight: SeedTypography.medium,
    ).copyWith(
      color: textColor,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      decoration: widget.strikeThrough ? TextDecoration.lineThrough : null,
    );

    final Widget visual = AnimatedContainer(
      duration: reduceMotion ? Duration.zero : SeedMotion.colorTransition,
      curve: SeedMotion.easing,
      width: _dateVisualSize,
      height: _dateVisualSize,
      decoration: BoxDecoration(
        color: circleColor,
        shape: BoxShape.circle,
        border: widget.focused
            ? Border.all(color: colors.strokeFocusRing, width: 2)
            : null,
      ),
    );

    Widget buildContent() {
      final SeedDatePickerCellBuilder? cellBuilder = widget.cellBuilder;
      if (cellBuilder != null) {
        return Padding(
          padding: const EdgeInsets.only(top: _dateVisualTop),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: _dateVisualSize + _dateVisualGap,
            ),
            child: Center(child: cellBuilder(context, data)),
          ),
        );
      }
      final SeedDatePickerCellSupplementBuilder? supplementBuilder =
          widget.cellSupplementBuilder;
      final List<Widget> children = <Widget>[
        SizedBox(
          height: _dateVisualSize,
          child: Center(
            child: Text(
              data.formattedDay,
              maxLines: 1,
              softWrap: false,
              style: dayStyle,
            ),
          ),
        ),
      ];
      if (supplementBuilder != null) {
        children.add(const SizedBox(height: _dateVisualGap));
        children.add(supplementBuilder(context, data));
      }
      return Padding(
        padding: const EdgeInsets.only(top: _dateVisualTop),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: children,
        ),
      );
    }

    Widget? band;
    if (widget.rangeBand != _SeedRangeBand.none) {
      final Color bandColor = colors.bgNeutralWeak;
      final bool rtl = Directionality.of(context) == TextDirection.rtl;
      Widget bandChild;
      switch (widget.rangeBand) {
        case _SeedRangeBand.full:
          bandChild = ColoredBox(color: bandColor);
        case _SeedRangeBand.startHalf:
          bandChild = Align(
            alignment: rtl ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: ColoredBox(color: bandColor),
            ),
          );
        case _SeedRangeBand.endHalf:
          bandChild = Align(
            alignment: rtl ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: ColoredBox(color: bandColor),
            ),
          );
        case _SeedRangeBand.none:
          bandChild = const SizedBox.shrink();
      }
      band = Positioned(
        top: _dateVisualTop,
        left: 0,
        right: 0,
        height: _dateVisualSize,
        child: bandChild,
      );
    }

    final MouseCursor cursor;
    if (widget.onTap != null) {
      cursor = SystemMouseCursors.click;
    } else if (widget.disabled || readOnlyStart) {
      cursor = SystemMouseCursors.basic;
    } else if (unavailable) {
      cursor = SystemMouseCursors.forbidden;
    } else {
      cursor = SystemMouseCursors.basic;
    }

    final Widget pressable = SeedPressSurface(
      onTap: widget.onTap,
      enabled: widget.onTap != null,
      scaleOnPress: false,
      backgroundColor: _transparent,
      pressedBackgroundColor: _transparent,
      borderRadius: BorderRadius.circular(radii.full),
      onPressStateChanged: _handlePressStateChanged,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _dateCellMinHeight),
        child: SizedBox(
          width: double.infinity,
          child: Stack(
            alignment: Alignment.topCenter,
            children: <Widget>[
              Positioned(
                top: _dateVisualTop,
                child: visual,
              ),
              buildContent(),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      button: true,
      enabled: widget.semanticEnabled,
      selected: data.isSelected ? true : null,
      label: widget.semanticLabel,
      onTap: widget.onTap,
      child: ExcludeFocus(
        child: ExcludeSemantics(
          child: MouseRegion(
            cursor: cursor,
            onEnter: (_) => _handleHoverChanged(true),
            onExit: (_) => _handleHoverChanged(false),
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                if (band != null) band,
                pressable,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SeedDateWheel extends StatefulWidget {
  const _SeedDateWheel({
    required this.year,
    required this.month,
    required this.yearStart,
    required this.yearEnd,
    required this.localeData,
    required this.small,
    required this.fullWidthIndicator,
    required this.disabled,
    required this.yearSemanticLabel,
    required this.monthSemanticLabel,
    required this.colors,
    required this.radii,
    required this.onYearChanged,
    required this.onMonthChanged,
    required this.onClose,
  });

  final int year;
  final int month;
  final int yearStart;
  final int yearEnd;
  final _SeedLocaleData localeData;
  final bool small;
  final bool fullWidthIndicator;
  final bool disabled;
  final String yearSemanticLabel;
  final String monthSemanticLabel;
  final SeedColors colors;
  final SeedRadii radii;
  final ValueChanged<int> onYearChanged;
  final ValueChanged<int> onMonthChanged;
  final VoidCallback onClose;

  @override
  State<_SeedDateWheel> createState() => _SeedDateWheelState();
}

class _SeedDateWheelState extends State<_SeedDateWheel> {
  late FixedExtentScrollController _yearController;
  late FixedExtentScrollController _monthController;
  bool _focused = false;
  int _activeColumn = 0;

  int get _yearCount => math.max(widget.yearEnd - widget.yearStart + 1, 1);

  double get _itemExtent =>
      widget.small ? _wheelSmallItemSize : _wheelMediumItemSize;

  double get _viewportHeight =>
      widget.small ? _wheelSmallViewportHeight : _wheelMediumViewportHeight;

  @override
  void initState() {
    super.initState();
    final int initialYearIndex =
        (widget.year - widget.yearStart).clamp(0, _yearCount - 1);
    _yearController =
        FixedExtentScrollController(initialItem: initialYearIndex);
    _monthController = FixedExtentScrollController(
      initialItem: (widget.month - 1).clamp(0, 11),
    );
  }

  @override
  void dispose() {
    _yearController.dispose();
    _monthController.dispose();
    super.dispose();
  }

  void _stepYear(int delta) {
    if (widget.disabled) {
      return;
    }
    final int currentIndex = _yearController.hasClients
        ? _yearController.selectedItem
        : (widget.year - widget.yearStart).clamp(0, _yearCount - 1);
    final int nextIndex = (currentIndex + delta).clamp(0, _yearCount - 1);
    if (nextIndex == currentIndex) {
      return;
    }
    if (_yearController.hasClients) {
      _yearController.animateToItem(
        nextIndex,
        duration: SeedMotion.d3,
        curve: SeedMotion.easing,
      );
    }
    widget.onYearChanged(widget.yearStart + nextIndex);
  }

  void _stepMonth(int delta) {
    if (widget.disabled) {
      return;
    }
    final int current = widget.month;
    int next = current + delta;
    if (next > 12) {
      next = 1;
    } else if (next < 1) {
      next = 12;
    }
    if (next == current) {
      return;
    }
    if (_monthController.hasClients) {
      _monthController.animateToItem(
        next - 1,
        duration: SeedMotion.d3,
        curve: SeedMotion.easing,
      );
    }
    widget.onMonthChanged(next);
  }

  KeyEventResult _handleWheelKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      widget.onClose();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      if (_activeColumn == 0) {
        _stepYear(-1);
      } else {
        _stepMonth(-1);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      if (_activeColumn == 0) {
        _stepYear(1);
      } else {
        _stepMonth(1);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight) {
      setState(() {
        _activeColumn = _activeColumn == 0 ? 1 : 0;
      });
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      widget.onClose();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _buildColumn({
    required bool isYear,
    required FixedExtentScrollController controller,
    required int itemCount,
    required int selectedIndex,
    required String semanticsLabel,
    required String semanticsValue,
  }) {
    final double width =
        isYear ? _wheelYearColumnWidth : _wheelMonthColumnWidth;
    final double fontSize =
        widget.small ? _wheelSmallFontSize : _wheelMediumFontSize;
    final double lineHeight =
        widget.small ? _wheelSmallLineHeight : _wheelMediumLineHeight;
    final TextStyle baseStyle = TextStyle(
      fontSize: fontSize,
      height: lineHeight / fontSize,
      fontWeight: SeedTypography.medium,
      letterSpacing: 0,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
    final double indicatorInset =
        widget.fullWidthIndicator ? 0 : _wheelIndicatorInsetX;
    final Widget wheel = ListWheelScrollView.useDelegate(
      controller: controller,
      physics: const FixedExtentScrollPhysics(),
      itemExtent: _itemExtent,
      overAndUnderCenterOpacity: 1,
      onSelectedItemChanged: (int index) {
        if (isYear) {
          widget.onYearChanged(widget.yearStart + index);
        } else {
          widget.onMonthChanged(index + 1);
        }
      },
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: itemCount,
        builder: (BuildContext context, int index) {
          final bool selected = index == selectedIndex;
          final Color color = selected && !widget.disabled
              ? widget.colors.fgNeutral
              : widget.colors.fgDisabled;
          final String label = isYear
              ? widget.localeData.formatYear(widget.yearStart + index)
              : widget.localeData.formatMonth(index + 1);
          return SizedBox(
            height: _itemExtent,
            child: Align(
              alignment: isYear ? Alignment.centerRight : Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: _wheelItemPaddingX,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  style: baseStyle.copyWith(color: color),
                ),
              ),
            ),
          );
        },
      ),
    );
    final bool activeColumn = _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional &&
        ((isYear && _activeColumn == 0) || (!isYear && _activeColumn == 1));
    return SizedBox(
      width: width,
      height: _viewportHeight,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            left: indicatorInset,
            right: indicatorInset,
            top: (_viewportHeight - _itemExtent) / 2,
            height: _itemExtent,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: widget.colors.bgNeutralWeak,
                borderRadius: BorderRadius.circular(widget.radii.r2),
                border: activeColumn
                    ? Border.all(color: widget.colors.strokeFocusRing, width: 2)
                    : null,
              ),
            ),
          ),
          Semantics(
            container: true,
            label: semanticsLabel,
            value: semanticsValue,
            increasedValue: isYear
                ? widget.localeData.formatYear(
                    (widget.year + 1).clamp(widget.yearStart, widget.yearEnd),
                  )
                : widget.localeData.formatMonth(
                    widget.month == 12 ? 1 : widget.month + 1,
                  ),
            decreasedValue: isYear
                ? widget.localeData.formatYear(
                    (widget.year - 1).clamp(widget.yearStart, widget.yearEnd),
                  )
                : widget.localeData.formatMonth(
                    widget.month == 1 ? 12 : widget.month - 1,
                  ),
            onIncrease: widget.disabled
                ? null
                : () {
                    if (isYear) {
                      _stepYear(1);
                    } else {
                      _stepMonth(1);
                    }
                  },
            onDecrease: widget.disabled
                ? null
                : () {
                    if (isYear) {
                      _stepYear(-1);
                    } else {
                      _stepMonth(-1);
                    }
                  },
            child: ExcludeSemantics(child: wheel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int yearIndex =
        (widget.year - widget.yearStart).clamp(0, _yearCount - 1);
    final Widget columns = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _buildColumn(
          isYear: true,
          controller: _yearController,
          itemCount: _yearCount,
          selectedIndex: yearIndex,
          semanticsLabel: widget.yearSemanticLabel,
          semanticsValue: widget.localeData.formatYear(widget.year),
        ),
        _buildColumn(
          isYear: false,
          controller: _monthController,
          itemCount: 12,
          selectedIndex: widget.month - 1,
          semanticsLabel: widget.monthSemanticLabel,
          semanticsValue: widget.localeData.formatMonth(widget.month),
        ),
      ],
    );
    return Focus(
      autofocus: true,
      onFocusChange: (bool focused) {
        if (_focused != focused && mounted) {
          setState(() {
            _focused = focused;
          });
        }
      },
      onKeyEvent: _handleWheelKeyEvent,
      child: SizedBox(
        height: _viewportHeight,
        child: Center(child: columns),
      ),
    );
  }
}

Future<DateTime?> showSeedDatePicker({
  required BuildContext context,
  DateTime? initialDate,
  DateTime? minDate,
  DateTime? maxDate,
  DateTime? initialViewDate,
  List<DateTime> disabledDates = const <DateTime>[],
  SeedDatePickerPredicate? dateEnabled,
  SeedDatePickerVisibleRange visibleRange = SeedDatePickerVisibleRange.month,
  String locale = 'ko-KR',
  int? weekStartsOn,
  DateTime? today,
  String? title,
  String? description,
  String? semanticLabel,
  String? confirmLabel,
  String? cancelLabel,
  SeedDatePickerLabels? labels,
  SeedDatePickerCellBuilder? cellBuilder,
  SeedDatePickerCellSupplementBuilder? cellSupplementBuilder,
  bool showCloseButton = false,
  bool barrierDismissible = true,
  Color? barrierColor,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) {
  assert(
    weekStartsOn == null || (weekStartsOn >= 0 && weekStartsOn <= 6),
    'weekStartsOn must be between 0 and 6.',
  );
  assert(
    cellBuilder == null || cellSupplementBuilder == null,
    'Provide either cellBuilder or cellSupplementBuilder, not both.',
  );
  final _SeedLocaleData localeData = _SeedLocaleData.forLocale(locale);
  return showSeedDialog<DateTime>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    barrierLabel: barrierLabel,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    builder: (BuildContext dialogContext) {
      return _SeedDatePickerDialogHost(
        title: title,
        description: description,
        semanticLabel: semanticLabel,
        showCloseButton: showCloseButton,
        initialDate: initialDate,
        minDate: minDate,
        maxDate: maxDate,
        initialViewDate: initialViewDate,
        disabledDates: disabledDates,
        dateEnabled: dateEnabled,
        visibleRange: visibleRange,
        locale: locale,
        weekStartsOn: weekStartsOn,
        today: today,
        labels: labels,
        cellBuilder: cellBuilder,
        cellSupplementBuilder: cellSupplementBuilder,
        confirmLabel: confirmLabel ?? localeData.selectLabel,
        cancelLabel: cancelLabel ?? localeData.cancelLabel,
      );
    },
  );
}

class _SeedDatePickerDialogHost extends StatefulWidget {
  const _SeedDatePickerDialogHost({
    required this.initialDate,
    required this.minDate,
    required this.maxDate,
    required this.initialViewDate,
    required this.disabledDates,
    required this.dateEnabled,
    required this.visibleRange,
    required this.locale,
    required this.weekStartsOn,
    required this.today,
    required this.title,
    required this.description,
    required this.semanticLabel,
    required this.showCloseButton,
    required this.labels,
    required this.cellBuilder,
    required this.cellSupplementBuilder,
    required this.confirmLabel,
    required this.cancelLabel,
  });

  final DateTime? initialDate;
  final DateTime? minDate;
  final DateTime? maxDate;
  final DateTime? initialViewDate;
  final List<DateTime> disabledDates;
  final SeedDatePickerPredicate? dateEnabled;
  final SeedDatePickerVisibleRange visibleRange;
  final String locale;
  final int? weekStartsOn;
  final DateTime? today;
  final String? title;
  final String? description;
  final String? semanticLabel;
  final bool showCloseButton;
  final SeedDatePickerLabels? labels;
  final SeedDatePickerCellBuilder? cellBuilder;
  final SeedDatePickerCellSupplementBuilder? cellSupplementBuilder;
  final String confirmLabel;
  final String cancelLabel;

  @override
  State<_SeedDatePickerDialogHost> createState() =>
      _SeedDatePickerDialogHostState();
}

class _SeedDatePickerDialogHostState extends State<_SeedDatePickerDialogHost> {
  DateTime? _selected;

  @override
  void initState() {
    super.initState();
    _selected =
        widget.initialDate == null ? null : seedDateOnly(widget.initialDate!);
  }

  @override
  Widget build(BuildContext context) {
    return SeedDialog(
      title: widget.title,
      description: widget.description,
      showCloseButton: widget.showCloseButton,
      semanticLabel: widget.semanticLabel,
      content: SeedDatePicker(
        defaultValue: _selected,
        defaultViewDate: widget.initialViewDate,
        onValueChange: (DateTime date) {
          setState(() {
            _selected = date;
          });
        },
        today: widget.today,
        locale: widget.locale,
        weekStartsOn: widget.weekStartsOn,
        minDate: widget.minDate,
        maxDate: widget.maxDate,
        disabledDates: widget.disabledDates,
        dateEnabled: widget.dateEnabled,
        visibleRange: widget.visibleRange,
        labels: widget.labels,
        cellBuilder: widget.cellBuilder,
        cellSupplementBuilder: widget.cellSupplementBuilder,
      ),
      actions: <Widget>[
        SeedButton(
          label: widget.cancelLabel,
          variant: SeedButtonVariant.neutralOutline,
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        SeedButton(
          label: widget.confirmLabel,
          variant: SeedButtonVariant.brandSolid,
          onPressed: _selected == null
              ? null
              : () {
                  Navigator.of(context).pop(_selected);
                },
        ),
      ],
    );
  }
}

Future<SeedDateRange?> showSeedDateRangePicker({
  required BuildContext context,
  SeedDateRange? initialRange,
  DateTime? minDate,
  DateTime? maxDate,
  DateTime? initialViewDate,
  List<DateTime> disabledDates = const <DateTime>[],
  SeedDatePickerPredicate? dateEnabled,
  SeedDatePickerVisibleRange visibleRange = SeedDatePickerVisibleRange.month,
  String locale = 'ko-KR',
  int? weekStartsOn,
  DateTime? today,
  String? title,
  String? description,
  String? semanticLabel,
  String? confirmLabel,
  String? cancelLabel,
  SeedDatePickerLabels? labels,
  SeedDatePickerCellBuilder? cellBuilder,
  SeedDatePickerCellSupplementBuilder? cellSupplementBuilder,
  bool showCloseButton = false,
  bool barrierDismissible = true,
  Color? barrierColor,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) {
  assert(
    weekStartsOn == null || (weekStartsOn >= 0 && weekStartsOn <= 6),
    'weekStartsOn must be between 0 and 6.',
  );
  assert(
    cellBuilder == null || cellSupplementBuilder == null,
    'Provide either cellBuilder or cellSupplementBuilder, not both.',
  );
  final _SeedLocaleData localeData = _SeedLocaleData.forLocale(locale);
  return showSeedDialog<SeedDateRange>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    barrierLabel: barrierLabel,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    builder: (BuildContext dialogContext) {
      return _SeedDateRangePickerDialogHost(
        title: title,
        description: description,
        semanticLabel: semanticLabel,
        showCloseButton: showCloseButton,
        initialRange: initialRange,
        minDate: minDate,
        maxDate: maxDate,
        initialViewDate: initialViewDate,
        disabledDates: disabledDates,
        dateEnabled: dateEnabled,
        visibleRange: visibleRange,
        locale: locale,
        weekStartsOn: weekStartsOn,
        today: today,
        labels: labels,
        cellBuilder: cellBuilder,
        cellSupplementBuilder: cellSupplementBuilder,
        confirmLabel: confirmLabel ?? localeData.selectLabel,
        cancelLabel: cancelLabel ?? localeData.cancelLabel,
      );
    },
  );
}

class _SeedDateRangePickerDialogHost extends StatefulWidget {
  const _SeedDateRangePickerDialogHost({
    required this.initialRange,
    required this.minDate,
    required this.maxDate,
    required this.initialViewDate,
    required this.disabledDates,
    required this.dateEnabled,
    required this.visibleRange,
    required this.locale,
    required this.weekStartsOn,
    required this.today,
    required this.title,
    required this.description,
    required this.semanticLabel,
    required this.showCloseButton,
    required this.labels,
    required this.cellBuilder,
    required this.cellSupplementBuilder,
    required this.confirmLabel,
    required this.cancelLabel,
  });

  final SeedDateRange? initialRange;
  final DateTime? minDate;
  final DateTime? maxDate;
  final DateTime? initialViewDate;
  final List<DateTime> disabledDates;
  final SeedDatePickerPredicate? dateEnabled;
  final SeedDatePickerVisibleRange visibleRange;
  final String locale;
  final int? weekStartsOn;
  final DateTime? today;
  final String? title;
  final String? description;
  final String? semanticLabel;
  final bool showCloseButton;
  final SeedDatePickerLabels? labels;
  final SeedDatePickerCellBuilder? cellBuilder;
  final SeedDatePickerCellSupplementBuilder? cellSupplementBuilder;
  final String confirmLabel;
  final String cancelLabel;

  @override
  State<_SeedDateRangePickerDialogHost> createState() =>
      _SeedDateRangePickerDialogHostState();
}

class _SeedDateRangePickerDialogHostState
    extends State<_SeedDateRangePickerDialogHost> {
  SeedDateRange? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialRange?.normalized();
  }

  @override
  Widget build(BuildContext context) {
    final bool canConfirm = _selected != null && _selected!.end != null;
    return SeedDialog(
      title: widget.title,
      description: widget.description,
      showCloseButton: widget.showCloseButton,
      semanticLabel: widget.semanticLabel,
      content: SeedDateRangePicker(
        defaultValue: _selected,
        defaultViewDate: widget.initialViewDate,
        onValueChange: (SeedDateRange range) {
          setState(() {
            _selected = range;
          });
        },
        today: widget.today,
        locale: widget.locale,
        weekStartsOn: widget.weekStartsOn,
        minDate: widget.minDate,
        maxDate: widget.maxDate,
        disabledDates: widget.disabledDates,
        dateEnabled: widget.dateEnabled,
        visibleRange: widget.visibleRange,
        labels: widget.labels,
        cellBuilder: widget.cellBuilder,
        cellSupplementBuilder: widget.cellSupplementBuilder,
      ),
      actions: <Widget>[
        SeedButton(
          label: widget.cancelLabel,
          variant: SeedButtonVariant.neutralOutline,
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        SeedButton(
          label: widget.confirmLabel,
          variant: SeedButtonVariant.brandSolid,
          onPressed: canConfirm
              ? () {
                  Navigator.of(context).pop(_selected);
                }
              : null,
        ),
      ],
    );
  }
}

Future<DateTime?> showSeedDatePickerSheet({
  required BuildContext context,
  DateTime? initialDate,
  DateTime? minDate,
  DateTime? maxDate,
  DateTime? initialViewDate,
  List<DateTime> disabledDates = const <DateTime>[],
  SeedDatePickerPredicate? dateEnabled,
  SeedDatePickerVisibleRange visibleRange = SeedDatePickerVisibleRange.month,
  String locale = 'ko-KR',
  int? weekStartsOn,
  DateTime? today,
  String? title,
  String? description,
  String? semanticLabel,
  String? confirmLabel,
  String? cancelLabel,
  SeedDatePickerLabels? labels,
  SeedDatePickerCellBuilder? cellBuilder,
  SeedDatePickerCellSupplementBuilder? cellSupplementBuilder,
  bool showHandle = true,
  bool showCloseButton = true,
  bool barrierDismissible = true,
  bool enableDrag = true,
  Color? barrierColor,
  Color? backgroundColor,
  String? barrierLabel,
  String? closeButtonSemanticLabel,
  bool useRootNavigator = true,
  double maxWidth = 480,
  double maxHeightFraction = 0.9,
  RouteSettings? routeSettings,
}) {
  assert(
    weekStartsOn == null || (weekStartsOn >= 0 && weekStartsOn <= 6),
    'weekStartsOn must be between 0 and 6.',
  );
  assert(
    cellBuilder == null || cellSupplementBuilder == null,
    'Provide either cellBuilder or cellSupplementBuilder, not both.',
  );
  assert(maxWidth > 0);
  assert(maxHeightFraction > 0 && maxHeightFraction <= 1);
  final _SeedLocaleData localeData = _SeedLocaleData.forLocale(locale);
  return showSeedBottomSheet<DateTime>(
    context: context,
    title: title,
    description: description,
    showHandle: showHandle,
    showCloseButton: showCloseButton,
    isDismissible: barrierDismissible,
    enableDrag: enableDrag,
    useRootNavigator: useRootNavigator,
    maxWidth: maxWidth,
    maxHeightFraction: maxHeightFraction,
    barrierColor: barrierColor,
    backgroundColor: backgroundColor,
    barrierLabel: barrierLabel,
    closeButtonSemanticLabel: closeButtonSemanticLabel,
    routeSettings: routeSettings,
    builder: (BuildContext sheetContext) {
      return _SeedDatePickerSheetHost(
        initialDate: initialDate,
        minDate: minDate,
        maxDate: maxDate,
        initialViewDate: initialViewDate,
        disabledDates: disabledDates,
        dateEnabled: dateEnabled,
        visibleRange: visibleRange,
        locale: locale,
        weekStartsOn: weekStartsOn,
        today: today,
        semanticLabel: semanticLabel,
        labels: labels,
        cellBuilder: cellBuilder,
        cellSupplementBuilder: cellSupplementBuilder,
        confirmLabel: confirmLabel ?? localeData.selectLabel,
        cancelLabel: cancelLabel ?? localeData.cancelLabel,
      );
    },
  );
}

class _SeedDatePickerSheetHost extends StatefulWidget {
  const _SeedDatePickerSheetHost({
    required this.initialDate,
    required this.minDate,
    required this.maxDate,
    required this.initialViewDate,
    required this.disabledDates,
    required this.dateEnabled,
    required this.visibleRange,
    required this.locale,
    required this.weekStartsOn,
    required this.today,
    required this.semanticLabel,
    required this.labels,
    required this.cellBuilder,
    required this.cellSupplementBuilder,
    required this.confirmLabel,
    required this.cancelLabel,
  });

  final DateTime? initialDate;
  final DateTime? minDate;
  final DateTime? maxDate;
  final DateTime? initialViewDate;
  final List<DateTime> disabledDates;
  final SeedDatePickerPredicate? dateEnabled;
  final SeedDatePickerVisibleRange visibleRange;
  final String locale;
  final int? weekStartsOn;
  final DateTime? today;
  final String? semanticLabel;
  final SeedDatePickerLabels? labels;
  final SeedDatePickerCellBuilder? cellBuilder;
  final SeedDatePickerCellSupplementBuilder? cellSupplementBuilder;
  final String confirmLabel;
  final String cancelLabel;

  @override
  State<_SeedDatePickerSheetHost> createState() =>
      _SeedDatePickerSheetHostState();
}

class _SeedDatePickerSheetHostState extends State<_SeedDatePickerSheetHost> {
  DateTime? _selected;

  @override
  void initState() {
    super.initState();
    _selected =
        widget.initialDate == null ? null : seedDateOnly(widget.initialDate!);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SeedDatePicker(
          defaultValue: _selected,
          defaultViewDate: widget.initialViewDate,
          onValueChange: (DateTime date) {
            setState(() {
              _selected = date;
            });
          },
          today: widget.today,
          locale: widget.locale,
          weekStartsOn: widget.weekStartsOn,
          minDate: widget.minDate,
          maxDate: widget.maxDate,
          disabledDates: widget.disabledDates,
          dateEnabled: widget.dateEnabled,
          visibleRange: widget.visibleRange,
          semanticLabel: widget.semanticLabel,
          labels: widget.labels,
          cellBuilder: widget.cellBuilder,
          cellSupplementBuilder: widget.cellSupplementBuilder,
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: SeedButton(
                label: widget.cancelLabel,
                variant: SeedButtonVariant.neutralWeak,
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SeedButton(
                label: widget.confirmLabel,
                variant: SeedButtonVariant.brandSolid,
                onPressed: _selected == null
                    ? null
                    : () {
                        Navigator.of(context).pop(_selected);
                      },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

Future<SeedDateRange?> showSeedDateRangePickerSheet({
  required BuildContext context,
  SeedDateRange? initialRange,
  DateTime? minDate,
  DateTime? maxDate,
  DateTime? initialViewDate,
  List<DateTime> disabledDates = const <DateTime>[],
  SeedDatePickerPredicate? dateEnabled,
  SeedDatePickerVisibleRange visibleRange = SeedDatePickerVisibleRange.month,
  String locale = 'ko-KR',
  int? weekStartsOn,
  DateTime? today,
  String? title,
  String? description,
  String? semanticLabel,
  String? confirmLabel,
  String? cancelLabel,
  SeedDatePickerLabels? labels,
  SeedDatePickerCellBuilder? cellBuilder,
  SeedDatePickerCellSupplementBuilder? cellSupplementBuilder,
  bool showHandle = true,
  bool showCloseButton = true,
  bool barrierDismissible = true,
  bool enableDrag = true,
  Color? barrierColor,
  Color? backgroundColor,
  String? barrierLabel,
  String? closeButtonSemanticLabel,
  bool useRootNavigator = true,
  double maxWidth = 480,
  double maxHeightFraction = 0.9,
  RouteSettings? routeSettings,
}) {
  assert(
    weekStartsOn == null || (weekStartsOn >= 0 && weekStartsOn <= 6),
    'weekStartsOn must be between 0 and 6.',
  );
  assert(
    cellBuilder == null || cellSupplementBuilder == null,
    'Provide either cellBuilder or cellSupplementBuilder, not both.',
  );
  assert(maxWidth > 0);
  assert(maxHeightFraction > 0 && maxHeightFraction <= 1);
  final _SeedLocaleData localeData = _SeedLocaleData.forLocale(locale);
  return showSeedBottomSheet<SeedDateRange>(
    context: context,
    title: title,
    description: description,
    showHandle: showHandle,
    showCloseButton: showCloseButton,
    isDismissible: barrierDismissible,
    enableDrag: enableDrag,
    useRootNavigator: useRootNavigator,
    maxWidth: maxWidth,
    maxHeightFraction: maxHeightFraction,
    barrierColor: barrierColor,
    backgroundColor: backgroundColor,
    barrierLabel: barrierLabel,
    closeButtonSemanticLabel: closeButtonSemanticLabel,
    routeSettings: routeSettings,
    builder: (BuildContext sheetContext) {
      return _SeedDateRangePickerSheetHost(
        initialRange: initialRange,
        minDate: minDate,
        maxDate: maxDate,
        initialViewDate: initialViewDate,
        disabledDates: disabledDates,
        dateEnabled: dateEnabled,
        visibleRange: visibleRange,
        locale: locale,
        weekStartsOn: weekStartsOn,
        today: today,
        semanticLabel: semanticLabel,
        labels: labels,
        cellBuilder: cellBuilder,
        cellSupplementBuilder: cellSupplementBuilder,
        confirmLabel: confirmLabel ?? localeData.selectLabel,
        cancelLabel: cancelLabel ?? localeData.cancelLabel,
      );
    },
  );
}

class _SeedDateRangePickerSheetHost extends StatefulWidget {
  const _SeedDateRangePickerSheetHost({
    required this.initialRange,
    required this.minDate,
    required this.maxDate,
    required this.initialViewDate,
    required this.disabledDates,
    required this.dateEnabled,
    required this.visibleRange,
    required this.locale,
    required this.weekStartsOn,
    required this.today,
    required this.semanticLabel,
    required this.labels,
    required this.cellBuilder,
    required this.cellSupplementBuilder,
    required this.confirmLabel,
    required this.cancelLabel,
  });

  final SeedDateRange? initialRange;
  final DateTime? minDate;
  final DateTime? maxDate;
  final DateTime? initialViewDate;
  final List<DateTime> disabledDates;
  final SeedDatePickerPredicate? dateEnabled;
  final SeedDatePickerVisibleRange visibleRange;
  final String locale;
  final int? weekStartsOn;
  final DateTime? today;
  final String? semanticLabel;
  final SeedDatePickerLabels? labels;
  final SeedDatePickerCellBuilder? cellBuilder;
  final SeedDatePickerCellSupplementBuilder? cellSupplementBuilder;
  final String confirmLabel;
  final String cancelLabel;

  @override
  State<_SeedDateRangePickerSheetHost> createState() =>
      _SeedDateRangePickerSheetHostState();
}

class _SeedDateRangePickerSheetHostState
    extends State<_SeedDateRangePickerSheetHost> {
  SeedDateRange? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialRange?.normalized();
  }

  @override
  Widget build(BuildContext context) {
    final bool canConfirm = _selected != null && _selected!.end != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SeedDateRangePicker(
          defaultValue: _selected,
          defaultViewDate: widget.initialViewDate,
          onValueChange: (SeedDateRange range) {
            setState(() {
              _selected = range;
            });
          },
          today: widget.today,
          locale: widget.locale,
          weekStartsOn: widget.weekStartsOn,
          minDate: widget.minDate,
          maxDate: widget.maxDate,
          disabledDates: widget.disabledDates,
          dateEnabled: widget.dateEnabled,
          visibleRange: widget.visibleRange,
          semanticLabel: widget.semanticLabel,
          labels: widget.labels,
          cellBuilder: widget.cellBuilder,
          cellSupplementBuilder: widget.cellSupplementBuilder,
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: SeedButton(
                label: widget.cancelLabel,
                variant: SeedButtonVariant.neutralWeak,
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SeedButton(
                label: widget.confirmLabel,
                variant: SeedButtonVariant.brandSolid,
                onPressed: canConfirm
                    ? () {
                        Navigator.of(context).pop(_selected);
                      }
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
