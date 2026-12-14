import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'cupertino_date_modes.dart' show adaptCupertinoDateMode;
import 'dialog_ui.dart';
import 'form_ui.dart' show withCupertinoInputSurface;
import 'platform.dart';

// 作用：适配年、日、日期范围、时间和倒计时选择器。

/// Opens a Gregorian calendar dialog or an iOS date wheel. The returned value
/// changes only on confirmation and is null on cancellation.
Future<DateTime?> showJobsDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  bool Function(DateTime)? selectableDayPredicate,
  String? title,
  String? cancelText,
  String? confirmText,
  bool useRootNavigator = true,
  bool barrierDismissible = true,
  RouteSettings? routeSettings,
}) {
  final initial = material.DateUtils.dateOnly(initialDate);
  final first = material.DateUtils.dateOnly(firstDate);
  final last = material.DateUtils.dateOnly(lastDate);
  if (initial.isBefore(first) ||
      initial.isAfter(last) ||
      !(selectableDayPredicate?.call(initial) ?? true)) {
    throw ArgumentError.value(
      initialDate,
      'initialDate',
      'Date is unavailable',
    );
  }

  if (!useCupertinoUi) {
    return material.showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      selectableDayPredicate: selectableDayPredicate,
      helpText: title,
      cancelText: cancelText,
      confirmText: confirmText,
      useRootNavigator: useRootNavigator,
      barrierDismissible: barrierDismissible,
      routeSettings: routeSettings,
    );
  }
  return showJobsActionSheet<DateTime>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierDismissible: barrierDismissible,
    routeSettings: routeSettings,
    builder: (_) => _CupertinoDateSheet(
      firstDate: first,
      lastDate: last,
      initialDate: initial,
      isSelectable: selectableDayPredicate,
      title: title,
      cancelText: cancelText,
      confirmText: confirmText,
    ),
  );
}

class _CupertinoDateSheet extends StatefulWidget {
  const _CupertinoDateSheet({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.initialDate,
    this.isSelectable,
    this.title,
    this.cancelText,
    this.confirmText,
  });

  final DateTime firstDate;
  final DateTime lastDate;
  final DateTime initialDate;
  final bool Function(DateTime)? isSelectable;
  final String? title;
  final String? cancelText;
  final String? confirmText;

  @override
  State<_CupertinoDateSheet> createState() => _CupertinoDateSheetState();
}

class _CupertinoDateSheetState extends State<_CupertinoDateSheet> {
  late DateTime _selection = widget.initialDate;

