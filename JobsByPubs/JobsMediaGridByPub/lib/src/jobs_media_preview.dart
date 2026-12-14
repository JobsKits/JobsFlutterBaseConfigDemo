import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import 'jobs_grid_media.dart';
import 'video_file_controller.dart';

// 作用：提供全屏图片缩放、横向翻页和视频播放。

class JobsMediaPreview extends StatefulWidget {
  const JobsMediaPreview({
    super.key,
    required this.items,
    required this.start,
  });
  final List<JobsGridMedia> items;
  final int start;

  @override
  State<JobsMediaPreview> createState() => _JobsMediaPreviewState();
}

class _JobsMediaPreviewState extends State<JobsMediaPreview> {
  late final controller = PageController(
    initialPage: widget.start,
  );
  late int page = widget.start;
  bool muted = true;
  bool zoomed = false;
  bool vertical = false;
  double translation = 0;
  Offset? origin;
  final pointers = <int>{};

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void down(PointerDownEvent event) {
    pointers.add(event.pointer);
    origin = pointers.length == 1 ? event.position : null;
    if (origin == null) {
      resetDrag();
    }
  }

  void move(PointerMoveEvent event) {
    final start = origin;
    if (zoomed || start == null || pointers.length != 1) {
      return;
    }
    final delta = event.position - start;
    if (!vertical &&
        delta.dy.abs() > 18 &&
        delta.dy.abs() > delta.dx.abs() * 1.3) {
      vertical = true;
    }
    if (vertical) {
      setState(() => translation = delta.dy);
    }
  }

  void up(PointerEvent event) {
    pointers.remove(event.pointer);
    if (vertical && translation.abs() > 88 && event is PointerUpEvent) {
      Navigator.of(context).pop();
      return;
    }
    origin = null;
    resetDrag();
  }

  void resetDrag() {
    vertical = false;
    if (translation != 0) {
      setState(() => translation = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.items[page];
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Listener(
                onPointerDown: down,
                onPointerMove: move,
                onPointerUp: up,
                onPointerCancel: up,
                child: Transform.translate(
                  offset: Offset(0, translation),
                  child: PageView.builder(
                    controller: controller,
                    padEnds: false,
                    physics: zoomed
                        ? const NeverScrollableScrollPhysics()
                        : null,
                    itemCount: widget.items.length,
                    onPageChanged: (index) {
                      setState(() {
                        page = index;
                        zoomed = false;
                      });
                    },
                    itemBuilder: (context, index) {
                      final media = widget.items[index];
                      if (media.kind == JobsGridMediaKind.video) {
                        return _VideoPage(
                          media: media,
                          active: index == page,
                          muted: muted,
                        );
                      }
                      return _ImagePage(
                        media: media,
                        onZoom: (value) {
                          if (index == page && value != zoomed) {
                            setState(() => zoomed = value);
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: IconButton.filledTonal(
                tooltip: '关闭',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ),
            if (current.kind == JobsGridMediaKind.video)
              Positioned(
                top: 8,
                right: 8,
                child: IconButton.filledTonal(
                  tooltip: muted ? '开启声音' : '关闭声音',
                  onPressed: () => setState(() => muted = !muted),
                  icon: Icon(muted ? Icons.volume_off : Icons.volume_up),
                ),
              ),
            Positioned(
              bottom: 14,
              left: 0,
              right: 0,
              child: Semantics(
                label: '${page + 1} / ${widget.items.length}',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var index = 0; index < widget.items.length; index++)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 3,
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: page == index
                                ? Colors.white
                                : Colors.transparent,
                            border: Border.all(
                              color: Colors.white,
                            ),
                          ),
                          child: const SizedBox.square(
                            dimension: 6,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePage extends StatefulWidget {
  const _ImagePage({
    required this.media,
    required this.onZoom,
  });
  final JobsGridMedia media;
  final ValueChanged<bool> onZoom;

  @override
  State<_ImagePage> createState() => _ImagePageState();
}

class _ImagePageState extends State<_ImagePage> {
  final transform = TransformationController();

  @override
  void initState() {
    super.initState();
    transform.addListener(reportZoom);
  }

  void reportZoom() =>
      widget.onZoom(transform.value.getMaxScaleOnAxis() > 1.01);

  @override
  void dispose() {
    transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InteractiveViewer(
    transformationController: transform,
    minScale: 1,
    maxScale: 5,
    child: Center(
      child: widget.media.image(BoxFit.contain),
    ),
  );
}

class _VideoPage extends StatefulWidget {
  const _VideoPage({
    required this.media,
    required this.active,
    required this.muted,
  });
  final JobsGridMedia media;
  final bool active;
  final bool muted;

  @override
  State<_VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<_VideoPage> {
  late final video = widget.media.asset != null
      ? VideoPlayerController.asset(widget.media.asset!)
      : fileVideoController(widget.media.file!.path);
  bool failed = false;

  @override
  void initState() {
    super.initState();
    // 这个 State 第一次挂到组件树时注册播放器监听，进度或状态变化会通知 update。
    video.addListener(update);
    unawaited(prepare());
  }

  void update() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> prepare() async {
    try {
      await video.initialize();
      // 初始化期间用户可能已经关闭预览。mounted 表示当前 State 仍在组件树，
      // 只有页面还在时才继续同步播放器和界面。
      if (mounted) {
        await sync();
      }
    } catch (_) {
      if (mounted) {
        setState(() => failed = true);
      }
    }
  }

  Future<void> sync() async {
    if (!video.value.isInitialized) {
      return;
    }
    await video.setVolume(widget.muted ? 0 : 1);
    if (!mounted) {
      return;
    }
    if (widget.active) {
      await video.play();
    } else {
      await video.pause();
      if (mounted) {
        await video.seekTo(Duration.zero);
      }
    }
  }

  @override
  void didUpdateWidget(covariant _VideoPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 父组件翻页或切换静音时会传入新配置。此时 State 和播放器仍被复用，
    // 对比旧配置即可同步需要变动的播放状态。
    if (oldWidget.active != widget.active) {
      unawaited(sync());
    } else if (oldWidget.muted != widget.muted && video.value.isInitialized) {
      unawaited(video.setVolume(widget.muted ? 0 : 1));
    }
  }

  @override
  void dispose() {
    // 页面移除时停止接收播放器事件，并释放此 State 创建的控制器。
    video.removeListener(update);
    unawaited(video.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (failed) {
      return const Center(
        child: Text(
          '无法播放视频',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      );
    }
    if (!video.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        unawaited(video.value.isPlaying ? video.pause() : video.play());
      },
      child: Stack(
        alignment: Alignment.center,
        fit: StackFit.expand,
        children: [
          Center(
            child: AspectRatio(
              aspectRatio: video.value.aspectRatio,
              child: VideoPlayer(video),
            ),
          ),
          if (!video.value.isPlaying)
            const Center(
              child: Icon(
                Icons.play_circle_fill,
                color: Colors.white,
                size: 52,
              ),
            ),
        ],
      ),
    );
  }
}
