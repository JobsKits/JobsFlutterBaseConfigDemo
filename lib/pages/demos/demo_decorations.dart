import 'package:flutter/painting.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:material_ui/material_ui.dart' show Colors;

// 作用：统一构建演示页面的容器装饰。

/// 集中描述演示页面的装饰，页面负责传入主题颜色、状态和缩放值。
abstract final class DemoDecorations {
  static const whiteCodeSurface = BoxDecoration(
    color: Colors.white,
  );

  static BoxDecoration solid(Color color) => BoxDecoration(
    color: color,
  );

  static BoxDecoration rounded({
    required Color color,
    required double radius,
  }) => BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
  );

  static BoxDecoration withCorners({
    required Color color,
    required BorderRadiusGeometry corners,
  }) => BoxDecoration(
    color: color,
    borderRadius: corners,
  );

  static BoxDecoration outline({
    required Color stroke,
    double? width,
    Color? color,
    double? radius,
    BorderRadiusGeometry? corners,
  }) => BoxDecoration(
    color: color,
    border: Border.all(
      color: stroke,
      width: width ?? JobsDemoScale.current.width(1),
    ),
    borderRadius:
        corners ?? (radius == null ? null : BorderRadius.circular(radius)),
  );

  static BoxDecoration circle({
    required Color color,
    Color? stroke,
    double? width,
  }) => BoxDecoration(
    color: color,
    shape: BoxShape.circle,
    border: stroke == null
        ? null
        : Border.all(
            color: stroke,
            width: width ?? JobsDemoScale.current.width(1),
          ),
  );

  static BoxDecoration bottomEdge({
    Color? color,
    required Color stroke,
    double? width,
  }) => BoxDecoration(
    color: color,
    border: Border(
      bottom: BorderSide(
        color: stroke,
        width: width ?? JobsDemoScale.current.width(1),
      ),
    ),
  );

  static BoxDecoration leftEdge({
    required Color color,
    required Color stroke,
    required double width,
  }) => BoxDecoration(
    color: color,
    border: Border(
      left: BorderSide(
        color: stroke,
        width: width,
      ),
    ),
  );

  static BoxDecoration gridCell({
    required Color stroke,
    required double width,
  }) {
    final edge = BorderSide(
      color: stroke,
      width: width,
    );
    return BoxDecoration(
      border: Border(
        right: edge,
        bottom: edge,
      ),
    );
  }

  static BoxDecoration coverImage({
    required ImageProvider<Object> image,
    required double radius,
  }) => BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    image: DecorationImage(
      image: image,
      fit: BoxFit.cover,
    ),
  );

  static BoxDecoration elevated({
    required Color color,
    required double radius,
    required double blurRadius,
    required Offset offset,
  }) => BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [
      BoxShadow(
        color: Colors.black26,
        blurRadius: blurRadius,
        offset: offset,
      ),
    ],
  );

  static BoxDecoration popupSurface({
    required Color color,
    required JobsDemoScale scale,
  }) => elevated(
    color: color,
    radius: scale.radius(16),
    blurRadius: scale.radius(16),
    offset: Offset(
      0,
      scale.height(8),
    ),
  );

  static BoxDecoration framedText({
    required Color stroke,
    required JobsDemoScale scale,
  }) => BoxDecoration(
    color: Colors.white,
    border: Border.all(
      color: stroke,
      width: scale.width(3.0),
    ),
    borderRadius: BorderRadius.circular(scale.radius(15.0)),
    // 支持多个阴影重叠叠加。
    boxShadow: [_sampleShadow(scale)],
  );

  static BoxDecoration gradientExample(JobsDemoScale scale) => BoxDecoration(
    color: Colors.blue, // 背景颜色
    border: Border.all(
      color: Colors.black,
      width: scale.width(3),
    ), // 边框
    borderRadius: BorderRadius.circular(scale.radius(12)), // 圆角
    boxShadow: [_sampleShadow(scale)],
    gradient: const LinearGradient(
      colors: [Colors.blue, Colors.purple],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ), // 渐变背景
  );

  static BoxDecoration layoutGuide(JobsDemoScale scale) => outline(
    stroke: Colors.blueAccent,
    width: scale.width(1),
    radius: scale.radius(8.0),
  );

  static BoxDecoration networkError(JobsDemoScale scale) => outline(
    color: Colors.red.withValues(
      alpha: 0.08,
    ),
    stroke: Colors.red.withValues(
      alpha: 0.25,
    ),
    width: scale.width(1),
    radius: scale.radius(12),
  );

  static BoxDecoration postPreviewOutline(double radius) => outline(
    stroke: Colors.black12,
    radius: radius,
  );

  static BoxShadow _sampleShadow(JobsDemoScale scale) => BoxShadow(
    color: Colors.grey.withValues(
      alpha: 0.5,
    ),
    spreadRadius: scale.radius(5),
    blurRadius: scale.radius(7),
    offset: Offset(
      0,
      scale.height(3),
    ), // 阴影偏移量
  );
}
