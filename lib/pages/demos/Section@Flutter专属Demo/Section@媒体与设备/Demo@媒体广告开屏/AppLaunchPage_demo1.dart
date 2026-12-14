import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'dart:async';
import 'package:jobs_flutter_base_config/commons/demo.dart';
import 'package:jobs_runners/jobs_runners.dart'; // 公共测试器路径
import 'package:video_player/video_player.dart';
import 'package:url_launcher/url_launcher.dart';

// 作用：查看媒体开屏素材、触发动作及退出流程。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@媒体与设备/Demo@媒体广告开屏/AppLaunchPage_demo1.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  supportsWeb: false,
  supportedPlatforms: const [TargetPlatform.iOS, TargetPlatform.android],
  title: '媒体广告开屏',
);

const demoDescription = '查看媒体开屏素材、触发动作及退出流程。';

// 当前只读取本地资源作为App开屏页，后续可根据需求增加网络资源
// 视频资源位于项目跟目录下的：
// assets/Video/AppLaunchAssets/appLaunch_welcome.mp4
// 图片资源位于项目跟目录下的：
// assets/Images/AppLaunchAssets/appLaunch_welcome.gif
// assets/Images/AppLaunchAssets/appLaunch_welcome.png
// 视频资源Online地址：
// https://www.apple.com/105/media/us/iphone-x/2017/01df5b43-28e4-4848-bf20-490c34a926a7/films/feature/iphone-x-feature-tpl-cc-us-20170912_1280x720h.mp4
void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    LaunchScreen(),
    title: 'LaunchScreen',
  ),
);

class LaunchScreen extends StatefulWidget {
  const LaunchScreen({super.key});
  @override
  State<LaunchScreen> createState() => _LaunchScreenState();
}

class _LaunchScreenState extends State<LaunchScreen> {
  late VideoPlayerController _videoController;
  late Timer? _timer;
  int _countdown = 60; // 默认倒计时秒数
  final bool _showVideo = false; // 是否显示视频
  final bool _showImage = false; // 是否显示图片
  final bool _showGif = true; // 是否显示GIF
  @override
  void initState() {
    super.initState();
    // 初始化视频播放器
    _videoController =
        VideoPlayerController.asset(
            AppVideos.welcome.path,
          )
          ..initialize().then((_) {
            setState(() {});
            _videoController.play();
          });

    // 启动倒计时
    _startCountdown();
  }

  @override
  void dispose() {
    _videoController.dispose();
    if (_timer?.isActive ?? false) {
      _timer!.cancel();
    }
    super.dispose();
  }

  void _startCountdown() {
    _timer = Timer.periodic(
      const Duration(
        seconds: 1,
      ),
      (timer) {
        setState(() {
          if (_countdown > 1) {
            _countdown--;
          } else {
            _navigateToHome();
          }
        });
      },
    );
  }

  void _navigateToHome() {
    if (_timer?.isActive ?? false) {
      _timer!.cancel();
    }

    // 路由替换会从返回栈移除当前页。目标页返回时会打开栈中更早的页面。
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const HomePage(),
      ),
    );
  }

  void _launchURL(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      body: Stack(
        children: [
          if (_showVideo)
            Positioned.fill(
              child: _videoController.value.isInitialized
                  ? VideoPlayer(_videoController)
                  : const Center(
                      child: CircularProgressIndicator(),
                    ),
            ),
          if (_showImage)
            Positioned.fill(
              child: Image(
                image: AppImages.welcome,
                fit: BoxFit.cover,
              ),
            ),
          if (_showGif)
            Positioned.fill(
              child: Image(
                image: AppImages.welcomeAnimation,
                fit: BoxFit.cover,
              ),
            ),
          Positioned.fill(
            // GestureDetector 识别点击和拖动。按需要提供回调，子组件负责画内容。
            child: GestureDetector(
              onTap: () {
                _launchURL('https://www.sina.com');
              },
            ),
          ),
          Positioned(
            top: demoScale.height(40),
            right: demoScale.width(20),
            child: GestureDetector(
              onTap: _navigateToHome,
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: legacyUiText(context, '跳过| '),
                      style: AppTextStyles.colored(
                        color: Colors.grey,
                      ),
                    ),
                    TextSpan(
                      text: '$_countdown',
                      style: AppTextStyles.red,
                    ),
                    TextSpan(
                      text: legacyUiText(context, '秒'),
                      style: AppTextStyles.colored(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Home Page'),
      ),
      body: const Center(
        child: LegacyText('Welcome to the Home Page!'),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  supportsWeb: false,
  supportedPlatforms: const [TargetPlatform.iOS, TargetPlatform.android],
  action: legacyOriginalMain,
  title: 'AppLaunchPage_demo1',
);
