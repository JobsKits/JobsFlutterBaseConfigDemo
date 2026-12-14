import 'package:jobs_flutter_base_config/commons/index.dart'
    show AppImages, AppSounds;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@调试输出与工具函数/JobsCommonUtil.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：启动轮盘，观察 Canvas 绘制、旋转和奖项选择。
// 独立运行：flutter run -t "lib/pages/demos/Section@JobsSwiftTimer系列衍生产品/Demo@原生画布抽奖轮盘/LuckyWheelPage.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '原生画布抽奖轮盘',
);

const demoDescription = '启动轮盘，观察 Canvas 绘制、旋转和奖项选择。';

// 🎯 Flutter 抽奖轮盘完整封装组件
// 功能：
// - 自定义奖项、图标、概率
// - 动画音效、晃动、闪光、放大动效
// - 网络图片缓存
// - 📈 中奖记录展示

// 纯原生 Flutter 实现抽奖轮盘（推荐，灵活可控）
// 🔧 效果原理
// 用 CustomPaint 或者直接用 Stack 构建转盘 UI；
// 用 Transform.rotate 来旋转整个转盘；
// 用 AnimationController 控制转盘旋转角度；
// 动画结束后计算当前停在哪一项，回调告诉你抽到了哪一项。

void legacyOriginalMain() => legacyCaptureApp(
  JobsMaterialRunner(
    LuckyWheelWidget(
      rewards: [
        RewardItem(
          '一等奖',
          0.05,
          icon: AppImages.flower,
        ),
        RewardItem(
          '二等奖',
          0.1,
          imageUrl: 'https://img.icons8.com/emoji/48/000000/smiling-face.png',
        ),
        RewardItem('三等奖', 0.15),
        RewardItem('谢谢参与', 0.4),
        RewardItem('四等奖', 0.2),
        RewardItem('五等奖', 0.1),
      ],
    ),
    title: '通用转盘 ⬆️ 支持任意指针方向@Flutter原生',
  ),
);

class RewardItem {
  final String label;
  final double probability;
  final ImageProvider? icon;
  final String? imageUrl;
  ui.Image? resolvedIcon; // 加载后缓存

  RewardItem(
    this.label,
    this.probability, {
    this.icon,
    this.imageUrl,
  });
}

class LuckyWheelWidget extends StatefulWidget {
  final List<RewardItem> rewards;
  final double size;
  final void Function(String label)? onResult;

  const LuckyWheelWidget({
    super.key,
    required this.rewards,
    this.size = 320,
    this.onResult,
  });

  @override
  State<LuckyWheelWidget> createState() => _LuckyWheelWidgetState();
}

