import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';

// 作用：适配页面切换动画、键盘焦点提示和文字放大镜。

extension CupertinoPageTransitionUi on cupertino.CupertinoPageTransition {
  /// Uses an Android scale and fade while following both source animations.
  Widget get ui => useMaterialUi
      ? _AndroidRouteMotion(
          key: key,
          primary: primaryRouteAnimation,
          secondary: secondaryRouteAnimation,
          linear: linearTransition,
          child: child,
        )
      : this;
}

extension CupertinoFullscreenDialogTransitionUi
    on cupertino.CupertinoFullscreenDialogTransition {
  /// Uses Android fullscreen-dialog motion without changing the route lifecycle.
  Widget get ui => useMaterialUi
      ? _AndroidRouteMotion(
          key: key,
          primary: primaryRouteAnimation,
          secondary: secondaryRouteAnimation,
          linear: linearTransition,
          enterOffset: const Offset(0, 0.08),
          child: child,
        )
      : this;
}

extension CupertinoSheetTransitionUi on cupertino.CupertinoSheetTransition {
  /// Keeps the sheet's two animation inputs and gap. Android slides the sheet
  /// without the iOS-only stacked stretch effect.
  Widget get ui => useMaterialUi
      ? Builder(
          key: key,
          builder: (context) => SizedBox.expand(
            child: Padding(
              padding: EdgeInsets.only(
                top: MediaQuery.heightOf(context) * topGap,
              ),
              child: _AndroidRouteMotion(
                primary: primaryRouteAnimation,
                secondary: secondaryRouteAnimation,
                linear: linearTransition,
                enterOffset: const Offset(0, 1),
                fade: false,
                child: child,
              ),
            ),
          ),
        )
      : this;
}

class _AndroidRouteMotion extends StatelessWidget {
  const _AndroidRouteMotion({
    super.key,
    required this.primary,
    required this.secondary,
    required this.linear,
    this.enterOffset,
    this.fade = true,
    required this.child,
  });

  final Animation<double> primary;
  final Animation<double> secondary;
  final bool linear;
  final Offset? enterOffset;
  final bool fade;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final entering = linear
        ? primary
        : primary.drive(
            CurveTween(
              curve: Curves.easeOutCubic,
            ),
          );
    final covering = linear
        ? secondary
        : secondary.drive(
            CurveTween(
              curve: Curves.easeInOut,
            ),
          );
    final offset = enterOffset;
    final moving = offset == null
        ? ScaleTransition(
            scale: entering.drive(
              Tween<double>(
                begin: 0.92,
                end: 1,
              ),
            ),
            child: child,
          )
        : SlideTransition(
            position: entering.drive(
              Tween<Offset>(
                begin: offset,
                end: Offset.zero,
              ),
            ),
            child: child,
          );
    return FadeTransition(
      opacity: covering.drive(
        Tween<double>(
          begin: 1,
          end: 0.72,
        ),
      ),
      child: fade
          ? FadeTransition(
              opacity: entering,
              child: moving,
            )
          : moving,
    );
  }
}

extension PlatformPageTransitionsBuilderUi on PageTransitionsBuilder {
  /// Selects the matching stock transitions builder for the current platform.
  /// Custom builders keep their own transitions and route gesture contract.
  PageTransitionsBuilder get ui {
    const stockAndroidBuilders = <Type>{
      material.ZoomPageTransitionsBuilder,
      material.FadeForwardsPageTransitionsBuilder,
      material.PredictiveBackPageTransitionsBuilder,
      material.PredictiveBackFullscreenPageTransitionsBuilder,
    };
    if (useCupertinoUi && stockAndroidBuilders.contains(runtimeType)) {
      return const cupertino.CupertinoPageTransitionsBuilder();
    }
    if (useMaterialUi &&
        runtimeType == cupertino.CupertinoPageTransitionsBuilder) {
      return const material.PredictiveBackPageTransitionsBuilder();
    }
    return this;
  }
}

extension PageTransitionsThemeUi on material.PageTransitionsTheme {
  /// Adapts the active platform entry while keeping the other entries intact.
  material.PageTransitionsTheme get ui {
    final platform = useCupertinoUi
        ? TargetPlatform.iOS
        : useMaterialUi
        ? TargetPlatform.android
        : null;
    if (platform == null) {
      return this;
    }
    final current = builders[platform];
    final target =
        current?.ui ??
        const material.PageTransitionsTheme().builders[platform]!;
    if (identical(current, target)) {
      return this;
    }
    return material.PageTransitionsTheme(
      builders: Map.unmodifiable({
        ...builders,
        platform: target,
      }),
    );
  }
}

extension CupertinoFocusHaloUi on cupertino.CupertinoFocusHalo {
  /// Highlights the same focused subtree with the Material theme's accent.
  /// The iOS halo's private shape is replaced by a rounded Android outline.
  Widget get ui => useMaterialUi
      ? _MaterialFocusOutline(
          key: key,
          child: child,
        )
      : this;
}

class _MaterialFocusOutline extends StatefulWidget {
  const _MaterialFocusOutline({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<_MaterialFocusOutline> createState() => _MaterialFocusOutlineState();
}

class _MaterialFocusOutlineState extends State<_MaterialFocusOutline> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final primary = material.Theme.of(context).colorScheme.primary;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (value) => setState(() => _focused = value),
      child: AnimatedContainer(
        duration: const Duration(
          milliseconds: 100,
        ),
        foregroundDecoration: ShapeDecoration(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: _focused
                ? BorderSide(
                    color: primary,
                    width: 2,
                  )
                : BorderSide.none,
          ),
        ),
        child: widget.child,
      ),
    );
  }
}

