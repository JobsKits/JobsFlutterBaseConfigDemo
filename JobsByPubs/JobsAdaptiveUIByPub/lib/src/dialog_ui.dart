import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';

// 作用：适配警告框、普通对话框、操作菜单及其中的按钮。

extension JobsMaterialAlertUi on material.AlertDialog {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    final heading = icon == null
        ? title
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [icon!, ?title],
          );
    final dialog = cupertino.CupertinoAlertDialog(
      title: heading,
      content: content,
      actions: actions?.map(_cupertinoDialogAction).toList() ?? const [],
    );
    return Semantics(
      key: key,
      label: semanticLabel,
      child: dialog,
    );
  }
}

extension JobsCupertinoAlertUi on cupertino.CupertinoAlertDialog {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    if (scrollController != null || actionScrollController != null) {
      return material.Dialog(
        key: key,
        child: _MaterialSheetBody(
          title: title,
          message: content,
          messageController: scrollController,
          actionsController: actionScrollController,
          actions: actions.map(_materialDialogAction).toList(),
        ),
      );
    }
    return material.AlertDialog(
      key: key,
      title: title,
      content: content,
      actions: actions.map(_materialDialogAction).toList(),
      scrollable: true,
    );
  }
}

extension JobsMaterialSimpleDialogUi on material.SimpleDialog {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    final dialog = cupertino.CupertinoAlertDialog(
      title: title,
      actions: children?.map(_cupertinoDialogAction).toList() ?? const [],
    );
    return Semantics(
      key: key,
      label: semanticLabel,
      child: dialog,
    );
  }
}

extension JobsMaterialSimpleDialogOptionUi on material.SimpleDialogOption {
  Widget get ui => useCupertinoUi ? _cupertinoDialogAction(this) : this;
}

extension JobsCupertinoDialogActionUi on cupertino.CupertinoDialogAction {
  Widget get ui => useMaterialUi ? _materialDialogAction(this) : this;
}

extension JobsCupertinoActionSheetActionUi
    on cupertino.CupertinoActionSheetAction {
  Widget get ui => useMaterialUi ? _materialDialogAction(this) : this;
}

extension JobsCupertinoActionSheetUi on cupertino.CupertinoActionSheet {
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    return SafeArea(
      key: key,
      top: false,
      child: _MaterialSheetBody(
        title: title,
        message: message,
        messageController: messageScrollController,
        actionsController: actionScrollController,
        actions: [
          ...?actions?.map(_materialDialogAction),
          if (cancelButton case final cancel?) _materialDialogAction(cancel),
        ],
      ),
    );
  }
}

Widget _cupertinoDialogAction(Widget child) {
  return switch (child) {
    material.ButtonStyleButton(
      :final key,
      :final onPressed,
      onLongPress: null,
      child: final label?,
    ) =>
      cupertino.CupertinoDialogAction(
        key: key,
        onPressed: onPressed,
        isDefaultAction: child is material.FilledButton,
        child: label,
      ),
    material.SimpleDialogOption(
      :final key,
      :final onPressed,
      child: final label?,
    ) =>
      cupertino.CupertinoDialogAction(
        key: key,
        onPressed: onPressed,
        child: label,
      ),
    _ => child,
  };
}

Widget _materialDialogAction(Widget child) {
  return switch (child) {
    cupertino.CupertinoDialogAction(
      :final key,
      :final onPressed,
      :final isDefaultAction,
      :final isDestructiveAction,
      :final mouseCursor,
      :final textStyle,
      child: final label,
    ) =>
      _materialAction(
        key: key,
        onPressed: onPressed,
        isDefault: isDefaultAction,
        isDestructive: isDestructiveAction,
        mouseCursor: mouseCursor,
        textStyle: textStyle,
        child: label,
      ),
    cupertino.CupertinoActionSheetAction(
      :final key,
      :final onPressed,
      :final isDefaultAction,
      :final isDestructiveAction,
      :final focusNode,
      :final mouseCursor,
      :final focusColor,
      child: final label,
    ) =>
      _materialAction(
        key: key,
        onPressed: onPressed,
        isDefault: isDefaultAction,
        isDestructive: isDestructiveAction,
        focusNode: focusNode,
        mouseCursor: mouseCursor,
        focusColor: focusColor,
        child: label,
      ),
    _ => child,
  };
}

