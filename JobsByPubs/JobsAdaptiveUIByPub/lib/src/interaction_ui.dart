import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';

// 作用：适配文本选择、触摸反馈、提示和承载控件的界面。

/// Material's selection widgets already supply the iOS selection editor and
/// toolbar when their theme selects iOS. Leave the field and its state intact.
extension MaterialSelectableTextUi on material.SelectableText {
  Widget get ui => useCupertinoUi ? _iosSelection(this) : this;
}

extension MaterialSelectionAreaUi on material.SelectionArea {
  Widget get ui => useCupertinoUi ? _iosSelection(this) : this;
}

Widget _iosSelection(Widget source) {
  return Builder(
    builder: (context) => provideMaterialUiLocalizations(
      context,
      material.Theme(
        data: material.Theme.of(context).copyWith(
          platform: TargetPlatform.iOS,
        ),
        child: source,
      ),
    ),
  );
}

extension MaterialTextSelectionThemeUi on material.TextSelectionTheme {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    return Builder(
      builder: (context) => cupertino.CupertinoTheme(
        data: cupertino.CupertinoTheme.of(context).copyWith(
          selectionHandleColor: data.selectionHandleColor,
        ),
        child: this,
      ),
    );
  }
}

extension MaterialInkResponseUi on material.InkResponse {
  /// Uses an iOS-style pressed fill without discarding the SDK InkResponse's
  /// shortcuts, gesture arena participation, focus or semantic callbacks.
  Widget get ui => useCupertinoUi ? _withCupertinoInk(this) : this;
}

extension MaterialInkUi on material.Ink {
  Widget get ui => useCupertinoUi ? _withCupertinoInk(this) : this;
}

Widget _withCupertinoInk(Widget source) {
  return Builder(
    builder: (context) {
      final theme = material.Theme.of(context);
      final child = material.Theme(
        data: theme.copyWith(
          splashFactory: material.NoSplash.splashFactory,
          splashColor: cupertino.CupertinoColors.transparent,
          highlightColor: cupertino.CupertinoColors.tertiarySystemFill
              .resolveFrom(context),
          hoverColor: cupertino.CupertinoColors.secondarySystemFill.resolveFrom(
            context,
          ),
        ),
        child: source,
      );
      return material.Material.maybeOf(context) == null
          ? material.Material(
              type: material.MaterialType.transparency,
              child: child,
            )
          : child;
    },
  );
}

extension MaterialSurfaceUi on material.Material {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    return Builder(
      builder: (context) {
        final theme = material.Theme.of(context);
        final background = cupertino.CupertinoColors.systemBackground
            .resolveFrom(context);
        final card = cupertino.CupertinoColors.secondarySystemGroupedBackground
            .resolveFrom(context);
        return material.Theme(
          data: theme.copyWith(
            canvasColor: background,
            cardColor: card,
            colorScheme: theme.colorScheme.copyWith(
              surface: background,
              onSurface: cupertino.CupertinoColors.label.resolveFrom(context),
            ),
          ),
          child: this,
        );
      },
    );
  }
}

extension MaterialTooltipUi on material.Tooltip {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    return Builder(
      builder: (context) {
        final base = material.TooltipTheme.of(context);
        final brightness =
            cupertino.CupertinoTheme.of(context).brightness ??
            MediaQuery.platformBrightnessOf(context);
        final dark = brightness == Brightness.dark;
        return material.TooltipTheme(
          data: base.copyWith(
            decoration:
                base.decoration ??
                BoxDecoration(
                  color: dark
                      ? const Color(0xffeeeeef)
                      : const Color(0xff303033),
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                ),
            textStyle:
                base.textStyle ??
                TextStyle(
                  color: dark
                      ? const Color(0xff1c1c1e)
                      : const Color(0xffffffff),
                  fontSize: 13,
                ),
            padding:
                base.padding ??
                const EdgeInsets.symmetric(
                  vertical: 6,
                  horizontal: 10,
                ),
          ),
          child: this,
        );
      },
    );
  }
}