  @override
  Widget build(BuildContext context) {
    final cupertinoStrings = cupertino.CupertinoLocalizations.of(context);
    final strings =
        Localizations.of<material.MaterialLocalizations>(
          context,
          material.MaterialLocalizations,
        ) ??
        const material.DefaultMaterialLocalizations();

    return cupertino.CupertinoPopupSurface(
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.68,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  4,
                ),
                child: Text(
                  widget.title ?? strings.datePickerHelpText,
                  style: cupertino.CupertinoTheme.of(context)
                      .textTheme
                      .navTitleTextStyle,
                  textAlign: TextAlign.center,
                ),
              ),
              Flexible(
                child: SizedBox(
                  height: 196,
                  child: cupertino.CupertinoDatePicker(
                    mode: cupertino.CupertinoDatePickerMode.date,
                    minimumDate: widget.firstDate,
                    maximumDate: widget.lastDate,
                    maximumYear: widget.lastDate.year,
                    initialDateTime: widget.initialDate,
                    selectableDayPredicate: widget.isSelectable,
                    onDateTimeChanged: (value) {
                      _selection = material.DateUtils.dateOnly(value);
                    },
                  ),
                ),
              ),
              OverflowBar(
                alignment: MainAxisAlignment.spaceAround,
                children: [
                  cupertino.CupertinoButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      widget.cancelText ?? cupertinoStrings.cancelButtonLabel,
                    ),
                  ),
                  cupertino.CupertinoButton(
                    onPressed: () => Navigator.pop(context, _selection),
                    child: Text(widget.confirmText ?? strings.okButtonLabel),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension JobsCalendarDatePickerUi on material.CalendarDatePicker {
  Widget get ui {
    final initial = initialDate;
    if (!useCupertinoUi ||
        initial == null ||
        firstDate.year < 1 ||
        initialCalendarMode != material.DatePickerMode.day ||
        calendarDelegate is! material.GregorianCalendarDelegate ||
        onDisplayedMonthChanged != null ||
        dayBuilder != null ||
        weekdayBuilder != null) {
      return this;
    }
    return SizedBox(
      height: 216,
      child: cupertino.CupertinoDatePicker(
        key: key,
        mode: cupertino.CupertinoDatePickerMode.date,
        initialDateTime: initial,
        minimumDate: firstDate,
        maximumDate: lastDate,
        minimumYear: firstDate.year,
        maximumYear: lastDate.year,
        selectableDayPredicate: selectableDayPredicate,
        onDateTimeChanged: onDateChanged,
      ),
    );
  }
}

extension JobsCupertinoDatePickerUi on cupertino.CupertinoDatePicker {
  Widget get ui {
    if (!useMaterialUi || selectionOverlayBuilder != null) {
      return this;
    }
    if (mode != cupertino.CupertinoDatePickerMode.date) {
      return adaptCupertinoDateMode(this) ?? this;
    }
    final first = material.DateUtils.dateOnly(
      minimumDate ?? DateTime(minimumYear),
    );
    final last = material.DateUtils.dateOnly(
      maximumDate ??
          DateTime(
            maximumYear ?? 9999,
            12,
            31,
          ),
    );
    final initial = material.DateUtils.dateOnly(initialDateTime);
    return material.CalendarDatePicker(
      key: key,
      initialDate: initial,
      firstDate: first.year >= minimumYear ? first : DateTime(minimumYear),
      lastDate: maximumYear == null || last.year <= maximumYear!
          ? last
          : DateTime(
              maximumYear!,
              12,
              31,
            ),
      selectableDayPredicate: selectableDayPredicate,
      onDateChanged: onDateTimeChanged,
    );
  }
}

extension JobsCupertinoTimerPickerUi on cupertino.CupertinoTimerPicker {
  Widget get ui {
    if (!useMaterialUi || selectionOverlayBuilder != null) {
      return this;
    }
    return _MaterialTimerPicker(
      key: key,
      source: this,
    );
  }
}

class _MaterialTimerPicker extends StatefulWidget {
  const _MaterialTimerPicker({
    super.key,
    required this.source,
  });

  final cupertino.CupertinoTimerPicker source;

  @override
  State<_MaterialTimerPicker> createState() => _MaterialTimerPickerState();
}

class _MaterialTimerPickerState extends State<_MaterialTimerPicker> {
  late var _hours = widget.source.initialTimerDuration.inHours;
  late var _minutes = widget.source.initialTimerDuration.inMinutes.remainder(
    60,
  );
  late var _seconds = widget.source.initialTimerDuration.inSeconds.remainder(
    60,
  );

  @override
  Widget build(BuildContext context) {
    final picker = widget.source;
    final strings = cupertino.CupertinoLocalizations.of(context);
    return Align(
      alignment: picker.alignment,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          if (picker.mode != cupertino.CupertinoTimerPickerMode.ms)
            _unit(
              value: _hours,
              end: 24,
              label: strings.timerPickerHourLabel(_hours),
              change: (value) => setState(() => _hours = value),
            ),
          _unit(
            value: _minutes,
            end: 60,
            step: picker.minuteInterval,
            label: strings.timerPickerMinuteLabel(_minutes),
            change: (value) => setState(() => _minutes = value),
          ),
          if (picker.mode != cupertino.CupertinoTimerPickerMode.hm)
            _unit(
              value: _seconds,
              end: 60,
              step: picker.secondInterval,
              label: strings.timerPickerSecondLabel(_seconds),
              change: (value) => setState(() => _seconds = value),
            ),
        ],
      ),
    );
  }

  Widget _unit({
    required int value,
    required int end,
    int step = 1,
    required String? label,
    required ValueChanged<int> change,
  }) {
    final strings = material.MaterialLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        material.DropdownButton<int>(
          value: value,
          onChanged: (number) {
            if (number != null) {
              change(number);
              widget.source.onTimerDurationChanged(
                Duration(
                  hours: _hours,
                  minutes: _minutes,
                  seconds: _seconds,
                ),
              );
            }
          },
          items: [
            for (var index = 0; index < end; index += step)
              material.DropdownMenuItem(
                value: index,
                child: Text(strings.formatDecimal(index)),
              ),
          ],
        ),
        if (label != null) Text(label),
      ],
    );
  }
}