class _LuckyWheelWidgetState extends State<LuckyWheelWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  final AudioPlayer _audioPlayer = AudioPlayer();
  double _angle = 0;
  final List<String> _history = []; // 🎯 中奖记录
  bool _spinning = false;

  int get _numItems => widget.rewards.length;

  @override
  void initState() {
    super.initState();
    // 动画控制器推进动画进度。vsync 让它跟随页面帧，离页时应调用 dispose。
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(
        seconds: 5,
      ),
    )..addListener(() => setState(() => _angle = _animation.value));
    _resolveAllIcons();
  }

  Future<void> _resolveAllIcons() async {
    for (final reward in widget.rewards) {
      if (reward.icon != null) {
        final completer = Completer<ui.Image?>();
        final stream = reward.icon!.resolve(const ImageConfiguration());
        late final ImageStreamListener listener;
        listener = ImageStreamListener(
          (imageInfo, _) {
            completer.complete(imageInfo.image);
            stream.removeListener(listener);
          },
          onError: (_, _) {
            completer.complete(null);
            stream.removeListener(listener);
          },
        );
        stream.addListener(listener);
        reward.resolvedIcon = await completer.future;
      }
    }
    if (mounted) setState(() {});
  }

  Future<void> _startLottery() async {
    if (_spinning || _numItems == 0) return;
    setState(() => _spinning = true);
    const turn = 2 * pi;
    final sectionAngle = turn / _numItems;
    final targetIndex = _pickRewardByProbability();
    // 落在中奖扇区中心，让最终绘制和概率抽样用同一个奖项。
    final targetAngle = -pi / 2 - sectionAngle * (targetIndex + 0.5);
    final remaining = (targetAngle - _angle) % turn;

    _animation =
        Tween<double>(
          begin: _angle,
          end: _angle + 6 * turn + remaining,
        ).animate(
          _controller.drive(
            CurveTween(
              curve: Curves.easeOutCubic,
            ),
          ),
        );
    unawaited(_startSound());
    try {
      await _controller
          .forward(
            from: 0,
          )
          .orCancel;
      if (!mounted) return;
      unawaited(_stopSound());

      // ✅ 计算中奖索引
      final resultIndex = LuckyUtils.getIndexFromAngle(
        angle: _angle,
        count: _numItems,
      );
      final result = widget.rewards[resultIndex].label;

      // 🧪 打印调试信息
      JobsPrint('🧭 当前旋转角度（弧度）: ${_angle.toStringAsFixed(4)}');
      JobsPrint('📐 扇区数: $_numItems');
      JobsPrint('🎯 命中扇区索引: $resultIndex');
      JobsPrint('🏆 抽中的奖项: $result');

      // ✅ 更新中奖记录 + 弹窗
      setState(() {
        _spinning = false;
        _history.insert(0, result);
      });
      widget.onResult?.call(result);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const LegacyText('🎯 抽奖结果'),
          content: LegacyText('你抽中了：$result'),
          actions: [
            TextButton(
              // pop 关闭当前路由。需要向上一页回传时，可把结果作为参数传入。
              onPressed: () => Navigator.pop(context),
              child: const LegacyText('确定'),
            ),
          ],
        ),
      );
    } on TickerCanceled {
      // 页面关闭时动画和音频播放器由 dispose 一并结束。
    }
  }

  Future<void> _startSound() async {
    try {
      await _audioPlayer.play(AppSounds.spin);
    } catch (error) {
      debugPrint('Lucky wheel sound: $error');
    }
  }

  Future<void> _stopSound() async {
    try {
      await _audioPlayer.stop();
    } catch (error) {
      debugPrint('Lucky wheel sound: $error');
    }
  }

  int _pickRewardByProbability() {
    final total = widget.rewards.fold<double>(
      0,
      (sum, r) => sum + r.probability,
    );
    final rand = Random().nextDouble() * total;
    double acc = 0;
    for (int i = 0; i < widget.rewards.length; i++) {
      acc += widget.rewards[i].probability;
      if (rand <= acc) return i;
    }
    return widget.rewards.length - 1;
  }

  @override
  void dispose() {
    _controller.dispose();
    unawaited(
      _audioPlayer.dispose().catchError((Object error) {
        debugPrint('Lucky wheel sound: $error');
      }),
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final wheelSize = demoScale.radius(widget.size);
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Transform.rotate(
              angle: _angle,
              child: CustomPaint(
                size: Size.square(wheelSize),
                painter: WheelPainter(
                  widget.rewards,
                  colors: colors,
                  scale: demoScale,
                  textScaler: MediaQuery.textScalerOf(context),
                ),
              ),
            ),
            const AnimatedPointer(),
          ],
        ),
        SizedBox(
          height: demoScale.height(20),
        ),
        ElevatedButton(
          onPressed: _spinning || _numItems == 0 ? null : _startLottery,
          child: LegacyText(
            '开始抽奖',
            style: AppTextStyles.sized(
              fontSize: demoScale.font(16),
            ),
          ),
        ),
        SizedBox(
          height: demoScale.height(10),
        ),
        LegacyText(
          '📈 中奖记录',
          style: AppTextStyles.text(
            fontSize: demoScale.font(16),
            fontWeight: FontWeight.bold,
          ),
        ),
        ..._history.take(5).map((e) => LegacyText('🎁 $e')),
      ],
    );
  }
}

class AnimatedPointer extends StatefulWidget {
  const AnimatedPointer({super.key});

  @override
  State<AnimatedPointer> createState() => _AnimatedPointerState();
}

