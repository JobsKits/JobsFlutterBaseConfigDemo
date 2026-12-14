import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：在 Material 页面提供 iOS 日期选择器的日期与时间选项。

/// Builds the Android presentation for the Cupertino modes without a Material
/// date-only equivalent. Null asks the caller to retain the source picker.
Widget? adaptCupertinoDateMode(cupertino.CupertinoDatePicker source) {
  if (source.selectionOverlayBuilder != null ||
      source.mode == cupertino.CupertinoDatePickerMode.date) {
    return null;
  }
  return _MaterialDateModes(
    key: source.key,
    source: source,
  );
}

class _MaterialDateModes extends StatefulWidget {
  const _MaterialDateModes({
    super.key,
    required this.source,
  });

  final cupertino.CupertinoDatePicker source;

  @override
  State<_MaterialDateModes> createState() => _MaterialDateModesState();
}

class _MaterialDateModesState extends State<_MaterialDateModes> {
  late DateTime _selection = widget.source.initialDateTime;

  cupertino.CupertinoDatePicker get _source => widget.source;

  @override
  void didUpdateWidget(covariant _MaterialDateModes oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_source.mode != oldWidget.source.mode) {
      _selection = _source.initialDateTime;
    }
  }

  void _select(DateTime value) {
    if (value == _selection) return;
    setState(() => _selection = value);
    _source.onDateTimeChanged(value);
  }

  Iterable<DateTime> _times(DateTime day) sync* {
    final step = _source.minuteInterval;
    for (var hour = 0; hour < 24; hour++) {
      for (var minute = 0; minute < 60; minute += step) {
        final value = DateTime(
          day.year,
          day.month,
          day.day,
          hour,
          minute,
        );
        if (value.hour == hour && value.minute == minute && _validTime(value)) {
          yield value;
        }
      }
    }
  }

  bool _validTime(DateTime value) =>
      !(_source.minimumDate?.isAfter(value) ?? false) &&
      !(_source.maximumDate?.isBefore(value) ?? false) &&
      (_source.selectableDayPredicate?.call(value) ?? true);

  DateTime? _closestTime(
    Iterable<DateTime> options,
    int hour,
    int minute,
  ) {
    DateTime? best;
    var distance = 24 * 60;
    final target = hour * 60 + minute;
    for (final value in options) {
      final delta = (value.hour * 60 + value.minute - target).abs();
      if (delta < distance) {
        distance = delta;
        best = value;
      }
    }
    return best;
  }

  int get _firstYear => math.max(
    _source.minimumYear,
    _source.minimumDate?.year ?? _source.minimumYear,
  );

  int get _lastYear => math.min(
    _source.maximumYear ?? math.max(9999, _selection.year),
    _source.maximumDate?.year ?? math.max(9999, _selection.year),
  );

  bool _validMonth(DateTime month) {
    if (month.year < _firstYear || month.year > _lastYear) return false;
    final lower = _source.minimumDate;
    final upper = _source.maximumDate;
    if (lower != null && DateTime(lower.year, lower.month).isAfter(month)) {
      return false;
    }
    if (upper != null && DateTime(upper.year, upper.month).isBefore(month)) {
      return false;
    }
    return _source.selectableDayPredicate?.call(month) ?? true;
  }

  DateTime? _closestMonth(int year) {
    final month = _selection.month;
    for (var delta = 0; delta < 12; delta++) {
      for (final candidate in {month - delta, month + delta}) {
        if (candidate < 1 || candidate > 12) continue;
        final value = DateTime(year, candidate);
        if (_validMonth(value)) return value;
      }
    }
    return null;
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = _selection;
    final first = material.DateUtils.dateOnly(
      _source.minimumDate ?? DateTime(math.min(1, now.year)),
    );
    final last = material.DateUtils.dateOnly(
      _source.maximumDate ??
          DateTime(
            math.max(9999, now.year),
            12,
            31,
          ),
    );
    final day = material.DateUtils.dateOnly(now);
    if (first.isAfter(last)) return;
    final initial =
        day.isBefore(first) || day.isAfter(last) || _times(day).isEmpty
        ? null
        : day;

    final selected = await material.showDatePicker(
      context: context,
      initialDate: initial,
      currentDate: day.isBefore(first)
          ? first
          : day.isAfter(last)
          ? last
          : day,
      firstDate: first,
      lastDate: last,
      selectableDayPredicate: (date) => _times(date).isNotEmpty,
    );
    if (!mounted || selected == null) return;
    final value = _closestTime(
      _times(selected),
      now.hour,
      now.minute,
    );
    if (value != null) _select(value);
  }

  Future<void> _pickYear(BuildContext context) async {
    final year = await material.showDialog<int>(
      context: context,
      builder: (context) => _MaterialYearDialog(
        firstYear: _firstYear,
        lastYear: _lastYear,
        selectedYear: _selection.year,
        hasMonth: (year) => _closestMonth(year) != null,
      ),
    );
    if (!mounted || year == null) return;
    final value = _closestMonth(year);
    if (value != null) _select(value);
  }

  @override
  Widget build(BuildContext context) {
    final strings = material.MaterialLocalizations.of(context);
    final content = switch (_source.mode) {
      cupertino.CupertinoDatePickerMode.time => _buildTime(strings),
      cupertino.CupertinoDatePickerMode.dateAndTime => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          material.OutlinedButton(
            onPressed: () => _pickDate(context),
            child: Text(strings.formatFullDate(_selection)),
          ),
          _buildTime(strings),
        ],
      ),
      cupertino.CupertinoDatePickerMode.monthYear => _buildMonthYear(
        context,
        strings,
      ),
      cupertino.CupertinoDatePickerMode.date => const SizedBox.shrink(),
    };
    final background = cupertino.CupertinoDynamicColor.maybeResolve(
      _source.backgroundColor,
      context,
    );
    return material.Material(
      type: background == null
          ? material.MaterialType.transparency
          : material.MaterialType.canvas,
      color: background,
      child: Center(
        child: content,
      ),
    );
  }

  Widget _buildTime(material.MaterialLocalizations strings) {
    final options = _times(_selection).toList(
      growable: false,
    );
    final minuteOptions = [
      for (var minute = 0; minute < 60; minute += _source.minuteInterval)
        minute,
      // Retain the original selection if the source interval changes.
      if (_selection.minute % _source.minuteInterval != 0) _selection.minute,
    ];
    final currentPeriod = _selection.hour ~/ 12;
    final hourChoices = _source.use24hFormat ? 24 : 12;
    final firstHour = _source.use24hFormat ? 0 : currentPeriod * 12;

    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _choice(
          label: strings.timePickerHourLabel,
          current: _selection.hour,
          choices: Iterable.generate(
            hourChoices,
            (index) => firstHour + index,
          ),
          labelFor: (hour) => _source.use24hFormat
              ? strings.formatHour(
                  material.TimeOfDay(
                    hour: hour,
                    minute: 0,
                  ),
                  alwaysUse24HourFormat: true,
                )
              : strings.formatDecimal(hour % 12 == 0 ? 12 : hour % 12),
          isEnabled: (hour) => options.any((date) => date.hour == hour),
          onChanged: (hour) {
            final time = _closestTime(
              options.where((date) => date.hour == hour),
              hour,
              _selection.minute,
            );
            if (time != null) _select(time);
          },
        ),
        if (_source.showTimeSeparator) const Text(':'),
        _choice(
          label: strings.timePickerMinuteLabel,
          current: _selection.minute,
          choices: minuteOptions,
          labelFor: (minute) => strings.formatMinute(
            material.TimeOfDay(
              hour: 0,
              minute: minute,
            ),
          ),
          isEnabled: (minute) => options.any(
            (date) => date.hour == _selection.hour && date.minute == minute,
          ),
          onChanged: (minute) {
            final time = DateTime(
              _selection.year,
              _selection.month,
              _selection.day,
              _selection.hour,
              minute,
            );
            if (_validTime(time)) _select(time);
          },
        ),
        if (!_source.use24hFormat)
          _choice(
            current: currentPeriod,
            choices: const [0, 1],
            labelFor: (period) => period == 0
                ? strings.anteMeridiemAbbreviation
                : strings.postMeridiemAbbreviation,
            isEnabled: (period) =>
                options.any((date) => date.hour ~/ 12 == period),
            onChanged: (period) {
              final time = _closestTime(
                options.where((date) => date.hour ~/ 12 == period),
                _selection.hour % 12 + period * 12,
                _selection.minute,
              );
              if (time != null) _select(time);
            },
          ),
      ],
    );
  }

  Widget _buildMonthYear(
    BuildContext context,
    material.MaterialLocalizations strings,
  ) {
    final monthStrings = cupertino.CupertinoLocalizations.of(context);
    final order = _source.dateOrder ?? monthStrings.datePickerDateOrder;
    final yearFirst =
        order == cupertino.DatePickerDateOrder.ymd ||
        order == cupertino.DatePickerDateOrder.ydm;

    final year = material.OutlinedButton(
      onPressed: _firstYear < _lastYear ? () => _pickYear(context) : null,
      child: Text(strings.formatYear(_selection)),
    );
    final month = _choice(
      current: _selection.month,
      choices: Iterable.generate(
        12,
        (index) => index + 1,
      ),
      labelFor: monthStrings.datePickerStandaloneMonth,
      isEnabled: (month) => _validMonth(DateTime(_selection.year, month)),
      onChanged: (month) => _select(DateTime(_selection.year, month)),
    );
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: yearFirst ? [year, month] : [month, year],
    );
  }

  Widget _choice({
    String? label,
    required int current,
    required Iterable<int> choices,
    required String Function(int) labelFor,
    required bool Function(int) isEnabled,
    required ValueChanged<int> onChanged,
  }) {
    return Semantics(
      label: label,
      child: material.DropdownButton<int>(
        value: current,
        onChanged: (value) {
          if (value != null && isEnabled(value)) onChanged(value);
        },
        items: [
          for (final value in choices)
            material.DropdownMenuItem(
              value: value,
              enabled: isEnabled(value),
              child: Text(labelFor(value)),
            ),
        ],
      ),
    );
  }
}

