import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jobs_profile_interactions/jobs_profile_interactions.dart';
import 'package:jobs_flutter_base_config/commons/demo.dart';
import 'package:video_player/video_player.dart';
import '../../../demo_hub/ui_parity_strings.dart';
import '../../../demo_hub/ui_parity_support.dart';

// 作用：点按头像可选择相册或照相。下拉展开图片与视频轮播，上推收起。
// 独立运行：flutter run -t "lib/pages/demos/Section@轮播图/Demo@头像历史/头像历史.dart"

void main() => runApp(
  const JobsDemoApp(
    title: avatarHistoryTitle,
    home: AvatarHistoryDemo(),
  ),
);

const avatarHistoryTitle = '下拉头像为轮播图';
const demoDescription = '点按头像可选择相册或照相。下拉展开图片与视频轮播，上推收起。';
const _historyClip = AppVideoAsset(
  'lib/pages/demos/Section@轮播图/Demo@头像历史/history-sample.mp4',
  poster: AssetImage('lib/pages/demos/Section@轮播图/Demo@头像历史/history-sample.gif'),
);

class AvatarHistoryDemo extends StatefulWidget {
  const AvatarHistoryDemo({super.key});

  @override
  State<AvatarHistoryDemo> createState() => _AvatarHistoryDemoState();
}

class _AvatarHistoryDemoState extends State<AvatarHistoryDemo> {
  late List<JobsAvatarMedia> _items = _samples();
  final _loaded = <String>{};
  bool _picking = false;
  int _nextMedia = 0;

  Future<VideoPlayerController> _loadVideo(
    JobsAvatarMedia item,
    ValueChanged<double?> report,
    Future<void> cancelled,
  ) async {
    if (item.id != 'video' || _loaded.contains(item.id)) {
      report(1);
      return item.video!();
    }
    // The bundled clip is the Demo transport fixture. Pace its byte delivery.
    final clip = await rootBundle.load(_historyClip.path);
    var next = 0;
    final chunk = (clip.lengthInBytes / 8).ceil();
    while (next < clip.lengthInBytes) {
      final stopped = await Future.any([
        Future<bool>.delayed(
          const Duration(
            milliseconds: 120,
          ),
          () => false,
        ),
        cancelled.then((_) => true),
      ]);
      if (stopped) throw StateError('Avatar video loading cancelled');
      next = (next + chunk).clamp(0, clip.lengthInBytes);
      report(next / clip.lengthInBytes);
    }
    _loaded.add(item.id);
    return item.video!();
  }

  List<JobsAvatarMedia> _samples() => [
    (
      id: 'sun',
      preview: (_) => Image(
        image: AppImages.carouselFirst,
        fit: BoxFit.cover,
      ),
      video: null,
    ),
    (
      id: 'video',
      preview: (_) => Image(
        image: _historyClip.poster,
        fit: BoxFit.cover,
      ),
      video: _historyClip.createController,
    ),
    (
      id: 'flower',
      preview: (_) => const Image(
        image: AppImages.flower,
        fit: BoxFit.cover,
      ),
      video: null,
    ),
  ];

  Future<void> _pickAvatar(JobsMediaSource source) async {
    if (_picking) return;
    _picking = true;
    try {
      final picker = ImagePicker();
      final file = source == JobsMediaSource.camera
          ? await picker.pickImage(
              source: ImageSource.camera,
            )
          : await picker.pickMedia();
      if (file == null || !mounted) return;

      final mimeType = file.mimeType?.toLowerCase() ?? '';
      final extension = file.name.split('.').last.toLowerCase();
      final isVideo =
          mimeType.startsWith('video/') ||
          const {
            'avi',
            'm4v',
            'mkv',
            'mov',
            'mp4',
            'mpeg',
            'webm',
            '3gp',
          }.contains(extension);
      final id = 'picked-${++_nextMedia}';
      final JobsAvatarMedia item;
      if (isVideo) {
        item = (
          id: id,
          preview: (_) => ColoredBox(
            color: Colors.black,
            child: Icon(
              Icons.movie_outlined,
              color: Colors.white,
              size: 36.dr,
            ),
          ),
          video: () => kIsWeb
              ? VideoPlayerController.networkUrl(Uri.parse(file.path))
              : VideoPlayerController.file(File(file.path)),
        );
      } else {
        final bytes = await file.readAsBytes();
        item = (
          id: id,
          preview: (_) => Image.memory(
            bytes,
            fit: BoxFit.cover,
          ),
          video: null,
        );
      }
      if (mounted) setState(() => _items = [item, ..._items]);
    } catch (_) {
      if (mounted) uiNotice(context, '无法读取头像媒体');
    } finally {
      _picking = false;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      title: Text(uiTr(context, avatarHistoryTitle)),
    ),
    body: SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: JobsAvatarHistory(
          items: _items,
          onMediaSource: _pickAvatar,
          galleryLabel: uiTr(context, '相册'),
          cameraLabel: uiTr(context, '照相'),
          cancelLabel: tr(context, '取消'),
          loadVideo: _loadVideo,
          downloadLabel: uiTr(context, '头像视频下载中'),
          soundOnLabel: uiTr(context, '开启头像声音'),
          soundOffLabel: uiTr(context, '关闭头像声音'),
          onSelect: (id) => setState(() {
            final selected = _items.firstWhere((item) => item.id == id);
            _items = [selected, ..._items.where((item) => item.id != id)];
          }),
          onRemove: (id) async {
            if (_items.firstOrNull?.id == id) return;
            // showDialog 创建独立的对话框路由。builder 收到对话框上下文，关闭后可返回选择结果。
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('删除历史头像'),
                actions: [
                  TextButton(
                    // pop 关闭当前路由。需要向上一页回传时，可把结果作为参数传入。
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('取消'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: const Text('删除'),
                  ),
                ],
              ),
            );
            if (mounted && confirmed == true) {
              setState(
                () => _items = _items.where((item) => item.id != id).toList(),
              );
            }
          },
        ),
      ),
    ),
  );
}
