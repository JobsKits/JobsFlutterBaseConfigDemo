import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';

// 作用：用 iOS 风格实现可调起点和终点的区间滑块。

/// Adapts a Material range to two separately adjustable Cupertino sliders.
extension MaterialRangeSliderUi on material.RangeSlider {
  Widget get ui {
    if (!useCupertinoUi ||
        min == max ||
        inactiveColor != null ||
        overlayColor != null ||
        mouseCursor != null) {
      return this;
    }
    return _CupertinoRangeSlider(
      source: this,
    );
  }
}

enum _RangeBound { lower, upper }

class _CupertinoRangeSlider extends StatefulWidget {
  _CupertinoRangeSlider({required this.source})
    : super(
        key: source.key,
      );

  final material.RangeSlider source;

  @override
  State<_CupertinoRangeSlider> createState() => _CupertinoRangeSliderState();
}

class _CupertinoRangeSliderState extends State<_CupertinoRangeSlider> {
  _RangeBound? _activeBound;
  double? _lastDragValue;

  material.RangeSlider get _source => widget.source;

  bool get _enabled => _source.onChanged != null;

  @override
  void didUpdateWidget(covariant _CupertinoRangeSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      _activeBound = null;
      _lastDragValue = null;
    }
  }

  material.RangeValues _rangeWith(_RangeBound bound, double newValue) {
    final range = _source.values;
    return switch (bound) {
      _RangeBound.lower => material.RangeValues(
        newValue.clamp(_source.min, range.end).toDouble(),
        range.end,
      ),
      _RangeBound.upper => material.RangeValues(
        range.start,
        newValue.clamp(range.start, _source.max).toDouble(),
      ),
    };
  }

  double _valueFor(_RangeBound bound, material.RangeValues range) =>
      bound == _RangeBound.lower ? range.start : range.end;

  void _change(_RangeBound bound, double value) {
    if (_activeBound != null && _activeBound != bound) return;
    if (_activeBound == bound) _lastDragValue = value;
    final next = _rangeWith(bound, value);
    if (next != _source.values) _source.onChanged?.call(next);
  }

  void _start(_RangeBound bound) {
    if (_activeBound != null) return;
    _activeBound = bound;
    _lastDragValue = _valueFor(bound, _source.values);
    _source.onChangeStart?.call(_source.values);
  }

  void _end(_RangeBound bound, double value) {
    if (_activeBound != bound) return;
    _activeBound = null;
    _lastDragValue = null;
    _source.onChangeEnd?.call(_rangeWith(bound, value));
  }

  void _tapTrack(
    _RangeBound bound,
    BuildContext context,
    double x,
  ) {
    if (_activeBound != null) return;
    final width = context.size?.width;
    if (width == null || width <= 0) return;
    final fraction = (x / width).clamp(0.0, 1.0);
    var progress = Directionality.of(context) == TextDirection.ltr
        ? fraction
        : 1 - fraction;
    if (_source.divisions case final divisions?) {
      progress = (progress * divisions).round() / divisions;
    }
    final target = _source.min + progress * (_source.max - _source.min);
    _start(bound);
    _change(bound, target);
    _end(bound, target);
  }

  @override
  Widget build(BuildContext context) {
    final (lowerLabel, upperLabel) = _boundLabels(
      Localizations.maybeLocaleOf(context)?.languageCode,
    );
    final children = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        _buildBound(
          context,
          _RangeBound.lower,
          lowerLabel,
          _source.labels?.start,
        ),
        _buildBound(
          context,
          _RangeBound.upper,
          upperLabel,
          _source.labels?.end,
        ),
      ],
    );
    final padding = _source.padding;
    return padding == null
        ? children
        : Padding(
            padding: padding,
            child: children,
          );
  }

  Widget _buildBound(
    BuildContext context,
    _RangeBound bound,
    String label,
    String? valueLabel,
  ) {
    final value = _valueFor(bound, _source.values);
    final span = _source.max - _source.min;
    final step = span / (_source.divisions ?? 20);
    final increased = _valueFor(
      bound,
      _rangeWith(
        bound,
        value + step,
      ),
    );
    final decreased = _valueFor(
      bound,
      _rangeWith(
        bound,
        value - step,
      ),
    );
    final format =
        _source.semanticFormatterCallback ??
        (double v) => '${((v - _source.min) / span * 100).round()}%';
    final increase = _enabled && increased != value
        ? () => _change(bound, increased)
        : null;
    final decrease = _enabled && decreased != value
        ? () => _change(bound, decreased)
        : null;
    return Focus(
      canRequestFocus: _enabled,
      onKeyEvent: (_, event) {
        if (!_enabled || event is KeyUpEvent) return KeyEventResult.ignored;
        final direction = Directionality.of(context);
        final key = event.logicalKey;
        final adjust = switch (key) {
          LogicalKeyboardKey.arrowUp => increase,
          LogicalKeyboardKey.arrowDown => decrease,
          LogicalKeyboardKey.arrowRight =>
            direction == TextDirection.ltr ? increase : decrease,
          LogicalKeyboardKey.arrowLeft =>
            direction == TextDirection.ltr ? decrease : increase,
          _ => null,
        };
        if (adjust == null) return KeyEventResult.ignored;
        adjust();
        return KeyEventResult.handled;
      },
      child: Builder(
        builder: (context) {
          final focused = Focus.of(context).hasFocus;
          final style = cupertino.CupertinoTheme.of(context);
          return Semantics(
            container: true,
            excludeSemantics: true,
            slider: true,
            enabled: _enabled,
            label: label,
            value: valueLabel ?? format(value),
            onIncrease: increase,
            increasedValue: increase == null ? null : format(increased),
            onDecrease: decrease,
            decreasedValue: decrease == null ? null : format(decreased),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: focused ? style.primaryColor : const Color(0x00000000),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 8,
                      top: 4,
                    ),
                    child: Text(
                      valueLabel == null ? label : '$label $valueLabel',
                      style: style.textTheme.textStyle,
                    ),
                  ),
                  Builder(
                    builder: (context) => Listener(
                      onPointerCancel: (_) {
                        if (_lastDragValue case final last?) _end(bound, last);
                      },
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTapUp: _enabled
                            ? (details) => _tapTrack(
                                bound,
                                context,
                                details.localPosition.dx,
                              )
                            : null,
                        child: cupertino.CupertinoSlider(
                          value: value,
                          min: _source.min,
                          max: _source.max,
                          divisions: _source.divisions,
                          activeColor: _source.activeColor,
                          onChanged: _enabled
                              ? (next) => _change(bound, next)
                              : null,
                          onChangeStart: _enabled ? (_) => _start(bound) : null,
                          onChangeEnd: _enabled
                              ? (next) => _end(bound, next)
                              : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

(String, String) _boundLabels(String? language) => switch (language) {
  'zh' => ('下限', '上限'),
  'bo' => ('དམའ་ཚད།', 'མཐོ་ཚད།'),
  'ja' => ('下限', '上限'),
  'fr' => ('Limite inférieure', 'Limite supérieure'),
  'es' => ('Límite inferior', 'Límite superior'),
  'de' => ('Untergrenze', 'Obergrenze'),
  'ru' => ('Нижняя граница', 'Верхняя граница'),
  'ko' => ('하한', '상한'),
  _ => ('Lower bound', 'Upper bound'),
};
