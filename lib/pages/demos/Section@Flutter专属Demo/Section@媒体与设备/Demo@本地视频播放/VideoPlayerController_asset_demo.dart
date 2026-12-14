import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:jobs_flutter_base_config/commons/demo.dart';
import 'package:jobs_runners/jobs_runners.dart'; // 公共测试器路径
import 'package:video_player/video_player.dart';

// 作用：播放随应用打包的视频，查看控制器初始化、播放与暂停。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@媒体与设备/Demo@本地视频播放/VideoPlayerController_asset_demo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  supportsWeb: false,
  supportedPlatforms: const [TargetPlatform.iOS, TargetPlatform.android],
  title: '本地视频播放',
);

const demoDescription = '播放随应用打包的视频，查看控制器初始化、播放与暂停。';

// 真机运行如果出现空白页面的解决方案：
// 方案1、在工程根目录下执行 flutter run --release 或者
// 方案2、通过 flutter devices 拿到设备id，然后 flutter run -d 设备ID

// 视频资源位于项目跟目录下的：
// assets/Video/AppLaunchAssets/appLaunch_welcome.mp4

// dependencies:
//   flutter:
//     sdk: flutter
//   video_player:

void legacyOriginalMain() => legacyCaptureApp(
  const JobsMaterialRunner(
    VideoPlayerScreen(),
    title: 'Welcome Video',
  ),
);

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  late Future<void> _initializeVideoPlayerFuture;

  @override
  void initState() {
    super.initState();
    // 创建VideoPlayerController并加载本地视频文件
    _controller = AppVideos.welcome.createController();
    // 初始化VideoPlayerController
    _initializeVideoPlayerFuture = _controller.initialize();
    // 循环播放视频
    _controller.setLooping(true);
    // 开始播放视频
    _controller.play();
  }

  @override
  Widget build(BuildContext context) {
    // FutureBuilder 按异步快照重建界面。future 提供任务，builder 根据等待、失败和完成状态绘制。
    return FutureBuilder(
      future: _initializeVideoPlayerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          // 显示视频播放器一旦初始化完成
          return AspectRatio(
            aspectRatio: _controller.value.aspectRatio,
            child: VideoPlayer(_controller),
          );
        } else {
          // 显示加载动画，直到视频播放器初始化完成
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
      },
    );
  }

  @override
  void dispose() {
    // 释放VideoPlayerController资源
    _controller.dispose();
    super.dispose();
  }
}

Widget buildLegacyDemo(BuildContext context) => JobsDemoActionHost(
  child: Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      actionHost: true,
      title: const LegacyText('本地视频播放'),
    ),
    body: SafeArea(
      child: const Center(
        child: VideoPlayerScreen(),
      ),
    ),
  ),
);
