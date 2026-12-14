import 'dart:async';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：选择文字并触发复制，观察文字旁的气泡提示。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@复制文字气泡提示/JobsCopyTips.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '复制文字气泡提示',
);

const demoDescription = '选择文字并触发复制，观察文字旁的气泡提示。';

// 公共测试器路径

// 箭头不好看
// dependencies:
//   flutter:
//     sdk: flutter
//   clipboard:
//   fluttertoast:

// 点击一个复制按钮以后，复制输入框的内容到剪切板，
// 并且在点击复制按钮的任意方向（方向我可以自定义，默认上方），出现一个气泡，
// 气泡内容为复制成功，2秒后气泡自动消失

void legacyOriginalMain() =>
    legacyCaptureApp(const JobsMaterialRunner(CopyToClipboardWidget()));

class CopyToClipboardWidget extends StatefulWidget {
  const CopyToClipboardWidget({super.key});

  @override
  State<CopyToClipboardWidget> createState() => _CopyToClipboardWidgetState();
}

class _CopyToClipboardWidgetState extends State<CopyToClipboardWidget> {
  // 控制器保存输入框文本和选区。把它交给 controller，离页时调用 dispose。
  final TextEditingController _controller = TextEditingController();
  final GlobalKey _downButton = GlobalKey();
  final GlobalKey _upButton = GlobalKey();
  OverlayEntry? _overlayEntry;
  Timer? _overlayTimer;
  int _copyRevision = 0;

  void _hideOverlay() {
    _overlayTimer?.cancel();
    _overlayTimer = null;
    _overlayEntry?.remove();
    _overlayEntry?.dispose();
    _overlayEntry = null;
  }

  @override
  void dispose() {
    _hideOverlay();
    _controller.dispose();
    super.dispose();
  }

  void _showOverlay(
    BuildContext context,
    Offset offset,
    ArrowDirection direction,
  ) {
    _hideOverlay();
    _overlayEntry = _createOverlayEntry(context, offset, direction);
    Overlay.of(context).insert(_overlayEntry!);
    _overlayTimer = Timer(
      const Duration(
        seconds: 2,
      ),
      _hideOverlay,
    );
  }

  OverlayEntry _createOverlayEntry(
    BuildContext context,
    Offset offset,
    ArrowDirection direction,
  ) {
    final demoScale = JobsDemoScale.of(context);
    return OverlayEntry(
      builder: (context) {
        final colors = Theme.of(context).colorScheme;
        return Positioned(
          top: direction == ArrowDirection.down
              ? offset.dy + demoScale.height(30)
              : offset.dy - demoScale.height(60),
          left: offset.dx - demoScale.width(20),
          child: Material(
            color: Colors.transparent,
            // CustomPaint 把画布和可用尺寸交给画笔。painter 在子组件下绘制，foregroundPainter 在上方绘制。
            child: CustomPaint(
              painter: BubblePainter(
                direction,
                scale: demoScale,
                color: colors.inverseSurface,
              ),
              child: Container(
                margin: EdgeInsets.all(demoScale.radius(10)),
                padding: EdgeInsets.symmetric(
                  horizontal: demoScale.width(10),
                  vertical: demoScale.height(5),
                ),
                decoration: DemoDecorations.rounded(
                  color: colors.inverseSurface,
                  radius: demoScale.radius(5),
                ),
                child: LegacyText(
                  '复制成功',
                  style: AppTextStyles.text(
                    color: colors.onInverseSurface,
                    fontSize: demoScale.font(14),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _copyToClipboard(GlobalKey key, ArrowDirection direction) async {
    final request = ++_copyRevision;
    try {
      await Clipboard.setData(
        ClipboardData(
          text: _controller.text,
        ),
      );
    } on PlatformException {
      if (!mounted || request != _copyRevision) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: LegacyText('复制失败'),
        ),
      );
      return;
    }
    if (!mounted || request != _copyRevision) return;
    final renderBox = key.currentContext?.findRenderObject();
    if (renderBox is RenderBox && renderBox.attached) {
      _showOverlay(
        context,
        renderBox.localToGlobal(Offset.zero),
        direction,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);

    return Padding(
      padding: EdgeInsets.all(demoScale.radius(16.0)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          TextField(
            controller: _controller,
            style: AppTextStyles.sized(
              fontSize: demoScale.font(16),
            ),
            decoration: legacyInputDecoration(
              context,
              InputDecoration(
                border: OutlineInputBorder(),
                labelText: '输入内容',
              ),
            ),
          ),
          SizedBox(
            height: demoScale.height(20),
          ),
          ElevatedButton(
            key: _downButton,
            onPressed: () => _copyToClipboard(_downButton, ArrowDirection.down),
            child: LegacyText(
              '复制 (箭头向下)',
              style: AppTextStyles.sized(
                fontSize: demoScale.font(14),
              ),
            ),
          ),
          SizedBox(
            height: demoScale.height(10),
          ),
          ElevatedButton(
            key: _upButton,
            onPressed: () => _copyToClipboard(_upButton, ArrowDirection.up),
            child: LegacyText(
              '复制 (箭头向上)',
              style: AppTextStyles.sized(
                fontSize: demoScale.font(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum ArrowDirection { up, down }

class BubblePainter extends CustomPainter {
  final ArrowDirection direction;

  BubblePainter(
    this.direction, {
    JobsDemoScale? scale,
    this.color = const Color(0xB3000000),
  }) : scale = scale ?? JobsDemoScale.current;
  final JobsDemoScale scale;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final step = scale.radius(10);
    final path = Path();
    if (direction == ArrowDirection.down) {
      path.moveTo(
        step * 2,
        0,
      );
      path.lineTo(step, step);
      path.lineTo(
        step * 3,
        step,
      );
      path.lineTo(
        step * 3,
        step * 4,
      );
      path.lineTo(
        size.width - step,
        step * 4,
      );
      path.lineTo(
        size.width - step,
        step,
      );
      path.lineTo(size.width, step);
      path.lineTo(
        size.width - step * 2,
        0,
      );
    } else {
      path.moveTo(
        step * 2,
        step * 4,
      );
      path.lineTo(
        step,
        step * 3,
      );
      path.lineTo(
        step * 3,
        step * 3,
      );
      path.lineTo(
        step * 3,
        0,
      );
      path.lineTo(
        size.width - step,
        0,
      );
      path.lineTo(
        size.width - step,
        step * 3,
      );
      path.lineTo(
        size.width,
        step * 3,
      );
      path.lineTo(
        size.width - step * 2,
        step * 4,
      );
    }
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(BubblePainter oldDelegate) =>
      direction != oldDelegate.direction ||
      color != oldDelegate.color ||
      scale.factor != oldDelegate.scale.factor;
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'JobsCopyTips',
);
