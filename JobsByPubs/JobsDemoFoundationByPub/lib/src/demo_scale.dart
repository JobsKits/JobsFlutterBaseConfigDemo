import 'dart:ui' show FlutterView, PlatformDispatcher;
import 'package:flutter/widgets.dart';

// 作用：按 Flutter 视图尺寸换算 Demo 使用的布局和文字比例。

/// The demos use a 393-logical-pixel portrait baseline. A single factor keeps
/// shapes proportional in landscape and limits growth in desktop windows.
class JobsDemoScale {
  const JobsDemoScale._(this.factor);

  factory JobsDemoScale.fromSize(Size size) {
    final shortestSide = size.shortestSide;
    if (!shortestSide.isFinite || shortestSide <= 0) {
      return const JobsDemoScale._(1);
    }
    return JobsDemoScale._((shortestSide / 393).clamp(0.8, 1.12));
  }

  static JobsDemoScale of(BuildContext context) {
    // MediaQuery.maybeSizeOf 从当前组件上方读取逻辑尺寸。窗口尺寸变化时，
    // 依赖这个值的界面会重建。还没提供 MediaQuery 时，从 View 读取尺寸。
    final size = MediaQuery.maybeSizeOf(context);
    if (size != null) return JobsDemoScale.fromSize(size);
    return _fromView(View.maybeOf(context));
  }

  /// Fallback for painters and callbacks that cannot read an inherited widget.
  static JobsDemoScale get current =>
      _fromView(PlatformDispatcher.instance.implicitView);

  static JobsDemoScale _fromView(FlutterView? view) {
    if (view == null) return const JobsDemoScale._(1);
    // physicalSize 使用屏幕物理像素。除以设备像素比例可得到 Flutter
    // 布局使用的逻辑像素，高分辨率屏幕也能沿用同一比例尺。
    return JobsDemoScale.fromSize(view.physicalSize / view.devicePixelRatio);
  }

  final double factor;

  double width(num value) => value * factor;
  double height(num value) => value * factor;
  double radius(num value) => value * factor;

  // Text still receives Flutter's accessibility text scaling at layout time.
  double font(num value) => value * factor;
}

extension JobsDemoScaledNumber on num {
  double get dw => JobsDemoScale.current.width(this);
  double get dh => JobsDemoScale.current.height(this);
  double get dr => JobsDemoScale.current.radius(this);
  double get dsp => JobsDemoScale.current.font(this);
}
