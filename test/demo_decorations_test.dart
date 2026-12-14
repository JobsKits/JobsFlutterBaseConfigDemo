import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:material_ui/material_ui.dart' show Colors;

// 作用：核对共用 Demo 装饰保留原图层、配色和按视口缩放的尺寸。

void main() {
  test('共用弹层与教学描边使用当前视口比例', () {
    for (final size in [const Size(320, 650), const Size(480, 750)]) {
      final scale = JobsDemoScale.fromSize(size);
      final popup = DemoDecorations.popupSurface(
        color: Colors.white,
        scale: scale,
      );
      expect(popup.color, Colors.white);
      expect(popup.borderRadius, BorderRadius.circular(scale.radius(16)));
      expect(popup.boxShadow!.single.color, Colors.black26);
      expect(popup.boxShadow!.single.blurRadius, scale.radius(16));
      expect(popup.boxShadow!.single.offset, Offset(0, scale.height(8)));

      final guide = DemoDecorations.layoutGuide(scale);
      expect(
        guide.border,
        Border.all(
          color: Colors.blueAccent,
          width: scale.width(1),
        ),
      );
      expect(guide.borderRadius, BorderRadius.circular(scale.radius(8)));
    }
  });

  test('图片、圆形和二维码背景保留原绘制类型', () {
    const image = AssetImage('assets/Images/jobs-home-icon.png');
    final frame = DemoDecorations.coverImage(
      image: image,
      radius: 10,
    );
    expect(frame.image!.image, same(image));
    expect(frame.image!.fit, BoxFit.cover);
    expect(frame.borderRadius, BorderRadius.circular(10));

    final circle = DemoDecorations.circle(
      color: Colors.red,
      stroke: Colors.black,
      width: 3,
    );
    expect(circle.shape, BoxShape.circle);
    expect(circle.color, Colors.red);
    expect(
      circle.border,
      Border.all(
        color: Colors.black,
        width: 3,
      ),
    );

    expect(DemoDecorations.whiteCodeSurface.color, Colors.white);
    expect(DemoDecorations.whiteCodeSurface.runtimeType, BoxDecoration);
  });
}
