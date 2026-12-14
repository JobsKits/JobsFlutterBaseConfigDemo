import 'dart:ui' show ImageFilter;
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'control_ui.dart';
import 'dialog_ui.dart';
import 'platform.dart';

part 'modal_feedback_notices.dart';
part 'modal_feedback_routes.dart';

// 作用：组织弹窗与反馈扩展，并提供对话框和弹层的适配。

const _sheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(
    top: Radius.circular(18),
  ),
);

extension DialogUi on material.Dialog {
  /// Applies the iOS popup surface treatment while retaining dialog insets,
  /// custom content, semantics and the source's fullscreen constructor choice.
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    return Builder(
      builder: (context) => _cupertinoDialogTheme(
        context,
        this,
      ),
    );
  }
}

extension BottomSheetUi on material.BottomSheet {
  /// Applies iOS sheet styling while keeping the original drag controller and
  /// open, close and drag callbacks attached to the sheet.
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    return Builder(
      builder: (context) => _cupertinoSheetTheme(
        context,
        this,
      ),
    );
  }
}

extension CupertinoPopupSurfaceUi on cupertino.CupertinoPopupSurface {
  /// Uses a Material surface. An explicitly unpainted popup keeps its optional
  /// blur so content intended to float above the backdrop remains visible.
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    return Builder(
      key: key,
      builder: (context) {
        final scheme = material.Theme.of(context).colorScheme;
        final surface = material.Material(
          type: isSurfacePainted
              ? material.MaterialType.card
              : material.MaterialType.transparency,
          color: isSurfacePainted ? scheme.surfaceContainerHigh : null,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: child,
        );
        if (isSurfacePainted || blurSigma == 0) {
          return surface;
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: blurSigma,
              sigmaY: blurSigma,
            ),
            child: surface,
          ),
        );
      },
    );
  }
}

Widget _cupertinoDialogTheme(BuildContext context, Widget child) {
  final theme = material.Theme.of(context);
  final dialog = material.DialogTheme.of(context);
  return material.Theme(
    data: theme.copyWith(
      textTheme: _cupertinoBodyText(context, theme),
      dialogTheme: dialog.copyWith(
        backgroundColor:
            dialog.backgroundColor ??
            cupertino.CupertinoColors.secondarySystemGroupedBackground
                .resolveFrom(context),
        elevation: dialog.elevation ?? 0,
        surfaceTintColor:
            dialog.surfaceTintColor ?? cupertino.CupertinoColors.transparent,
        shape:
            dialog.shape ??
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
        constraints:
            dialog.constraints ??
            const BoxConstraints(
              minWidth: 270,
            ),
      ),
    ),
    child: child,
  );
}

Widget _cupertinoSheetTheme(BuildContext context, Widget child) {
  final theme = material.Theme.of(context);
  final sheet = theme.bottomSheetTheme;
  final surface = cupertino.CupertinoColors.secondarySystemGroupedBackground
      .resolveFrom(context);
  return material.Theme(
    data: theme.copyWith(
      textTheme: _cupertinoBodyText(context, theme),
      bottomSheetTheme: sheet.copyWith(
        backgroundColor: sheet.backgroundColor ?? surface,
        modalBackgroundColor: sheet.modalBackgroundColor ?? surface,
        elevation: sheet.elevation ?? 0,
        modalElevation: sheet.modalElevation ?? 0,
        shape: sheet.shape ?? _sheetShape,
        clipBehavior: sheet.clipBehavior ?? Clip.antiAlias,
        dragHandleColor:
            sheet.dragHandleColor ??
            cupertino.CupertinoColors.systemGrey3.resolveFrom(context),
        dragHandleSize: sheet.dragHandleSize ?? const Size(36, 5),
      ),
    ),
    child: child,
  );
}

material.TextTheme _cupertinoBodyText(
  BuildContext context,
  material.ThemeData theme,
) => theme.textTheme.copyWith(
  bodyMedium: cupertino.CupertinoTheme.of(context).textTheme.textStyle,
);
