import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';

// 作用：适配 Material 与 Cupertino 的下拉刷新，并保留滚动内容。

extension MaterialRefreshIndicatorUi on material.RefreshIndicator {
  /// Keeps the material refresh state and gesture while selecting its spinner.
  Widget get ui {
    final noSpinner =
        onStatusChange != null ||
        (displacement == 0 &&
            edgeOffset == 0 &&
            strokeWidth == 0 &&
            color == null &&
            backgroundColor == null);
    if ((!useCupertinoUi && !useMaterialUi) ||
        runtimeType != material.RefreshIndicator ||
        noSpinner) {
      return this;
    }

    final showCupertinoSpinner = useCupertinoUi;
    final make = showCupertinoSpinner
        ? material.RefreshIndicator.adaptive
        : material.RefreshIndicator.new;

    Widget indicator(Widget content) => make(
      key: key,
      displacement: displacement,
      edgeOffset: edgeOffset,
      onRefresh: onRefresh,
      color: color,
      backgroundColor: backgroundColor,
      notificationPredicate: notificationPredicate,
      semanticsLabel: semanticsLabel,
      semanticsValue: semanticsValue,
      strokeWidth: strokeWidth,
      triggerMode: triggerMode,
      elevation: elevation,
      child: content,
    );

    if (!showCupertinoSpinner) {
      return indicator(child);
    }

    return Builder(
      builder: (context) {
        final theme = material.Theme.of(context);
        Widget result = theme.platform == TargetPlatform.iOS
            ? indicator(child)
            : material.Theme(
                data: theme.copyWith(
                  platform: TargetPlatform.iOS,
                ),
                child: indicator(
                  material.Theme(
                    data: theme,
                    child: child,
                  ),
                ),
              );

        if (Localizations.of<material.MaterialLocalizations>(
              context,
              material.MaterialLocalizations,
            ) ==
            null) {
          // The SDK adaptive indicator resolves a Material label even on iOS.
          result = Localizations.override(
            context: context,
            delegates: const [
              material.GlobalMaterialLocalizations.delegate,
              material.DefaultMaterialLocalizations.delegate,
            ],
            child: result,
          );
        }
        return result;
      },
    );
  }
}

extension CupertinoSliverRefreshUi on cupertino.CupertinoSliverRefreshControl {
  /// Changes the built-in spinner without replacing the sliver layout or state.
  cupertino.CupertinoSliverRefreshControl get ui {
    if (!useMaterialUi ||
        runtimeType != cupertino.CupertinoSliverRefreshControl ||
        builder !=
            cupertino.CupertinoSliverRefreshControl.buildRefreshIndicator) {
      return this;
    }

    return cupertino.CupertinoSliverRefreshControl(
      key: key,
      refreshTriggerPullDistance: refreshTriggerPullDistance,
      refreshIndicatorExtent: refreshIndicatorExtent,
      builder: _materialRefreshSliverIndicator,
      onRefresh: onRefresh,
    );
  }
}

Widget _materialRefreshSliverIndicator(
  BuildContext context,
  cupertino.RefreshIndicatorMode mode,
  double pulledExtent,
  double triggerDistance,
  double indicatorExtent,
) {
  if (mode == cupertino.RefreshIndicatorMode.inactive || pulledExtent <= 0) {
    return const SizedBox.shrink();
  }

  final value = mode == cupertino.RefreshIndicatorMode.drag
      ? (pulledExtent / triggerDistance).clamp(0.0, 1.0)
      : null;
  final label = Localizations.of<material.MaterialLocalizations>(
    context,
    material.MaterialLocalizations,
  )?.refreshIndicatorSemanticLabel;

  return Center(
    child: SizedBox.square(
      dimension: math.min(40, pulledExtent),
      child: material.RefreshProgressIndicator(
        value: value,
        semanticsLabel: label,
      ),
    ),
  );
}

extension CustomScrollViewRefreshUi on CustomScrollView {
  /// Adapts direct refresh slivers and enables refresh with default Android physics.
  Widget get ui {
    if (!useMaterialUi ||
        runtimeType != CustomScrollView ||
        scrollDirection != Axis.vertical ||
        reverse ||
        !slivers.any(
          (sliver) => sliver is cupertino.CupertinoSliverRefreshControl,
        )) {
      return this;
    }

    final implicitPhysics =
        physics == null || physics == const AlwaysScrollableScrollPhysics();
    return CustomScrollView(
      key: key,
      scrollDirection: scrollDirection,
      reverse: reverse,
      controller: controller,
      primary: primary,
      physics: scrollBehavior == null && implicitPhysics
          ? const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            )
          : physics,
      scrollBehavior: scrollBehavior,
      shrinkWrap: shrinkWrap,
      center: center,
      anchor: anchor,
      // ignore: deprecated_member_use
      cacheExtent: cacheExtent,
      scrollCacheExtent: scrollCacheExtent,
      paintOrder: paintOrder,
      slivers: [
        for (final sliver in slivers)
          if (sliver is cupertino.CupertinoSliverRefreshControl)
            sliver.ui
          else
            sliver,
      ],
      semanticChildCount: semanticChildCount,
      dragStartBehavior: dragStartBehavior,
      keyboardDismissBehavior: keyboardDismissBehavior,
      restorationId: restorationId,
      clipBehavior: clipBehavior,
      hitTestBehavior: hitTestBehavior,
    );
  }
}
