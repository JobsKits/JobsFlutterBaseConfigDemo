import 'package:flutter/widgets.dart';
import 'package:transparent_image/transparent_image.dart';

// 作用：为图片加载过程提供占位框并在图片就绪时显示内容。

/// 保留加载控件的尺寸和语义，在图像区域铺一层透明占位。
Widget jobsImagePlaceholder(Widget child) => Stack(
  fit: StackFit.passthrough,
  children: [
    Positioned.fill(
      child: IgnorePointer(
        child: Image.memory(
          kTransparentImage,
          fit: BoxFit.fill,
          excludeFromSemantics: true,
        ),
      ),
    ),
    child,
  ],
);

Widget jobsImageFrameBuilder(
  BuildContext context,
  Widget child,
  int? frame,
  bool wasSynchronouslyLoaded,
) => frame == null && !wasSynchronouslyLoaded
    ? jobsImagePlaceholder(child)
    : child;
