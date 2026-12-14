part of 'modal_feedback_ui.dart';

// 作用：适配对话框和底部弹层的路由，并保留关闭时的返回值。

extension MaterialDialogRouteUi<T> on material.DialogRoute<T> {
  /// Selects the dialog transition before this route is pushed. Continue to
  /// adapt widgets returned by the original content builder where needed.
  PopupRoute<T> get ui {
    if (!useCupertinoUi ||
        navigator != null ||
        runtimeType != material.DialogRoute<T>) {
      return this;
    }
    final source = this;
    return RawDialogRoute<T>(
      settings: settings,
      requestFocus: requestFocus ? true : null,
      anchorPoint: anchorPoint,
      traversalEdgeBehavior: traversalEdgeBehavior,
      directionalTraversalEdgeBehavior: directionalTraversalEdgeBehavior,
      fullscreenDialog: fullscreenDialog,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor: barrierColor,
      transitionDuration: const Duration(
        milliseconds: 250,
      ),
      transitionBuilder:
          (
            context,
            animation,
            secondaryAnimation,
            child,
          ) {
            final opacity = animation.drive(
              CurveTween(
                curve: Curves.easeOut,
              ),
            );
            return FadeTransition(
              opacity: opacity,
              child: ScaleTransition(
                scale: opacity.drive(
                  Tween<double>(
                    begin: 0.93,
                    end: 1,
                  ),
                ),
                child: child,
              ),
            );
          },
      pageBuilder:
          (
            context,
            animation,
            secondaryAnimation,
          ) => _cupertinoDialogTheme(
            context,
            source.buildPage(
              context,
              animation,
              secondaryAnimation,
            ),
          ),
    );
  }
}

extension CupertinoDialogRouteUi<T> on cupertino.CupertinoDialogRoute<T> {
  /// Selects the Android dialog transition before this route is pushed.
  /// A source-specified custom transition still takes precedence.
  PopupRoute<T> get ui {
    if (!useMaterialUi ||
        navigator != null ||
        runtimeType != cupertino.CupertinoDialogRoute<T>) {
      return this;
    }
    return RawDialogRoute<T>(
      pageBuilder: buildPage,
      settings: settings,
      requestFocus: requestFocus ? true : null,
      anchorPoint: anchorPoint,
      traversalEdgeBehavior: traversalEdgeBehavior,
      directionalTraversalEdgeBehavior: directionalTraversalEdgeBehavior,
      fullscreenDialog: fullscreenDialog,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor: barrierColor,
      transitionDuration: transitionBuilder == null
          ? const Duration(
              milliseconds: 150,
            )
          : transitionDuration,
      transitionBuilder:
          transitionBuilder ??
          (
            context,
            animation,
            secondaryAnimation,
            child,
          ) => FadeTransition(
            opacity: animation.drive(
              CurveTween(
                curve: Curves.easeOut,
              ),
            ),
            child: child,
          ),
    );
  }
}

extension ModalBottomSheetRouteUi<T> on material.ModalBottomSheetRoute<T> {
  /// Applies iOS styling to the built sheet and keeps its gesture mechanics,
  /// Navigator result, captured themes and animation controller.
  PopupRoute<T> get ui {
    if (!useCupertinoUi ||
        navigator != null ||
        runtimeType != material.ModalBottomSheetRoute<T>) {
      return this;
    }
    return _CupertinoStyledSheetRoute(this);
  }
}

class _CupertinoStyledSheetRoute<T> extends material.ModalBottomSheetRoute<T> {
  _CupertinoStyledSheetRoute(material.ModalBottomSheetRoute<T> source)
    : super(
        builder: source.builder,
        capturedThemes: source.capturedThemes,
        barrierLabel: source.barrierLabel,
        barrierOnTapHint: source.barrierOnTapHint,
        backgroundColor: source.backgroundColor,
        elevation: source.elevation,
        shape: source.shape ?? _sheetShape,
        clipBehavior: source.clipBehavior,
        constraints: source.constraints,
        modalBarrierColor: source.modalBarrierColor,
        isDismissible: source.isDismissible,
        enableDrag: source.enableDrag,
        showDragHandle: source.showDragHandle,
        isScrollControlled: source.isScrollControlled,
        scrollControlDisabledMaxHeightRatio:
            source.scrollControlDisabledMaxHeightRatio,
        settings: source.settings,
        requestFocus: source.requestFocus ? true : null,
        transitionAnimationController: source.transitionAnimationController,
        anchorPoint: source.anchorPoint,
        useSafeArea: source.useSafeArea,
        sheetAnimationStyle: source.sheetAnimationStyle,
      );

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return provideMaterialUiLocalizations(
      context,
      _cupertinoSheetTheme(
        context,
        super.buildPage(
          context,
          animation,
          secondaryAnimation,
        ),
      ),
    );
  }
}

extension CupertinoModalPopupRouteUi<T>
    on cupertino.CupertinoModalPopupRoute<T> {
  /// Presents the builder in a Material bottom sheet without adding drag
  /// dismissal to a source popup that only requested barrier dismissal.
  PopupRoute<T> get ui {
    if (!useMaterialUi ||
        navigator != null ||
        runtimeType != cupertino.CupertinoModalPopupRoute<T>) {
      return this;
    }
    return _MaterialStyledPopupRoute<T>(this);
  }
}

class _MaterialStyledPopupRoute<T> extends material.ModalBottomSheetRoute<T> {
  _MaterialStyledPopupRoute(cupertino.CupertinoModalPopupRoute<T> source)
    : _filter = source.filter,
      _dismissibleForSemantics = source.semanticsDismissible,
      super(
        builder: (context) {
          final child = source.builder(context);
          return switch (child) {
            cupertino.CupertinoActionSheet() => child.ui,
            cupertino.CupertinoPopupSurface() => child.ui,
            _ => child,
          };
        },
        barrierLabel: source.barrierLabel,
        modalBarrierColor: source.barrierColor,
        isDismissible: source.barrierDismissible,
        enableDrag: false,
        showDragHandle: false,
        isScrollControlled: true,
        settings: source.settings,
        requestFocus: source.requestFocus ? true : null,
        anchorPoint: source.anchorPoint,
        useSafeArea: true,
      );

  final ImageFilter? _filter;
  final bool _dismissibleForSemantics;

  @override
  ImageFilter? get filter => _filter;

  @override
  bool get semanticsDismissible => _dismissibleForSemantics;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return provideMaterialUiLocalizations(
      context,
      super.buildPage(
        context,
        animation,
        secondaryAnimation,
      ),
    );
  }
}
