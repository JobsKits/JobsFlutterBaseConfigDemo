import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'control_ui.dart';
import 'platform.dart';

// 作用：适配主题、分隔线、头像、返回按钮和常见外观控件。

extension MaterialThemeUi on material.Theme {
  Widget get ui => useCupertinoUi
      ? material.Theme(
          key: key,
          data: data,
          child: _cupertinoScope(child),
        )
      : this;
}

extension MaterialAnimatedThemeUi on material.AnimatedTheme {
  Widget get ui => useCupertinoUi
      ? material.AnimatedTheme(
          key: key,
          data: data,
          duration: duration,
          curve: curve,
          onEnd: onEnd,
          child: _cupertinoScope(child),
        )
      : this;
}

Widget _cupertinoScope(Widget child) {
  return Builder(
    builder: (context) => cupertino.CupertinoTheme(
      data: material.MaterialBasedCupertinoThemeData(
        materialTheme: material.Theme.of(context),
      ),
      child: child,
    ),
  );
}

extension CupertinoThemeUi on cupertino.CupertinoTheme {
  Widget get ui => useMaterialUi ? _materialScope(this) : this;
}

Widget _materialScope(cupertino.CupertinoTheme source) {
  return cupertino.CupertinoTheme(
    key: source.key,
    data: source.data,
    child: Builder(
      builder: (context) {
        final effective = cupertino.CupertinoTheme.of(context);
        return material.Theme(
          data: material.CupertinoBasedMaterialThemeData(
            themeData: effective,
          ).materialTheme,
          child: source.child,
        );
      },
    ),
  );
}

extension MaterialDividerUi on material.Divider {
  Widget get ui => useCupertinoUi
      ? _CupertinoSeparator(
          key: key,
          extent: height,
          thickness: thickness,
          indent: indent,
          endIndent: endIndent,
          color: color,
          radius: radius,
        )
      : this;
}

extension MaterialVerticalDividerUi on material.VerticalDivider {
  Widget get ui => useCupertinoUi
      ? _CupertinoSeparator(
          key: key,
          vertical: true,
          extent: width,
          thickness: thickness,
          indent: indent,
          endIndent: endIndent,
          color: color,
          radius: radius,
        )
      : this;
}

class _CupertinoSeparator extends StatelessWidget {
  const _CupertinoSeparator({
    super.key,
    this.vertical = false,
    this.extent,
    this.thickness,
    this.indent,
    this.endIndent,
    this.color,
    this.radius,
  });

  final bool vertical;
  final double? extent;
  final double? thickness;
  final double? indent;
  final double? endIndent;
  final Color? color;
  final BorderRadiusGeometry? radius;

  @override
  Widget build(BuildContext context) {
    final theme = material.DividerTheme.of(context);
    final hairline = 1 / MediaQuery.devicePixelRatioOf(context);
    final explicitThickness = thickness ?? theme.thickness;
    final stroke = explicitThickness == null || explicitThickness == 0
        ? hairline
        : explicitThickness;
    final paint = cupertino.CupertinoDynamicColor.resolve(
      color ?? theme.color ?? cupertino.CupertinoColors.separator,
      context,
    );
    final line = DecoratedBox(
      decoration: BoxDecoration(
        color: paint,
        borderRadius: radius ?? theme.radius,
      ),
      child: SizedBox(
        width: vertical ? stroke : null,
        height: vertical ? null : stroke,
      ),
    );
    final start = indent ?? theme.indent ?? 0;
    final end = endIndent ?? theme.endIndent ?? 0;
    final space = extent ?? theme.space ?? stroke;
    final spacing = vertical
        ? EdgeInsets.only(
            top: start,
            bottom: end,
          )
        : EdgeInsetsDirectional.only(
            start: start,
            end: end,
          );
    return SizedBox(
      width: vertical ? space : null,
      height: vertical ? null : space,
      child: Padding(
        padding: spacing,
        child: Center(
          child: line,
        ),
      ),
    );
  }
}

extension MaterialCircleAvatarUi on material.CircleAvatar {
  Widget get ui => useCupertinoUi
      ? Builder(
          builder: (context) {
            final colors = cupertino.CupertinoTheme.of(context).textTheme;
            return material.Theme(
              data: material.Theme.of(context).copyWith(
                colorScheme: material.Theme.of(context).colorScheme.copyWith(
                  primaryContainer: cupertino.CupertinoColors.tertiarySystemFill
                      .resolveFrom(context),
                  onPrimaryContainer: cupertino.CupertinoColors.label
                      .resolveFrom(context),
                ),
                textTheme: material.Theme.of(context).textTheme.copyWith(
                  titleMedium: colors.textStyle,
                ),
              ),
              child: this,
            );
          },
        )
      : this;
}