class _AnimatedPointerState extends State<AnimatedPointer>
    with TickerProviderStateMixin {
  late AnimationController _breathCtrl;
  late AnimationController _flashCtrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _breathCtrl =
        AnimationController(
          vsync: this,
          duration: const Duration(
            seconds: 2,
          ),
        )..repeat(
          reverse: true,
        );
    _flashCtrl =
        AnimationController(
          vsync: this,
          duration: const Duration(
            milliseconds: 500,
          ),
        )..repeat(
          reverse: true,
        );

    _scaleAnim =
        Tween(
          begin: 1.0,
          end: 1.2,
        ).animate(
          CurvedAnimation(
            parent: _breathCtrl,
            curve: Curves.easeInOut,
          ),
        );
    _opacityAnim = Tween(
      begin: 0.5,
      end: 1.0,
    ).animate(_flashCtrl);
  }

  @override
  void dispose() {
    _breathCtrl.dispose();
    _flashCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return FadeTransition(
      opacity: _opacityAnim,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Transform.rotate(
          angle: 0,
          child: SizedBox(
            // ⚠️ 用 SizedBox 包裹 CustomPaint 以解决 Impeller 透明度继承问题
            width: demoScale.width(20),
            height: demoScale.height(30),
            child: CustomPaint(
              painter: TrianglePointerPainter(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TrianglePointerPainter extends CustomPainter {
  TrianglePointerPainter({this.color = Colors.red});

  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.translate(
      size.width / 2,
      0,
    );

    final Path path = Path()
      ..moveTo(0, 0)
      ..lineTo(
        -size.width / 2,
        size.height,
      )
      ..lineTo(
        size.width / 2,
        size.height,
      )
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(TrianglePointerPainter oldDelegate) =>
      color != oldDelegate.color;
}

class WheelPainter extends CustomPainter {
  WheelPainter(
    this.rewards, {
    this.colors,
    JobsDemoScale? scale,
    this.textScaler = TextScaler.noScaling,
  }) : scale = scale ?? JobsDemoScale.current;

  final List<RewardItem> rewards;
  final ColorScheme? colors;
  final JobsDemoScale scale;
  final TextScaler textScaler;

  @override
  void paint(Canvas canvas, Size size) {
    if (rewards.isEmpty) return;
    final radius = size.width / 2;
    final center = Offset(radius, radius);
    final angle = 2 * pi / rewards.length;
    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < rewards.length; i++) {
      final reward = rewards[i];
      final even = i.isEven;
      paint.color = even
          ? colors?.primaryContainer ?? Colors.orangeAccent
          : colors?.tertiaryContainer ?? Colors.amber;

      canvas.drawArc(
        Rect.fromCircle(
          center: center,
          radius: radius,
        ),
        i * angle,
        angle,
        true,
        paint,
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: reward.label,
          style: AppTextStyles.text(
            fontSize: scale.font(14),
            color:
                (even
                    ? colors?.onPrimaryContainer
                    : colors?.onTertiaryContainer) ??
                Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
      )..layout();

      final theta = angle * (i + 0.5);
      final offset = Offset(
        center.dx + radius * 0.6 * cos(theta) - textPainter.width / 2,
        center.dy + radius * 0.6 * sin(theta) - textPainter.height / 2,
      );
      textPainter.paint(canvas, offset);

      // 🎯 绘制图标
      if (reward.resolvedIcon != null) {
        final iconSize = scale.radius(30);
        final imgOffset = Offset(
          center.dx + radius * 0.35 * cos(theta) - iconSize / 2,
          center.dy + radius * 0.35 * sin(theta) - iconSize / 2,
        );

        paintImage(
          canvas: canvas,
          rect: Rect.fromLTWH(
            imgOffset.dx,
            imgOffset.dy,
            iconSize,
            iconSize,
          ),
          image: reward.resolvedIcon!,
          fit: BoxFit.contain,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// 🎯 根据最终旋转角度，计算转盘中奖的索引
/// - [angle]：最终的转盘旋转角度（弧度）
/// - [count]：扇区总数
/// - [pointerAngle]：指针方向，默认指向上方（-π/2）
/// 返回：中奖扇区的 index（从 0 开始）
class LuckyUtils {
  static int getIndexFromAngle({
    required double angle,
    required int count,
    double pointerAngle = -pi / 2,
  }) {
    final double sectionAngle = 2 * pi / count;
    final double relative = (pointerAngle - angle + 2 * pi) % (2 * pi);
    return (relative / sectionAngle).floor() % count;
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'LuckyWheelPage',
);