extension MaterialDatePickerDialogUi on material.DatePickerDialog {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    final initial = initialDate;
    if (initial == null ||
        firstDate.year < 1 ||
        initialEntryMode != material.DatePickerEntryMode.calendarOnly ||
        initialCalendarMode != material.DatePickerMode.day ||
        calendarDelegate is! material.GregorianCalendarDelegate ||
        restorationId != null ||
        dayBuilder != null ||
        weekdayBuilder != null) {
      return _cupertinoPickerSurface(this);
    }
    return _CupertinoDateSheet(
      key: key,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDate: initial,
      title: helpText,
      cancelText: cancelText,
      confirmText: confirmText,
      isSelectable: selectableDayPredicate,
    );
  }
}

extension MaterialDateRangePickerDialogUi on material.DateRangePickerDialog {
  Widget get ui => useCupertinoUi ? _cupertinoPickerSurface(this) : this;
}

extension MaterialInputDatePickerUi on material.InputDatePickerFormField {
  Widget get ui => useCupertinoUi ? withCupertinoInputSurface(this) : this;
}

extension MaterialYearPickerUi on material.YearPicker {
  Widget get ui => useCupertinoUi ? _cupertinoPickerSurface(this) : this;
}

extension MaterialTimePickerDialogUi on material.TimePickerDialog {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    if (initialEntryMode != material.TimePickerEntryMode.dialOnly ||
        restorationId != null ||
        onEntryModeChanged != null ||
        orientation != null) {
      return _cupertinoPickerSurface(this);
    }
    return _CupertinoTimeDialog(
      key: key,
      source: this,
    );
  }
}

Widget _cupertinoPickerSurface(Widget child) {
  return Builder(
    builder: (context) {
      final theme = material.Theme.of(context);
      final cupertinoTheme = cupertino.CupertinoTheme.of(context);
      final surface = cupertino.CupertinoColors.secondarySystemGroupedBackground
          .resolveFrom(context);
      final onSurface = cupertino.CupertinoColors.label.resolveFrom(context);
      const shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      );
      return provideMaterialUiLocalizations(
        context,
        material.Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              onSurface: onSurface,
            ),
            textTheme: theme.textTheme.copyWith(
              bodyMedium: cupertinoTheme.textTheme.textStyle,
            ),
            datePickerTheme: theme.datePickerTheme.copyWith(
              backgroundColor: theme.datePickerTheme.backgroundColor ?? surface,
              shape: theme.datePickerTheme.shape ?? shape,
              rangePickerBackgroundColor:
                  theme.datePickerTheme.rangePickerBackgroundColor ?? surface,
              rangePickerShape: theme.datePickerTheme.rangePickerShape ?? shape,
            ),
            timePickerTheme: theme.timePickerTheme.copyWith(
              backgroundColor: theme.timePickerTheme.backgroundColor ?? surface,
              shape: theme.timePickerTheme.shape ?? shape,
            ),
          ),
          child: child,
        ),
      );
    },
  );
}

class _CupertinoTimeDialog extends StatefulWidget {
  const _CupertinoTimeDialog({
    super.key,
    required this.source,
  });

  final material.TimePickerDialog source;

  @override
  State<_CupertinoTimeDialog> createState() => _CupertinoTimeDialogState();
}

class _CupertinoTimeDialogState extends State<_CupertinoTimeDialog> {
  late material.TimeOfDay _selected = widget.source.initialTime;

  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    final strings =
        Localizations.of<material.MaterialLocalizations>(
          context,
          material.MaterialLocalizations,
        ) ??
        const material.DefaultMaterialLocalizations();
    final cupertinoStrings = cupertino.CupertinoLocalizations.of(context);
    return cupertino.CupertinoAlertDialog(
      title: Text(source.helpText ?? strings.timePickerDialHelpText),
      content: SizedBox(
        height: 180,
        child: cupertino.CupertinoDatePicker(
          mode: cupertino.CupertinoDatePickerMode.time,
          initialDateTime: DateTime(
            2000,
            1,
            1,
            _selected.hour,
            _selected.minute,
          ),
          use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
          onDateTimeChanged: (value) {
            _selected = material.TimeOfDay.fromDateTime(value);
          },
        ),
      ),
      actions: [
        cupertino.CupertinoDialogAction(
          onPressed: () => Navigator.pop(context),
          child: Text(source.cancelText ?? cupertinoStrings.cancelButtonLabel),
        ),
        cupertino.CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(context, _selected),
          child: Text(source.confirmText ?? strings.okButtonLabel),
        ),
      ],
    );
  }
}
