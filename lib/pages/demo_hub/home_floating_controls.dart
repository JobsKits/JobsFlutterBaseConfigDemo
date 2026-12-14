import 'dart:async';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_platform_lab/jobs_platform_lab.dart';
import '../../commons/index.dart' show AppImages, AppSounds, AppTextStyles;

// 作用：实现首页的时间、滚动定位和调试悬浮控件。

class HomeFloatingController extends ChangeNotifier {
  void showDebugEntry() => notifyListeners();
}

/// 首页独占控件；离开首页时停止刷新、动画和独立的摇动监听。
class HomeFloatingControls extends StatefulWidget {
  const HomeFloatingControls({
    super.key,
    required this.child,
    required this.active,
    required this.showClock,
    required this.onClockVisibilityChanged,
    this.controller,
    this.onPress,
    this.onOpenDebug,
    this.onOpenClock,
    this.navigationBarHeight,
  });

  final Widget child;
  final bool active;
  final bool showClock;
  final ValueChanged<bool> onClockVisibilityChanged;
  final HomeFloatingController? controller;
  final VoidCallback? onPress;
  final VoidCallback? onOpenDebug;
  final VoidCallback? onOpenClock;
  final double? navigationBarHeight;

  @override
  State<HomeFloatingControls> createState() => _HomeFloatingControlsState();
}