extension MaterialTextMagnifierUi on material.TextMagnifier {
  /// Keeps the gesture and caret notifier for the Cupertino lens.
  Widget get ui => useCupertinoUi
      ? _CupertinoTextLens(
          key: key,
          magnifierInfo: magnifierInfo,
        )
      : this;
}

class _CupertinoTextLens extends StatefulWidget {
  const _CupertinoTextLens({
    super.key,
    required this.magnifierInfo,
  });

  final ValueNotifier<MagnifierInfo> magnifierInfo;

  @override
  State<_CupertinoTextLens> createState() => _CupertinoTextLensState();
}

class _CupertinoTextLensState extends State<_CupertinoTextLens> {
  final controller = _MountedMagnifierController();

  @override
  Widget build(BuildContext context) => cupertino.CupertinoTextMagnifier(
    key: ObjectKey(widget.magnifierInfo),
    controller: controller,
    magnifierInfo: widget.magnifierInfo,
  );
}

// The source Material widget is positioned in a caller-owned Stack. This
// controller animates the lens without trying to acquire or remove that entry.
class _MountedMagnifierController extends MagnifierController {
  @override
  bool get shown => animationController?.isForwardOrCompleted ?? false;

  @override
  Future<void> hide({bool removeFromOverlay = true}) async {
    try {
      await animationController?.reverse().orCancel;
    } on TickerCanceled {
      // Another selection update may immediately make the lens visible again.
    }
  }
}

extension CupertinoTextMagnifierUi on cupertino.CupertinoTextMagnifier {
  /// Keeps the original controller and notifier with Android lens positioning.
  Widget get ui => useMaterialUi ? _MaterialTextLens(this) : this;
}

class _MaterialTextLens extends StatefulWidget {
  _MaterialTextLens(this.source)
    : super(
        key: source.key,
      );

  final cupertino.CupertinoTextMagnifier source;

  @override
  State<_MaterialTextLens> createState() => _MaterialTextLensState();
}

class _MaterialTextLensState extends State<_MaterialTextLens>
    with SingleTickerProviderStateMixin {
  late final AnimationController _visibility;

  @override
  void initState() {
    super.initState();
    _visibility = AnimationController(
      vsync: this,
      value: 1,
      duration: const Duration(
        milliseconds: 150,
      ),
    );
    widget.source.controller.animationController = _visibility;
  }

  @override
  void didUpdateWidget(covariant _MaterialTextLens oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previous = oldWidget.source.controller;
    if (previous != widget.source.controller) {
      _detach(previous);
      widget.source.controller.animationController = _visibility;
    }
  }

  @override
  void dispose() {
    _detach(widget.source.controller);
    _visibility.dispose();
    super.dispose();
  }

  void _detach(MagnifierController controller) {
    if (identical(
      controller.animationController,
      _visibility,
    )) {
      controller.animationController = null;
    }
  }

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(
      child: FadeTransition(
        opacity: _visibility.drive(
          CurveTween(
            curve: widget.source.animationCurve,
          ),
        ),
        child: Stack(
          children: [
            material.TextMagnifier(
              key: ObjectKey(widget.source.magnifierInfo),
              magnifierInfo: widget.source.magnifierInfo,
            ),
          ],
        ),
      ),
    ),
  );
}

extension CupertinoSheetRouteUi<T> on cupertino.CupertinoSheetRoute<T> {
  /// Styles the Android surface while retaining the source's coordinated
  /// scroll controller, pop gestures and nested sheet semantics.
  PageRoute<T> get ui {
    if (!useMaterialUi ||
        navigator != null ||
        runtimeType != cupertino.CupertinoSheetRoute<T>) {
      return this;
    }
    return _MaterialSheetRoute<T>(this);
  }
}

class _MaterialSheetRoute<T> extends cupertino.CupertinoSheetRoute<T> {
  _MaterialSheetRoute(cupertino.CupertinoSheetRoute<T> source)
    : super(
        settings: source.settings,
        scrollableBuilder: (context, controller) {
          final builder = source.scrollableBuilder;
          return material.Material(
            color: material.Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
            clipBehavior: Clip.antiAlias,
            child: builder != null
                ? builder(context, controller)
                // Support a caller using the older non-scroll builder.
                // ignore: deprecated_member_use
                : source.builder!(context),
          );
        },
        enableDrag: source.enableDrag,
        showDragHandle: source.showDragHandle,
        hasPlatformViews: source.hasPlatformViews,
        // With a default gap the SDK coordinates motion with the route below.
        topGap: source.delegatedTransition == null ? source.topGap : null,
      );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (enableDrag) {
      // The SDK links both drag recognizers to a private stretch controller
      // provided by its own transition. Keep that link for interactive sheets.
      return super.buildTransitions(
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }
    return cupertino.CupertinoSheetTransition(
      primaryRouteAnimation: animation,
      secondaryRouteAnimation: secondaryAnimation,
      linearTransition: popGestureInProgress,
      topGap: topGap,
      hasPlatformViews: hasPlatformViews,
      child: child,
    ).ui;
  }
}
