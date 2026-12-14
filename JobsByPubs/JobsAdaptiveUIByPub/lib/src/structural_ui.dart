import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';
import 'presentation_ui.dart';

// 作用：为 Flutter 结构控件和样式作用域接入平台行为。

extension CupertinoPickerSelectionOverlayUi
    on cupertino.CupertinoPickerDefaultSelectionOverlay {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    return Builder(
      key: key,
      builder: (context) {
        const corner = Radius.circular(4);
        final theme = material.Theme.of(context);
        return IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: background == cupertino.CupertinoColors.tertiarySystemFill
                  ? theme.colorScheme.primary.withValues(
                      alpha: 0.1,
                    )
                  : cupertino.CupertinoDynamicColor.resolve(
                      background,
                      context,
                    ),
              borderRadius: BorderRadiusDirectional.horizontal(
                start: capStartEdge ? corner : Radius.zero,
                end: capEndEdge ? corner : Radius.zero,
              ),
            ),
          ),
        );
      },
    );
  }
}

extension CupertinoScaffoldBackgroundUi
    on cupertino.CupertinoPageScaffoldBackgroundColor {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    return cupertino.CupertinoPageScaffoldBackgroundColor(
      key: key,
      color: color,
      child: Builder(
        builder: (context) => material.Theme(
          data: material.Theme.of(context).copyWith(
            scaffoldBackgroundColor: cupertino.CupertinoDynamicColor.resolve(
              color,
              context,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

extension CupertinoInheritedThemeUi on cupertino.InheritedCupertinoTheme {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    return cupertino.CupertinoTheme(
      key: key,
      data: theme.data,
      child: child,
    ).ui;
  }
}

extension MaterialInputDecoratorUi on material.InputDecorator {
  Widget get ui => useCupertinoUi ? _cupertinoDecoration(this) : this;
}

extension MaterialInputDecorationThemeUi on material.InputDecorationTheme {
  Widget get ui => useCupertinoUi ? _cupertinoDecoration(this) : this;
}

Widget _cupertinoDecoration(Widget child) {
  return Builder(
    builder: (context) {
      final theme = material.Theme.of(context);
      final separator = cupertino.CupertinoColors.separator.resolveFrom(
        context,
      );
      final border = material.OutlineInputBorder(
        borderSide: BorderSide(
          color: separator,
        ),
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      );
      final config = theme.inputDecorationTheme;
      return provideMaterialUiLocalizations(
        context,
        material.Theme(
          data: theme.copyWith(
            inputDecorationTheme: config.copyWith(
              filled: true,
              fillColor:
                  config.fillColor ??
                  cupertino.CupertinoColors.secondarySystemGroupedBackground
                      .resolveFrom(context),
              enabledBorder: config.enabledBorder ?? border,
              border: config.border ?? border,
            ),
          ),
          child: child,
        ),
      );
    },
  );
}

extension MaterialDrawerControllerUi on material.DrawerController {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    return material.DrawerController(
      key: key as GlobalKey?,
      alignment: alignment,
      isDrawerOpen: isDrawerOpen,
      drawerCallback: drawerCallback,
      dragStartBehavior: dragStartBehavior,
      scrimColor:
          scrimColor ??
          cupertino.CupertinoColors.black.withValues(
            alpha: 0.35,
          ),
      edgeDragWidth: edgeDragWidth,
      enableOpenDragGesture: enableOpenDragGesture,
      child: child,
    );
  }
}

extension MaterialScaffoldMessengerUi on material.ScaffoldMessenger {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    return Builder(
      builder: (context) {
        final theme = material.Theme.of(context);
        final background = cupertino
            .CupertinoColors
            .secondarySystemGroupedBackground
            .resolveFrom(context);
        final label = cupertino.CupertinoColors.label.resolveFrom(context);
        const shape = RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(13)),
        );
        return material.Theme(
          data: theme.copyWith(
            snackBarTheme: theme.snackBarTheme.copyWith(
              backgroundColor:
                  theme.snackBarTheme.backgroundColor ?? background,
              contentTextStyle:
                  theme.snackBarTheme.contentTextStyle ??
                  TextStyle(
                    color: label,
                  ),
              closeIconColor: theme.snackBarTheme.closeIconColor ?? label,
              elevation: theme.snackBarTheme.elevation ?? 0,
              behavior:
                  theme.snackBarTheme.behavior ??
                  material.SnackBarBehavior.floating,
              shape: theme.snackBarTheme.shape ?? shape,
            ),
            bannerTheme: theme.bannerTheme.copyWith(
              backgroundColor: theme.bannerTheme.backgroundColor ?? background,
              contentTextStyle:
                  theme.bannerTheme.contentTextStyle ??
                  TextStyle(
                    color: label,
                  ),
              elevation: theme.bannerTheme.elevation ?? 0,
              dividerColor:
                  theme.bannerTheme.dividerColor ??
                  cupertino.CupertinoColors.separator.resolveFrom(context),
            ),
          ),
          child: this,
        );
      },
    );
  }
}
