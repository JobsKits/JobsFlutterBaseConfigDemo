import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';

part 'control_buttons.dart';
part 'control_list_tiles.dart';
part 'control_selection.dart';
part 'control_text_fields.dart';

// 作用：组织基础控件扩展，并实现开关、滑块和进度指示适配。

extension MaterialSwitchUi on material.Switch {
  Widget get ui {
    if (!useCupertinoUi) return this;
    return Builder(
      builder: (context) {
        final theme = material.SwitchTheme.of(context);
        final disabled = onChanged == null;
        final active = {
          WidgetState.selected,
          if (disabled) WidgetState.disabled,
        };
        final inactive = {if (disabled) WidgetState.disabled};
        final control = cupertino.CupertinoSwitch(
          key: key,
          value: value,
          onChanged: onChanged,
          thumbColor:
              thumbColor?.resolve(active) ??
              activeThumbColor ??
              // ignore: deprecated_member_use
              activeColor ??
              theme.thumbColor?.resolve(active),
          inactiveThumbColor:
              thumbColor?.resolve(inactive) ??
              inactiveThumbColor ??
              theme.thumbColor?.resolve(inactive),
          activeTrackColor:
              trackColor?.resolve(active) ??
              activeTrackColor ??
              theme.trackColor?.resolve(active),
          inactiveTrackColor:
              trackColor?.resolve(inactive) ??
              inactiveTrackColor ??
              theme.trackColor?.resolve(inactive),
          activeThumbImage: activeThumbImage,
          onActiveThumbImageError: onActiveThumbImageError,
          inactiveThumbImage: inactiveThumbImage,
          onInactiveThumbImageError: onInactiveThumbImageError,
          trackOutlineColor: trackOutlineColor ?? theme.trackOutlineColor,
          trackOutlineWidth: trackOutlineWidth ?? theme.trackOutlineWidth,
          thumbIcon: thumbIcon ?? theme.thumbIcon,
          mouseCursor: switch (mouseCursor) {
            null => null,
            final WidgetStateMouseCursor cursor => cursor,
            final cursor => WidgetStatePropertyAll(cursor),
          },
          focusNode: focusNode,
          focusColor: focusColor,
          onFocusChange: onFocusChange,
          autofocus: autofocus,
          dragStartBehavior: dragStartBehavior,
          applyTheme: applyCupertinoTheme == true ? true : null,
        );
        final edgeInsets = padding;
        return edgeInsets == null
            ? control
            : Padding(
                padding: edgeInsets,
                child: control,
              );
      },
    );
  }
}

extension CupertinoSwitchUi on cupertino.CupertinoSwitch {
  Widget get ui {
    if (!useMaterialUi) return this;
    return Builder(
      builder: (context) => material.Switch(
        key: key,
        value: value,
        onChanged: onChanged,
        activeThumbColor: _resolveCupertinoColor(thumbColor, context),
        inactiveThumbColor: _resolveCupertinoColor(inactiveThumbColor, context),
        activeTrackColor: _resolveCupertinoColor(activeTrackColor, context),
        inactiveTrackColor: _resolveCupertinoColor(inactiveTrackColor, context),
        activeThumbImage: activeThumbImage,
        onActiveThumbImageError: onActiveThumbImageError,
        inactiveThumbImage: inactiveThumbImage,
        onInactiveThumbImageError: onInactiveThumbImageError,
        trackOutlineColor: trackOutlineColor,
        trackOutlineWidth: trackOutlineWidth,
        thumbIcon: thumbIcon,
        mouseCursor: mouseCursor == null
            ? null
            : WidgetStateMouseCursor.resolveWith(mouseCursor!.resolve),
        focusNode: focusNode,
        focusColor: _resolveCupertinoColor(focusColor, context),
        onFocusChange: onFocusChange,
        autofocus: autofocus,
        dragStartBehavior: dragStartBehavior,
      ),
    );
  }
}

