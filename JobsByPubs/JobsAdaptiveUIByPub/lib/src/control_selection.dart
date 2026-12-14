part of 'control_ui.dart';

// 作用：适配复选框、单选框和分段选择控件。

extension MaterialCheckboxUi on material.Checkbox {
  Widget get ui {
    if (!useCupertinoUi) return this;
    return Builder(
      builder: (context) => cupertino.CupertinoCheckbox(
        key: key,
        value: value,
        tristate: tristate,
        onChanged: onChanged,
        activeColor: activeColor,
        fillColor:
            fillColor ??
            (isError
                ? WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.disabled)
                        ? null
                        : material.Theme.of(context).colorScheme.error,
                  )
                : null),
        checkColor: checkColor,
        focusColor: focusColor,
        focusNode: focusNode,
        mouseCursor: mouseCursor,
        autofocus: autofocus,
        tapTargetSize: switch (materialTapTargetSize) {
          material.MaterialTapTargetSize.padded => const Size.square(48),
          material.MaterialTapTargetSize.shrinkWrap => const Size.square(40),
          null => null,
        },
        side: side,
        shape: shape,
        semanticLabel: semanticLabel,
      ),
    );
  }
}

extension CupertinoCheckboxUi on cupertino.CupertinoCheckbox {
  Widget get ui {
    if (!useMaterialUi) return this;
    return Builder(
      builder: (context) {
        final size = tapTargetSize;
        Widget control = material.Checkbox(
          key: key,
          value: value,
          tristate: tristate,
          onChanged: onChanged,
          activeColor: _resolveCupertinoColor(activeColor, context),
          fillColor: fillColor == null
              ? null
              : WidgetStateProperty.resolveWith(
                  (states) => _resolveCupertinoColor(
                    fillColor!.resolve(states),
                    context,
                  ),
                ),
          checkColor: _resolveCupertinoColor(checkColor, context),
          focusColor: _resolveCupertinoColor(focusColor, context),
          focusNode: focusNode,
          mouseCursor: mouseCursor,
          autofocus: autofocus,
          materialTapTargetSize: size == null
              ? null
              : material.MaterialTapTargetSize.shrinkWrap,
          shape: shape,
          side: side,
          semanticLabel: semanticLabel,
        );
        if (size != null) {
          control = SizedBox.fromSize(
            size: size,
            child: control,
          );
        }
        return control;
      },
    );
  }
}

extension MaterialRadioUi<T> on material.Radio<T> {
  Widget get ui {
    if (!useCupertinoUi) return this;
    final states = {if (enabled == false) WidgetState.disabled};
    return cupertino.CupertinoRadio<T>(
      key: key,
      value: value,
      // Forward legacy individual radio settings as well as RadioGroup.
      // ignore: deprecated_member_use
      groupValue: groupValue,
      // ignore: deprecated_member_use
      onChanged: onChanged,
      enabled: enabled,
      groupRegistry: groupRegistry,
      mouseCursor: mouseCursor,
      toggleable: toggleable,
      activeColor:
          fillColor?.resolve({...states, WidgetState.selected}) ?? activeColor,
      inactiveColor: fillColor?.resolve(states),
      focusColor: focusColor,
      focusNode: focusNode,
      autofocus: autofocus,
      useCheckmarkStyle: useCupertinoCheckmarkStyle,
    );
  }
}

extension CupertinoRadioUi<T> on cupertino.CupertinoRadio<T> {
  Widget get ui {
    if (!useMaterialUi) return this;
    return Builder(
      builder: (context) => material.Radio<T>(
        key: key,
        value: value,
        // ignore: deprecated_member_use
        groupValue: groupValue,
        // ignore: deprecated_member_use
        onChanged: onChanged,
        enabled: enabled,
        groupRegistry: groupRegistry,
        mouseCursor: mouseCursor,
        toggleable: toggleable,
        activeColor: _resolveCupertinoColor(activeColor, context),
        fillColor: activeColor == null && inactiveColor == null
            ? null
            : WidgetStateProperty.resolveWith(
                (states) => _resolveCupertinoColor(
                  states.contains(WidgetState.selected)
                      ? activeColor
                      : inactiveColor,
                  context,
                ),
              ),
        backgroundColor: WidgetStatePropertyAll(
          _resolveCupertinoColor(fillColor, context),
        ),
        focusColor: _resolveCupertinoColor(focusColor, context),
        focusNode: focusNode,
        autofocus: autofocus,
      ),
    );
  }
}

extension MaterialSegmentedButtonUi<T> on material.SegmentedButton<T> {
  Widget get ui {
    if (!useCupertinoUi) return this;
    final interactive = onSelectionChanged;
    if (multiSelectionEnabled ||
        emptySelectionAllowed ||
        direction != Axis.horizontal ||
        segments.length < 2) {
      return _CupertinoSegmentedChoices(
        source: this,
      );
    }

    final current = segments.indexWhere(
      (segment) => selected.contains(segment.value),
    );
    return cupertino.CupertinoSlidingSegmentedControl<int>(
      key: key,
      children: {
        for (var index = 0; index < segments.length; index++)
          index: _segmentLabel(
            this,
            segments[index],
            current == index,
          ),
      },
      disabledChildren: {
        for (var index = 0; index < segments.length; index++)
          if (interactive == null || !segments[index].enabled) index,
      },
      groupValue: current < 0 ? null : current,
      onValueChanged: (index) {
        if (index != null) interactive?.call({segments[index].value});
      },
    );
  }
}