class _MaterialYearDialog extends StatefulWidget {
  const _MaterialYearDialog({
    required this.firstYear,
    required this.lastYear,
    required this.selectedYear,
    required this.hasMonth,
  });

  final int firstYear;
  final int lastYear;
  final int selectedYear;
  final bool Function(int) hasMonth;

  @override
  State<_MaterialYearDialog> createState() => _MaterialYearDialogState();
}

class _MaterialYearDialogState extends State<_MaterialYearDialog> {
  static const _rowHeight = 48.0;
  late final _controller = ScrollController(
    initialScrollOffset: math.max(
      0,
      (widget.selectedYear - widget.firstYear - 2) * _rowHeight,
    ),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = material.MaterialLocalizations.of(context);
    return material.SimpleDialog(
      title: Text(strings.selectYearSemanticsLabel),
      children: [
        SizedBox(
          width: 240,
          height: 240,
          child: ListView.builder(
            controller: _controller,
            itemExtent: _rowHeight,
            itemCount: widget.lastYear - widget.firstYear + 1,
            itemBuilder: (context, index) {
              final year = widget.firstYear + index;
              final enabled = widget.hasMonth(year);
              return material.ListTile(
                enabled: enabled,
                selected: year == widget.selectedYear,
                title: Text(strings.formatYear(DateTime(year))),
                onTap: enabled ? () => Navigator.pop(context, year) : null,
              );
            },
          ),
        ),
      ],
    );
  }
}
