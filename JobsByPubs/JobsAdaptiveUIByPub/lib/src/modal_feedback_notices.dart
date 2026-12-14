part of 'modal_feedback_ui.dart';

// 作用：在 iOS 风格界面适配短提示、操作按钮和横幅。

const _feedbackBackground = Color(0xF22C2C2E);
const _feedbackLight = Color(0xFFFFFFFF);
const _feedbackDark = Color(0xFF1C1C1E);
const _feedbackLightTint = Color(0xFF9ACBFF);
const _feedbackDarkTint = Color(0xFF005DB4);
const _feedbackShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(13)),
);

extension SnackBarUi on material.SnackBar {
  /// Keeps the ScaffoldMessenger API, queue and dismissal reasons available.
  material.SnackBar get ui {
    if (!useCupertinoUi) {
      return this;
    }
    final background = backgroundColor ?? _feedbackBackground;
    final placement = behavior ?? material.SnackBarBehavior.floating;
    final actionSource = action;
    return material.SnackBar(
      key: key,
      backgroundColor: background,
      elevation: elevation ?? 0,
      margin:
          margin ??
          (width == null && placement == material.SnackBarBehavior.floating
              ? const EdgeInsetsDirectional.fromSTEB(
                  12,
                  0,
                  12,
                  8,
                )
              : null),
      padding: padding,
      width: width,
      shape: shape ?? _feedbackShape,
      hitTestBehavior: hitTestBehavior,
      behavior: placement,
      action: actionSource == null
          ? null
          : _snackBarAction(actionSource, background),
      actionOverflowThreshold: actionOverflowThreshold,
      showCloseIcon: showCloseIcon,
      closeIconColor: closeIconColor ?? _feedbackForeground(background),
      duration: duration,
      persist: persist,
      animation: animation,
      onVisible: onVisible,
      dismissDirection: dismissDirection,
      clipBehavior: clipBehavior,
      content: _FeedbackLabel(
        background: background,
        child: content,
      ),
    );
  }
}

extension SnackBarActionUi on material.SnackBarAction {
  material.SnackBarAction get ui => useCupertinoUi
      ? _snackBarAction(
          this,
          _feedbackBackground,
        )
      : this;
}

material.SnackBarAction _snackBarAction(
  material.SnackBarAction source,
  Color background,
) {
  return material.SnackBarAction(
    key: source.key,
    textColor: source.textColor ?? _feedbackTint(background),
    disabledTextColor: source.disabledTextColor,
    backgroundColor: source.backgroundColor,
    disabledBackgroundColor: source.disabledBackgroundColor,
    label: source.label,
    onPressed: source.onPressed,
  );
}

extension MaterialBannerUi on material.MaterialBanner {
  /// Restyles the notice and its known actions without replacing the messenger
  /// protocol. Custom actions keep their own widgets.
  material.MaterialBanner get ui {
    if (!useCupertinoUi) {
      return this;
    }
    final background = backgroundColor ?? _feedbackBackground;
    return material.MaterialBanner(
      key: key,
      content: _FeedbackLabel(
        background: background,
        style: contentTextStyle,
        child: content,
      ),
      contentTextStyle: contentTextStyle,
      actions: [
        for (final action in actions) _bannerAction(action, background),
      ],
      elevation: elevation ?? 0,
      leading: leading,
      minActionBarHeight: minActionBarHeight,
      backgroundColor: background,
      surfaceTintColor:
          surfaceTintColor ?? cupertino.CupertinoColors.transparent,
      shadowColor: shadowColor,
      dividerColor: dividerColor ?? cupertino.CupertinoColors.transparent,
      padding: padding,
      margin: margin,
      leadingPadding: leadingPadding,
      forceActionsBelow: forceActionsBelow,
      overflowAlignment: overflowAlignment,
      animation: animation,
      onVisible: onVisible,
    );
  }
}

Widget _bannerAction(Widget action, Color background) {
  final target = switch (action) {
    material.ButtonStyleButton() => action.ui,
    material.IconButton() => action.ui,
    _ => action,
  };
  return Builder(
    builder: (context) => cupertino.CupertinoTheme(
      data: cupertino.CupertinoTheme.of(context).copyWith(
        primaryColor: _feedbackTint(background),
      ),
      child: target,
    ),
  );
}

Color _feedbackForeground(Color background) =>
    material.ThemeData.estimateBrightnessForColor(background) == Brightness.dark
    ? _feedbackLight
    : _feedbackDark;

Color _feedbackTint(Color background) =>
    material.ThemeData.estimateBrightnessForColor(background) == Brightness.dark
    ? _feedbackLightTint
    : _feedbackDarkTint;

class _FeedbackLabel extends StatelessWidget {
  const _FeedbackLabel({
    required this.background,
    required this.child,
    this.style,
  });

  final Color background;
  final Widget child;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = cupertino.CupertinoTheme.of(context).textTheme.textStyle;
    return DefaultTextStyle(
      style: base
          .copyWith(
            color: _feedbackForeground(background),
          )
          .merge(style),
      child: child,
    );
  }
}