extension MaterialBottomAppBarUi on material.BottomAppBar {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    // Keep its Scaffold geometry linkage so a caller's custom notch still
    // tracks the floating action button.
    return Builder(
      builder: (context) {
        final theme = cupertino.CupertinoTheme.of(context);
        final data = material.BottomAppBarTheme.of(context);
        return material.BottomAppBarTheme(
          data: data.copyWith(
            color: data.color ?? theme.barBackgroundColor,
            elevation: data.elevation ?? 0,
            shadowColor:
                data.shadowColor ?? cupertino.CupertinoColors.transparent,
            surfaceTintColor:
                data.surfaceTintColor ?? cupertino.CupertinoColors.transparent,
            height: data.height ?? 52,
            padding:
                data.padding ??
                const EdgeInsetsDirectional.fromSTEB(
                  12,
                  0,
                  12,
                  0,
                ),
          ),
          child: this,
        );
      },
    );
  }
}

extension MaterialLegacyButtonUi on material.MaterialButton {
  Widget get ui {
    if (!useCupertinoUi || onHighlightChanged != null) {
      return this;
    }
    return cupertino.CupertinoButton(
      key: key,
      minimumSize: Size(
        minWidth ?? 44,
        height ?? 44,
      ),
      color: color,
      disabledColor:
          disabledColor ?? cupertino.CupertinoColors.quaternarySystemFill,
      foregroundColor: textColor,
      focusColor: focusColor,
      padding: padding,
      borderRadius: _buttonBorder(shape),
      focusNode: focusNode,
      autofocus: autofocus,
      mouseCursor: mouseCursor,
      onPressed: onPressed,
      onLongPress: onLongPress,
      child: child ?? const SizedBox.shrink(),
    );
  }
}

extension MaterialRawButtonUi on material.RawMaterialButton {
  Widget get ui {
    if (!useCupertinoUi || onHighlightChanged != null) {
      return this;
    }
    return ConstrainedBox(
      key: key,
      constraints: constraints,
      child: cupertino.CupertinoButton(
        color: fillColor,
        foregroundColor: textStyle?.color,
        focusColor: focusColor,
        padding: padding,
        borderRadius: _buttonBorder(shape),
        focusNode: focusNode,
        autofocus: autofocus,
        mouseCursor: mouseCursor,
        onPressed: onPressed,
        onLongPress: onLongPress,
        child: DefaultTextStyle.merge(
          style: textStyle,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}

BorderRadius? _buttonBorder(ShapeBorder? shape) => switch (shape) {
  RoundedRectangleBorder(
    borderRadius: final BorderRadius radii,
  ) =>
    radii,
  StadiumBorder() => const BorderRadius.all(Radius.circular(999)),
  _ => null,
};

// Older applications still declare their button groups with ButtonBar.
// ignore: deprecated_member_use
extension MaterialButtonBarUi on material.ButtonBar {
  Widget get ui => useCupertinoUi
      ? OverflowBar(
          key: key,
          alignment: alignment ?? MainAxisAlignment.end,
          overflowDirection: overflowDirection ?? VerticalDirection.down,
          overflowSpacing: overflowButtonSpacing ?? 4,
          spacing: 6,
          children: [
            for (final button in children)
              switch (button) {
                material.IconButton icon => icon.ui,
                material.ButtonStyleButton standard => standard.ui,
                material.MaterialButton legacy => legacy.ui,
                material.RawMaterialButton raw => raw.ui,
                _ => button,
              },
          ],
        )
      : this;
}

extension MaterialExpandIconUi on material.ExpandIcon {
  Widget get ui => useCupertinoUi
      ? Semantics(
          key: key,
          expanded: isExpanded,
          child: cupertino.CupertinoButton(
            padding: padding,
            disabledColor:
                disabledColor ?? cupertino.CupertinoColors.quaternarySystemFill,
            onPressed: onPressed == null ? null : () => onPressed!(isExpanded),
            child: AnimatedRotation(
              turns: isExpanded ? 0.5 : 0,
              duration: const Duration(
                milliseconds: 180,
              ),
              child: Icon(
                cupertino.CupertinoIcons.chevron_down,
                size: size,
                color: isExpanded ? expandedColor ?? color : color,
              ),
            ),
          ),
        )
      : this;
}

extension MaterialDrawerHeaderUi on material.DrawerHeader {
  Widget get ui => useCupertinoUi
      ? Builder(
          key: key,
          builder: (context) => SafeArea(
            bottom: false,
            child: AnimatedContainer(
              duration: duration,
              curve: curve,
              margin: margin,
              padding: padding,
              decoration:
                  decoration ??
                  BoxDecoration(
                    color: cupertino
                        .CupertinoColors
                        .secondarySystemGroupedBackground
                        .resolveFrom(context),
                  ),
              child: child,
            ),
          ),
        )
      : this;
}

extension CupertinoBackButtonUi on cupertino.CupertinoNavigationBarBackButton {
  Widget get ui => useMaterialUi
      ? material.BackButton(
          key: key,
          color: color,
          onPressed: onPressed,
        )
      : this;
}

extension CupertinoListChevronUi on cupertino.CupertinoListTileChevron {
  Widget get ui => useMaterialUi
      ? Icon(
          key: key,
          material.Icons.chevron_right,
          size: 20,
        )
      : this;
}