extension MaterialSliderUi on material.Slider {
  Widget get ui {
    if (!useCupertinoUi ||
        min == max ||
        secondaryTrackValue != null ||
        allowedInteraction != null ||
        semanticFormatterCallback != null) {
      return this;
    }
    final control = Builder(
      builder: (context) {
        final theme = material.SliderTheme.of(context);
        return cupertino.CupertinoSlider(
          key: key,
          value: value,
          onChanged: onChanged,
          onChangeStart: onChangeStart,
          onChangeEnd: onChangeEnd,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: activeColor ?? theme.activeTrackColor,
          thumbColor:
              thumbColor ?? theme.thumbColor ?? cupertino.CupertinoColors.white,
        );
      },
    );
    final edgeInsets = padding;
    Widget result = label == null
        ? control
        : Semantics(
            label: label,
            child: control,
          );
    if (focusNode != null || autofocus) {
      result = Focus(
        focusNode: focusNode,
        autofocus: autofocus,
        child: result,
      );
    }
    if (mouseCursor != null) {
      result = MouseRegion(
        cursor: mouseCursor!,
        child: result,
      );
    }
    return edgeInsets == null
        ? result
        : Padding(
            padding: edgeInsets,
            child: result,
          );
  }
}

extension CupertinoSliderUi on cupertino.CupertinoSlider {
  Widget get ui {
    if (!useMaterialUi) return this;
    return Builder(
      builder: (context) => material.Slider(
        key: key,
        value: value,
        onChanged: onChanged,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        min: min,
        max: max,
        divisions: divisions,
        activeColor: _resolveCupertinoColor(activeColor, context),
        thumbColor: thumbColor == cupertino.CupertinoColors.white
            ? null
            : _resolveCupertinoColor(thumbColor, context),
      ),
    );
  }
}

Color? _resolveCupertinoColor(Color? color, BuildContext context) =>
    cupertino.CupertinoDynamicColor.maybeResolve(color, context);

extension MaterialCircularProgressUi on material.CircularProgressIndicator {
  Widget get ui {
    if (!useCupertinoUi ||
        this is material.RefreshProgressIndicator ||
        controller != null) {
      return this;
    }
    final progress = value?.clamp(0.0, 1.0).toDouble();
    Widget indicator(Color? paintColor) {
      final control = progress == null
          ? cupertino.CupertinoActivityIndicator(
              key: key,
              color: paintColor,
            )
          : cupertino.CupertinoActivityIndicator.partiallyRevealed(
              key: key,
              color: paintColor,
              progress: progress,
            );
      return control;
    }

    Widget result = valueColor == null
        ? indicator(color)
        : AnimatedBuilder(
            animation: valueColor!,
            builder: (context, child) => indicator(valueColor!.value ?? color),
          );
    if (constraints != null) {
      result = ConstrainedBox(
        constraints: constraints!,
        child: Center(
          child: result,
        ),
      );
    }
    if (padding != null) {
      result = Padding(
        padding: padding!,
        child: result,
      );
    }
    return Semantics(
      label: semanticsLabel,
      value:
          semanticsValue ??
          (progress == null ? null : '${(progress * 100).round()}%'),
      child: result,
    );
  }
}

extension CupertinoActivityIndicatorUi on cupertino.CupertinoActivityIndicator {
  Widget get ui {
    if (!useMaterialUi) return this;
    return Builder(
      builder: (context) => SizedBox.square(
        dimension: radius * 2,
        child: material.CircularProgressIndicator(
          key: key,
          value: animating ? null : progress,
          color: _resolveCupertinoColor(color, context),
        ),
      ),
    );
  }
}

extension MaterialLinearProgressUi on material.LinearProgressIndicator {
  Widget get ui {
    final progress = value?.clamp(0.0, 1.0).toDouble();
    // The Cupertino linear widget renders only determinate progress.
    if (!useCupertinoUi || progress == null || controller != null) return this;
    Widget indicator(Color? paintColor) =>
        cupertino.CupertinoLinearActivityIndicator(
          key: key,
          progress: progress,
          height: (minHeight ?? 0) > 0 ? minHeight! : 4.5,
          color: paintColor,
        );
    return Semantics(
      label: semanticsLabel,
      value: semanticsValue ?? '${(progress * 100).round()}%',
      child: valueColor == null
          ? indicator(color)
          : AnimatedBuilder(
              animation: valueColor!,
              builder: (context, child) =>
                  indicator(valueColor!.value ?? color),
            ),
    );
  }
}

extension CupertinoLinearProgressUi
    on cupertino.CupertinoLinearActivityIndicator {
  Widget get ui {
    if (!useMaterialUi) return this;
    return Builder(
      builder: (context) => material.LinearProgressIndicator(
        key: key,
        value: progress,
        minHeight: height,
        color: _resolveCupertinoColor(color, context),
      ),
    );
  }
}