class _HomeFloatingControlsState extends State<HomeFloatingControls>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final spin = AnimationController(
    vsync: this,
    duration: const Duration(
      seconds: 3,
    ),
  );
  late final fuse = AnimationController(
    vsync: this,
    duration: const Duration(
      milliseconds: 1200,
    ),
  );
  final elapsed = Stopwatch();
  AudioPlayer? audio;
  Timer? ticker;
  StreamSubscription<Map<String, dynamic>>? shake;
  Future<void> shakeCommands = Future<void>.value();
  bool foreground = true;
  bool spinning = true;
  bool debugVisible = false;
  bool holding = false;
  ModalRoute<dynamic>? route;
  Animation<double>? routeAnimation;
  bool get enabled =>
      widget.active &&
      foreground &&
      (route?.isCurrent ?? true) &&
      (routeAnimation?.status ?? AnimationStatus.completed) ==
          AnimationStatus.completed;

  String text(String key) => tr(context, key);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.controller?.addListener(showDebug);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = ModalRoute.of(context);
    if (route != next) {
      routeAnimation?.removeStatusListener(routeChanged);
      route = next;
      routeAnimation = next?.animation;
      routeAnimation?.addStatusListener(routeChanged);
    }
    syncActivity();
  }

  void routeChanged(AnimationStatus status) {
    if (!mounted) return;
    syncActivity();
    setState(() {});
  }

  @override
  void didUpdateWidget(HomeFloatingControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(showDebug);
      widget.controller?.addListener(showDebug);
    }
    syncActivity();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    foreground = state == AppLifecycleState.resumed;
    syncActivity();
    if (mounted) setState(() {});
  }

  void syncActivity() {
    if (enabled) {
      if (widget.showClock || spinning) {
        ticker ??= Timer.periodic(
          const Duration(
            seconds: 1,
          ),
          (_) {
            if (mounted) setState(() {});
          },
        );
      } else {
        ticker?.cancel();
        ticker = null;
      }
      if (spinning) {
        elapsed.start();
        if (!MediaQuery.disableAnimationsOf(context) && !spin.isAnimating) {
          spin.repeat();
        }
      }
      if (MediaQuery.disableAnimationsOf(context)) spin.stop();
      if (JobsPlatformLab.hasNativeBridge && shake == null) {
        shake = JobsPlatformLab.events('shake').listen(
          (_) {
            if (mounted && enabled) showDebug();
          },
          onError: (Object _) {},
        );
        queueShake('shake.start');
      }
    } else {
      ticker?.cancel();
      ticker = null;
      elapsed.stop();
      spin.stop();
      stopHolding();
      if (shake != null) {
        unawaited(shake?.cancel());
        shake = null;
        queueShake('shake.stop');
      }
    }
  }

  void queueShake(String method) {
    // 按监听顺序串行，避免快速切页留下迟到的 start。
    shakeCommands = shakeCommands.then((_) async {
      try {
        await JobsPlatformLab.invoke<void>(method);
      } on MissingPluginException {
        // 无传感器平台仍可从设置恢复入口。
      } on PlatformException {
        // 模拟器没有加速度计；保留手动恢复入口。
      }
    });
  }

  void showDebug() {
    if (mounted) setState(() => debugVisible = true);
  }

  void hideClock() {
    if (enabled && widget.showClock) {
      widget.onClockVisibilityChanged(false);
    }
  }

  void toast(String key) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(text(key)),
        duration: const Duration(
          seconds: 1,
        ),
      ),
    );
  }

  void toggleSpin() {
    setState(() => spinning = !spinning);
    if (!spinning) {
      spin.stop();
      elapsed.stop();
    }
    syncActivity();
    unawaited(HapticFeedback.lightImpact());
    toast(spinning ? '继续旋转与计时' : '已暂停旋转与计时');
  }

  Future<void> press() async {
    widget.onPress?.call();
    unawaited(HapticFeedback.lightImpact());
    try {
      audio ??= AudioPlayer();
      await audio!.play(AppSounds.spin);
    } on Exception {
      // 音频设备不可用时仍保留列表跳转和触觉反馈。
    }
  }

  void stopHolding() {
    holding = false;
    fuse.stop();
    fuse.value = 0;
  }

  void openDebug() {
    if (widget.onOpenDebug case final callback?) {
      callback();
      return;
    }
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(text('调试工具')),
              ),
              ListTile(
                title: Text(text('悬浮时间')),
                trailing: Switch(
                  value: widget.showClock,
                  onChanged: (value) {
                    widget.onClockVisibilityChanged(value);
                    Navigator.pop(context);
                  },
                ),
              ),
              ListTile(
                title: Text(text('长按隐藏，摇动手机恢复')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    routeAnimation?.removeStatusListener(routeChanged);
    widget.controller?.removeListener(showDebug);
    ticker?.cancel();
    elapsed.stop();
    unawaited(shake?.cancel());
    if (shake != null) queueShake('shake.stop');
    unawaited(audio?.dispose());
    spin.dispose();
    fuse.dispose();
    super.dispose();
  }

  ({
    Size size,
    EdgeInsets padding,
  })
  clockLayout(
    Rect area,
    TextStyle style,
    TextStyle labelStyle,
    JobsDemoScale scale,
  ) {
    if (area.isEmpty) {
      return (
        size: Size.zero,
        padding: EdgeInsets.zero,
      );
    }
    final padding = EdgeInsets.symmetric(
      horizontal: math.min(
        scale.width(16),
        area.width / 4,
      ),
      vertical: math.min(
        scale.height(10),
        area.height / 4,
      ),
    );
    final painter = TextPainter(
      // 预留完整时分秒，避免每秒数字变化牵动控件边界。
      text: clockText('88:88:88', style, labelStyle),
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      textHeightBehavior: DefaultTextStyle.of(context).textHeightBehavior,
    )..layout();
    final width = math.min(
      area.width,
      (painter.width + padding.horizontal + scale.width(2)).ceilToDouble(),
    );
    painter.layout(
      maxWidth: math.max(
        0,
        width - padding.horizontal,
      ),
    );
    final height = math.min(
      area.height,
      math.max(
        scale.height(48),
        (painter.height + padding.vertical).ceilToDouble(),
      ),
    );
    painter.dispose();
    return (
      size: Size(width, height),
      padding: padding,
    );
  }

  TextSpan clockText(String clock, TextStyle style, TextStyle labelStyle) =>
      TextSpan(
        style: style,
        children: [
          TextSpan(
            text: '${text('当前时间')}\n',
            style: labelStyle,
          ),
          TextSpan(
            text: clock,
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final clock = [
      now.hour,
      now.minute,
      now.second,
    ].map((part) => part.toString().padLeft(2, '0')).join(':');
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        Positioned.fill(
          child: Offstage(
            offstage: !enabled,
            child: LayoutBuilder(
              builder: (context, bounds) {
                final scale = JobsDemoScale.of(context);
                final insets = MediaQuery.paddingOf(context);
                final horizontalMargin = scale.width(8);
                final verticalMargin = scale.height(8);
                final buttonSize = Size.square(scale.radius(50));
                final area = Rect.fromLTRB(
                  insets.left + horizontalMargin,
                  insets.top + verticalMargin,
                  math.max(
                    insets.left + horizontalMargin,
                    bounds.maxWidth - insets.right - horizontalMargin,
                  ),
                  math.max(
                    insets.top + verticalMargin,
                    bounds.maxHeight - insets.bottom - verticalMargin,
                  ),
                );
                final clockArea = Rect.fromLTRB(
                  insets.left + horizontalMargin,
                  area.top,
                  math.max(
                    insets.left + horizontalMargin,
                    bounds.maxWidth - insets.right - horizontalMargin,
                  ),
                  area.bottom,
                );
                final clockStyle = Theme.of(context).textTheme.bodyMedium!
                    .copyWith(
                      inherit: false,
                      color: Colors.white,
                      fontSize: scale.font(18),
                      fontWeight: FontWeight.bold,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    );
                final clockLabelStyle = AppTextStyles.floatingClockLabel(scale);
                final clockGeometry = clockLayout(
                  clockArea,
                  clockStyle,
                  clockLabelStyle,
                  scale,
                );
                final navigationBarHeight = widget.navigationBarHeight;
                return Stack(
                  children: [
                    _Dockable(
                      key: const ValueKey('floating-clock-position'),
                      area: clockArea,
                      size: clockGeometry.size,
                      initial: navigationBarHeight != null
                          ? Offset(
                              insets.left + scale.width(15),
                              clockArea.top + navigationBarHeight,
                            )
                          : Offset(
                              clockArea.center.dx -
                                  clockGeometry.size.width / 2,
                              clockArea.bottom -
                                  math.max(
                                    scale.height(86),
                                    clockGeometry.size.height,
                                  ),
                            ),
                      keepDockedOnResize: true,
                      longPressToDrag: true,
                      onHoldWithoutDrag: hideClock,
                      onTap: widget.onOpenClock,
                      visible: widget.showClock,
                      child: Semantics(
                        label: text('悬浮时间'),
                        button: true,
                        onTap: widget.onOpenClock,
                        onLongPress: hideClock,
                        child: Material(
                          key: const ValueKey('floating-clock'),
                          color: JobsDemoColors.clockControl(context),
                          borderRadius: BorderRadius.circular(scale.radius(10)),
                          child: SingleChildScrollView(
                            primary: false,
                            physics: const ClampingScrollPhysics(),
                            padding: clockGeometry.padding,
                            child: Text.rich(
                              clockText(clock, clockStyle, clockLabelStyle),
                              key: const ValueKey('floating-clock-text'),
                              textAlign: TextAlign.center,
                              textHeightBehavior: DefaultTextStyle.of(context)
                                  .textHeightBehavior,
                            ),
                          ),
                        ),
                      ),
                    ),
                    _Dockable(
                      key: const ValueKey('floating-press-position'),
                      area: area,
                      size: buttonSize,
                      initial: Offset(
                        insets.left + scale.width(15),
                        area.bottom - buttonSize.height,
                      ),
                      child: _FloatingAction(
                        label: text('按'),
                        onTap: () => unawaited(press()),
                        onHold: () {
                          holding = true;
                          fuse.forward(
                            from: 0,
                          );
                        },
                        onRelease: stopHolding,
                        child: AnimatedBuilder(
                          animation: fuse,
                          builder: (context, _) => Transform.scale(
                            scale: holding ? 1.18 : 1,
                            child: Material(
                              key: const ValueKey('floating-press'),
                              shape: const CircleBorder(),
                              color: JobsDemoColors.holdControl(context),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Center(
                                    child: Text(
                                      text('按'),
                                      style: AppTextStyles.floatingClockHint(
                                        scale,
                                      ),
                                    ),
                                  ),
                                  if (holding)
                                    Padding(
                                      padding: EdgeInsets.all(scale.radius(2)),
                                      child: CircularProgressIndicator(
                                        value: fuse.value,
                                        color: Colors.white,
                                        backgroundColor: Colors.white24,
                                        strokeWidth: scale.radius(4),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    _Dockable(
                      key: const ValueKey('floating-spin-position'),
                      area: area,
                      size: buttonSize,
                      initial: Offset(
                        area.right - buttonSize.width - scale.width(2),
                        area.bottom - buttonSize.height,
                      ),
                      child: _FloatingAction(
                        label: text(spinning ? '暂停旋转与计时' : '继续旋转与计时'),
                        onTap: toggleSpin,
                        onHold: () => toast('长按了悬浮按钮'),
                        child: RotationTransition(
                          turns: spin,
                          child: Material(
                            key: const ValueKey('floating-spin'),
                            shape: const CircleBorder(),
                            color: JobsDemoColors.debugControl(context),
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.all(scale.radius(6)),
                                child: Text(
                                  '${elapsed.elapsed.inSeconds}',
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.floatingClockValue(
                                    scale,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    _Dockable(
                      key: const ValueKey('floating-debug-position'),
                      area: area,
                      size: buttonSize,
                      initial: Offset(
                        area.right - buttonSize.width - horizontalMargin,
                        area.center.dy,
                      ),
                      visible: debugVisible,
                      child: _FloatingAction(
                        label: text('调试工具'),
                        onTap: openDebug,
                        onHold: () {
                          setState(() => debugVisible = false);
                          toast('长按隐藏，摇动手机恢复');
                        },
                        child: Material(
                          key: const ValueKey('floating-debug'),
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          shape: const CircleBorder(),
                          child: Padding(
                            padding: EdgeInsets.all(scale.radius(5)),
                            child: const Image(
                              image: AppImages.debugPanelButton,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _FloatingAction extends StatelessWidget {
  const _FloatingAction({
    required this.label,
    required this.child,
    required this.onTap,
    required this.onHold,
    this.onRelease,
  });
  final String label;
  final Widget child;
  final VoidCallback onTap;
  final VoidCallback onHold;
  final VoidCallback? onRelease;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    button: true,
    onTap: onTap,
    onLongPress: onHold,
    child: Tooltip(
      message: label,
      triggerMode: TooltipTriggerMode.manual,
      child: RawGestureDetector(
        gestures: {
          TapGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                TapGestureRecognizer.new,
                (recognizer) => recognizer.onTap = onTap,
              ),
          LongPressGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
                () => LongPressGestureRecognizer(
                  duration: const Duration(
                    milliseconds: 800,
                  ),
                ),
                (recognizer) {
                  recognizer.onLongPressStart = (_) => onHold();
                  recognizer.onLongPressEnd = (_) => onRelease?.call();
                  recognizer.onLongPressCancel = onRelease;
                },
              ),
        },
        child: child,
      ),
    ),
  );
}

class _Dockable extends StatefulWidget {
  const _Dockable({
    super.key,
    required this.area,
    required this.size,
    required this.initial,
    required this.child,
    this.visible = true,
    this.keepDockedOnResize = false,
    this.longPressToDrag = false,
    this.onHoldWithoutDrag,
    this.onTap,
  });
  final Rect area;
  final Size size;
  final Offset initial;
  final Widget child;
  final bool visible;
  final bool keepDockedOnResize;
  final bool longPressToDrag;
  final VoidCallback? onHoldWithoutDrag;
  final VoidCallback? onTap;

  @override
  State<_Dockable> createState() => _DockableState();
}

class _DockableState extends State<_Dockable> {
  Offset? position;
  bool? dockedToRight;
  bool? dockedToBottom;
  Offset? holdOrigin;
  bool dragged = false;

  @override
  void didUpdateWidget(_Dockable oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previous = position;
    if (!widget.keepDockedOnResize || previous == null) return;
    var next = previous;
    final oldRight = math.max(
      oldWidget.area.left,
      oldWidget.area.right - oldWidget.size.width,
    );
    final oldBottom = math.max(
      oldWidget.area.top,
      oldWidget.area.bottom - oldWidget.size.height,
    );
    final rightDock =
        dockedToRight ??
        ((previous.dx - oldWidget.area.left).abs() < .01
            ? false
            : (previous.dx - oldRight).abs() < .01
            ? true
            : null);
    final bottomDock =
        dockedToBottom ??
        ((previous.dy - oldWidget.area.top).abs() < .01
            ? false
            : (previous.dy - oldBottom).abs() < .01
            ? true
            : null);
    if (rightDock == true) {
      next = Offset(
        widget.area.right - widget.size.width,
        next.dy,
      );
    } else if (rightDock == false) {
      next = Offset(
        widget.area.left,
        next.dy,
      );
    }
    if (bottomDock == true) {
      next = Offset(
        next.dx,
        widget.area.bottom - widget.size.height,
      );
    } else if (bottomDock == false) {
      next = Offset(
        next.dx,
        widget.area.top,
      );
    }
    position = confine(next);
  }

  Offset confine(Offset point) => Offset(
    point.dx.clamp(
      widget.area.left,
      math.max(
        widget.area.left,
        widget.area.right - widget.size.width,
      ),
    ),
    point.dy.clamp(
      widget.area.top,
      math.max(
        widget.area.top,
        widget.area.bottom - widget.size.height,
      ),
    ),
  );

  void dock() {
    final point = confine(position ?? widget.initial);
    final right = math.max(
      widget.area.left,
      widget.area.right - widget.size.width,
    );
    final bottom = math.max(
      widget.area.top,
      widget.area.bottom - widget.size.height,
    );
    final edges = [
      Offset(
        widget.area.left,
        point.dy,
      ),
      Offset(right, point.dy),
      Offset(
        point.dx,
        widget.area.top,
      ),
      Offset(point.dx, bottom),
    ]..sort((a, b) => (a - point).distance.compareTo((b - point).distance));
    setState(() {
      position = edges.first;
      dockedToRight = (position!.dx - right).abs() < .01
          ? true
          : (position!.dx - widget.area.left).abs() < .01
          ? false
          : null;
      dockedToBottom = (position!.dy - bottom).abs() < .01
          ? true
          : (position!.dy - widget.area.top).abs() < .01
          ? false
          : null;
    });
    unawaited(HapticFeedback.lightImpact());
  }

  void moveHold(LongPressMoveUpdateDetails details) {
    final origin = holdOrigin;
    if (origin == null) return;
    // 忽略长按时的轻微抖动。一旦开始拖动，即使回到原点也不再触发隐藏。
    final delta = details.offsetFromOrigin;
    final slop = MediaQuery.gestureSettingsOf(context).touchSlop ?? kTouchSlop;
    if (!dragged && delta.distance <= slop) return;
    setState(() {
      dragged = true;
      dockedToRight = null;
      dockedToBottom = null;
      position = confine(origin + delta);
    });
  }

  void finishHold({bool cancelled = false}) {
    if (holdOrigin == null) return;
    holdOrigin = null;
    if (dragged) {
      dock();
    } else if (!cancelled) {
      widget.onHoldWithoutDrag?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final point = confine(position ?? widget.initial);
    return Positioned(
      left: point.dx,
      top: point.dy,
      width: widget.size.width,
      height: widget.size.height,
      child: Visibility(
        visible: widget.visible,
        maintainState: true,
        child: GestureDetector(
          onTap: widget.onTap,
          onLongPressStart: widget.longPressToDrag
              ? (_) {
                  holdOrigin = point;
                  dragged = false;
                  unawaited(HapticFeedback.lightImpact());
                }
              : null,
          onLongPressMoveUpdate: widget.longPressToDrag ? moveHold : null,
          onLongPressEnd: widget.longPressToDrag ? (_) => finishHold() : null,
          onLongPressCancel: widget.longPressToDrag
              ? () => finishHold(cancelled: true)
              : null,
          onPanUpdate: widget.longPressToDrag
              ? null
              : (details) => setState(() {
                  dockedToRight = null;
                  dockedToBottom = null;
                  position = confine(
                    (position ?? widget.initial) + details.delta,
                  );
                }),
          onPanEnd: widget.longPressToDrag ? null : (_) => dock(),
          onPanCancel: widget.longPressToDrag ? null : dock,
          child: widget.child,
        ),
      ),
    );
  }
}