Widget _materialAction({
  required Key? key,
  required VoidCallback? onPressed,
  required bool isDefault,
  required bool isDestructive,
  FocusNode? focusNode,
  MouseCursor? mouseCursor,
  Color? focusColor,
  TextStyle? textStyle,
  required Widget child,
}) {
  return Builder(
    key: key,
    builder: (context) {
      final theme = material.Theme.of(context);
      return material.TextButton(
        onPressed: onPressed,
        focusNode: focusNode,
        style:
            material.TextButton.styleFrom(
              foregroundColor: isDestructive ? theme.colorScheme.error : null,
              enabledMouseCursor: mouseCursor,
              textStyle: isDefault
                  ? (textStyle ?? const TextStyle()).copyWith(
                      fontWeight: FontWeight.w600,
                    )
                  : textStyle,
            ).copyWith(
              overlayColor: focusColor == null
                  ? null
                  : WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.focused)
                          ? focusColor
                          : null,
                    ),
            ),
        child: child,
      );
    },
  );
}

class _MaterialSheetBody extends StatelessWidget {
  const _MaterialSheetBody({
    this.title,
    this.message,
    this.messageController,
    this.actionsController,
    required this.actions,
  });

  final Widget? title;
  final Widget? message;
  final ScrollController? messageController;
  final ScrollController? actionsController;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = material.Theme.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title case final heading?)
              DefaultTextStyle(
                style: theme.textTheme.titleLarge!,
                child: heading,
              ),
            if (message case final content?)
              Flexible(
                child: SingleChildScrollView(
                  controller: messageController,
                  padding: const EdgeInsets.only(
                    top: 12,
                  ),
                  child: content,
                ),
              ),
            if (actions.isNotEmpty)
              Flexible(
                child: SingleChildScrollView(
                  controller: actionsController,
                  padding: const EdgeInsets.only(
                    top: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: actions,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Chooses the dialog route before adding it to the Navigator. Pass an adapted
/// dialog from [builder] to choose the presentation of its contents as well.
Future<T?> showJobsDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  Color? barrierColor,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Offset? anchorPoint,
  bool? requestFocus,
}) {
  if (useCupertinoUi) {
    return cupertino.showCupertinoDialog<T>(
      context: context,
      builder: bindJobsUiBuilder(builder),
      barrierDismissible: barrierDismissible ?? false,
      barrierColor: barrierColor,
      barrierLabel:
          barrierLabel ??
          Localizations.of<cupertino.CupertinoLocalizations>(
            context,
            cupertino.CupertinoLocalizations,
          )?.modalBarrierDismissLabel ??
          const cupertino.DefaultCupertinoLocalizations()
              .modalBarrierDismissLabel,
      useRootNavigator: useRootNavigator,
      routeSettings: routeSettings,
      anchorPoint: anchorPoint,
      requestFocus: requestFocus,
    );
  }
  return material.showDialog<T>(
    context: context,
    builder: bindJobsUiBuilder(builder),
    barrierDismissible: barrierDismissible ?? true,
    barrierColor: barrierColor,
    barrierLabel: barrierLabel,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    anchorPoint: anchorPoint,
    requestFocus: requestFocus,
  );
}

/// Chooses the native-style action sheet or Material modal bottom sheet.
Future<T?> showJobsActionSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) {
  if (useCupertinoUi) {
    return cupertino.showCupertinoModalPopup<T>(
      context: context,
      builder: bindJobsUiBuilder(builder),
      barrierDismissible: barrierDismissible,
      semanticsDismissible: barrierDismissible,
      useRootNavigator: useRootNavigator,
      routeSettings: routeSettings,
    );
  }
  return material.showModalBottomSheet<T>(
    context: context,
    builder: bindJobsUiBuilder(builder),
    isDismissible: barrierDismissible,
    enableDrag: barrierDismissible,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    isScrollControlled: true,
    useSafeArea: true,
  );
}