class _CupertinoSegmentedChoices<T> extends StatelessWidget {
  _CupertinoSegmentedChoices({required this.source})
    : super(
        key: source.key,
      );

  final material.SegmentedButton<T> source;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      direction: source.direction,
      spacing: 4,
      runSpacing: 4,
      children: [for (final segment in source.segments) _buildSegment(segment)],
    );
  }

  Widget _buildSegment(material.ButtonSegment<T> segment) {
    final selected = source.selected.contains(segment.value);
    final callback = source.onSelectionChanged;
    final button = selected
        ? cupertino.CupertinoButton.filled
        : cupertino.CupertinoButton.tinted;
    return Semantics(
      selected: selected,
      child: button(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),
        sizeStyle: cupertino.CupertinoButtonSize.small,
        onPressed: segment.enabled && callback != null
            ? () {
                final next = Set<T>.of(source.selected);
                if (selected) {
                  next.remove(segment.value);
                } else {
                  if (!source.multiSelectionEnabled) next.clear();
                  next.add(segment.value);
                }
                if (next.isNotEmpty || source.emptySelectionAllowed) {
                  callback(next);
                }
              }
            : null,
        child: _segmentLabel(source, segment, selected),
      ),
    );
  }
}

Widget _segmentLabel<T>(
  material.SegmentedButton<T> source,
  material.ButtonSegment<T> segment,
  bool selected,
) {
  final icon = selected && source.showSelectedIcon
      ? source.selectedIcon ?? const Icon(cupertino.CupertinoIcons.checkmark)
      : segment.icon;
  final label = segment.label;
  final child = switch ((icon, label)) {
    (final Widget icon, final Widget label) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        icon,
        Flexible(
          child: label,
        ),
      ],
    ),
    _ => icon ?? label ?? const SizedBox.shrink(),
  };
  return _buttonTooltip(segment.tooltip, child);
}

extension CupertinoSegmentedControlUi<T extends Object>
    on cupertino.CupertinoSegmentedControl<T> {
  Widget get ui {
    if (!useMaterialUi) return this;
    return _materialSegments(
      key: key,
      children: children,
      disabledChildren: disabledChildren,
      groupValue: groupValue,
      onValueChanged: onValueChanged,
    );
  }
}

extension CupertinoSlidingSegmentedControlUi<T extends Object>
    on cupertino.CupertinoSlidingSegmentedControl<T> {
  Widget get ui {
    if (!useMaterialUi) return this;
    return _materialSegments(
      key: key,
      children: children,
      disabledChildren: disabledChildren,
      groupValue: isMomentary ? null : groupValue,
      onValueChanged: onValueChanged,
    );
  }
}

material.SegmentedButton<T> _materialSegments<T extends Object>({
  required Key? key,
  required Map<T, Widget> children,
  required Set<T> disabledChildren,
  required T? groupValue,
  required ValueChanged<T> onValueChanged,
}) {
  return material.SegmentedButton<T>(
    key: key,
    segments: [
      for (final entry in children.entries)
        material.ButtonSegment(
          value: entry.key,
          label: entry.value,
          enabled: !disabledChildren.contains(entry.key),
        ),
    ],
    selected: {?groupValue},
    emptySelectionAllowed: groupValue == null,
    showSelectedIcon: false,
    onSelectionChanged: (selection) {
      if (selection.isNotEmpty) onValueChanged(selection.single);
    },
  );
}

extension MaterialToggleButtonsUi on material.ToggleButtons {
  Widget get ui {
    if (!useCupertinoUi) return this;
    final callback = onPressed;
    return Wrap(
      key: key,
      direction: direction,
      verticalDirection: verticalDirection,
      spacing: 4,
      runSpacing: 4,
      children: [
        for (var i = 0; i < children.length; i++) _cupertinoToggle(i, callback),
      ],
    );
  }

  Widget _cupertinoToggle(int index, ValueChanged<int>? callback) {
    final selected = isSelected[index];
    final button = selected
        ? cupertino.CupertinoButton.filled
        : cupertino.CupertinoButton.tinted;
    final foreground = callback == null
        ? disabledColor
        : selected
        ? selectedColor
        : color;
    final base = children[index];
    Widget result = button(
      onPressed: callback == null ? null : () => callback(index),
      sizeStyle: cupertino.CupertinoButtonSize.small,
      color: selected ? fillColor : null,
      foregroundColor: foreground,
      borderRadius: borderRadius,
      focusColor: focusColor,
      focusNode: focusNodes?[index],
      mouseCursor: mouseCursor,
      child: textStyle == null
          ? base
          : DefaultTextStyle.merge(
              style: textStyle!,
              child: base,
            ),
    );
    if (constraints != null) {
      result = ConstrainedBox(
        constraints: constraints!,
        child: result,
      );
    }
    return Semantics(
      selected: selected,
      child: result,
    );
  }
}
