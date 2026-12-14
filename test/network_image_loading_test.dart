import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@媒体与设备/Demo@原生图片淡入加载/FadeInImageDemo(系统原生).dart';
import 'package:transparent_image/transparent_image.dart';

// 作用：验证网络图片的首帧占位和请求失败后的随包图片回退。

void main() {
  testWidgets(
    '公共网络图首帧前透明占位，解码后移除',
    (tester) async {
      const url = 'https://example.invalid/ready.png';
      final frame = _holdNetworkImage(url);
      final image = await tester.runAsync(
        () => createTestImage(
          width: 8,
          height: 6,
          cache: false,
        ),
      );

      await tester.pumpWidget(
        _host(
          legacyNetworkImage(
            url,
            width: 56,
            height: 40,
          ),
        ),
      );
      expect(_placeholder, findsOneWidget);
      expect(
        tester.getSize(_placeholder),
        const Size(56, 40),
      );

      frame.complete(
        ImageInfo(
          image: image!,
        ),
      );
      await tester.idle();
      await tester.pump();

      expect(_placeholder, findsNothing);
      expect(
        tester.widget<RawImage>(find.byType(RawImage)).image?.width,
        8,
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    '网络图失败后使用原有随包回退',
    (tester) async {
      const url = 'https://example.invalid/error.png';
      final frame = _holdNetworkImage(url);
      await tester.pumpWidget(
        _host(
          legacyNetworkImage(
            url,
            width: 56,
            height: 40,
          ),
        ),
      );
      expect(_placeholder, findsOneWidget);

      frame.completeError(StateError('image request failed'));
      await tester.idle();
      await tester.pump();

      expect(_placeholder, findsNothing);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image == const AssetImage('assets/Images/flower.png'),
        ),
        findsOneWidget,
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );

  testWidgets(
    '淡入教学入口使用透明内存占位',
    (tester) async {
      await tester.pumpWidget(_host(const FadeInImageDemo()));
      final fade = tester.widget<FadeInImage>(find.byType(FadeInImage));
      expect(
        fade.placeholder,
        MemoryImage(kTransparentImage),
      );
      expect(
        fade.image,
        isA<NetworkImage>(),
      );
      expect(
        fade.fadeInDuration,
        const Duration(
          milliseconds: 500,
        ),
      );
    },
  );
}

final _placeholder = find.byWidgetPredicate(
  (widget) => widget is Image && widget.image == MemoryImage(kTransparentImage),
);

Completer<ImageInfo> _holdNetworkImage(String url) {
  final image = Completer<ImageInfo>();
  final cache = PaintingBinding.instance.imageCache;
  final key = NetworkImage(url);
  cache.putIfAbsent(
    key,
    () => OneFrameImageStreamCompleter(image.future),
  );
  addTearDown(() => cache.evict(key));
  return image;
}

Widget _host(Widget image) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(
    child: image,
  ),
);
