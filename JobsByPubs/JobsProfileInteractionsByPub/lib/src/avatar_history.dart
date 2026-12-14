import 'dart:async';
import 'package:jobs_media_source_sheet/jobs_media_source_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import 'feedback.dart';

// 作用：显示、选取和维护头像历史。

typedef JobsAvatarMedia = ({
  String id,
  WidgetBuilder preview,
  VideoPlayerController Function()? video,
});

/// Resolve one authorized video to a player after its download has completed.
/// Report progress as a fraction, or null when the size is unknown.
typedef JobsAvatarVideoLoader = Future<VideoPlayerController> Function(
  JobsAvatarMedia item,
  ValueChanged<double?> onProgress,
  Future<void> cancelled,
);

class JobsAvatarHistory extends StatefulWidget {
  const JobsAvatarHistory({
    super.key,
    required this.items,
    this.onAvatarTap,
    this.onMediaSource,
    this.onSelect,
    this.onRemove,
    this.loadVideo,
    this.downloadLabel = '下载中',
    this.soundOnLabel = '开启声音',
    this.soundOffLabel = '关闭声音',
    this.galleryLabel = '相册',
    this.cameraLabel = '照相',
    this.cancelLabel = '取消',
    this.allowsAutomaticPaging = true,
    this.expandedHeight = 272,
  }) : assert(expandedHeight > 96);

  final List<JobsAvatarMedia> items;
  final VoidCallback? onAvatarTap;
  final ValueChanged<JobsMediaSource>? onMediaSource;
  final ValueChanged<String>? onSelect;
  final ValueChanged<String>? onRemove;
  final JobsAvatarVideoLoader? loadVideo;
  final String downloadLabel;
  final String soundOnLabel;
  final String soundOffLabel;
  final String galleryLabel;
  final String cameraLabel;
  final String cancelLabel;
  final bool allowsAutomaticPaging;
  final double expandedHeight;

  @override
  State<JobsAvatarHistory> createState() => _JobsAvatarHistoryState();
}

class _JobsAvatarHistoryState extends State<JobsAvatarHistory>
    with WidgetsBindingObserver {
  static const _collapsed = 96.0;
  static const _threshold = 83.0;
  final _controller = PageController();
  final _feedback = JobsInteractionFeedback();
  Timer? _timer;
  bool _open = false;
  bool _dragging = false;
  bool _routeVisible = true;
  bool _foreground = true;
  bool _sheetOpen = false;
  double _drag = 0;
  int _page = 0;
  bool get _canPlay => _routeVisible && _foreground && !_dragging;
  bool get _hasVideo => widget.items.any((item) => item.video != null);

  @override
  void initState() {
    super.initState();
    _foreground =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _routeVisible =
        (ModalRoute.isCurrentOf(context) ?? true) &&
        TickerMode.valuesOf(context).enabled;
    _restartTimer();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() => _foreground = state == AppLifecycleState.resumed);
    _restartTimer();
  }

  @override
  void didUpdateWidget(covariant JobsAvatarHistory oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_page >= widget.items.length ||
        widget.items.firstOrNull?.id != oldWidget.items.firstOrNull?.id) {
      _page = 0;
      if (widget.items.isEmpty) {
        _open = false;
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _controller.hasClients) _controller.jumpToPage(_page);
        });
      }
    }
    _restartTimer();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (!_open ||
        !_canPlay ||
        !widget.allowsAutomaticPaging ||
        _hasVideo ||
        widget.items.length < 2 ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _timer = Timer(
      const Duration(
        seconds: 5,
      ),
      () {
        if (_controller.hasClients) {
          unawaited(
            _controller.animateToPage(
              (_page + 1) % widget.items.length,
              duration: const Duration(
                milliseconds: 250,
              ),
              curve: Curves.easeOutCubic,
            ),
          );
        }
      },
    );
  }

  void _finishDrag({bool cancelled = false}) {
    final expanded =
        !cancelled && !_open && _drag >= _threshold && widget.items.isNotEmpty;
    final collapsed = !cancelled && _open && _drag < -_threshold / 2;
    final selected = collapsed ? widget.items.elementAtOrNull(_page)?.id : null;
    setState(() {
      if (expanded || collapsed) {
        _open = expanded;
        _page = 0;
      }
      _drag = 0;
      _dragging = false;
    });
    if (expanded) _feedback.play();
    if (selected != null) widget.onSelect?.call(selected);
    _restartTimer();
  }

  Future<void> _chooseSource() async {
    if (widget.onMediaSource == null) {
      widget.onAvatarTap?.call();
      return;
    }
    if (_sheetOpen) return;
    _sheetOpen = true;
    try {
      final source = await showJobsMediaSourceSheet(
        context,
        galleryLabel: widget.galleryLabel,
        cameraLabel: widget.cameraLabel,
        cancelLabel: widget.cancelLabel,
      );
      if (mounted && source != null) widget.onMediaSource?.call(source);
    } finally {
      _sheetOpen = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _controller.dispose();
    _feedback.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final extent = widget.expandedHeight - _collapsed;
    final progress = (_drag / _threshold).clamp(-1.0, 1.0);
    final height = (_collapsed + (_open ? extent : 0) + extent * progress)
        .clamp(
          _collapsed,
          widget.expandedHeight,
        );
    return GestureDetector(
      onVerticalDragStart: (_) {
        setState(() => _dragging = true);
        _restartTimer();
      },
      onVerticalDragUpdate: (event) => setState(() {
        _drag = (_drag + event.delta.dy).clamp(
          _open ? -_threshold : 0,
          _open ? 0 : _threshold,
        );
      }),
      onVerticalDragCancel: () => _finishDrag(
        cancelled: true,
      ),
      onVerticalDragEnd: (_) => _finishDrag(),
      child: AnimatedContainer(
        height: height,
        duration: _dragging || MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(
                milliseconds: 230,
              ),
        curve: Curves.easeOutCubic,
        child: !_open
            ? Center(
                child: InkWell(
                  onTap:
                      widget.onMediaSource == null && widget.onAvatarTap == null
                      ? null
                      : _chooseSource,
                  borderRadius: BorderRadius.circular(16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox.square(
                      dimension: 84,
                      child:
                          widget.items.firstOrNull?.preview(context) ??
                          const Icon(
                            Icons.person_outline,
                            size: 48,
                          ),
                    ),
                  ),
                ),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  NotificationListener<ScrollNotification>(
                    onNotification: (event) {
                      if (event.depth != 0 ||
                          event.metrics.axis != Axis.horizontal) {
                        return false;
                      }
                      if (event is ScrollStartNotification &&
                          event.dragDetails != null) {
                        _timer?.cancel();
                      }
                      if (event is ScrollEndNotification) _restartTimer();
                      return false;
                    },
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: widget.items.length,
                      onPageChanged: (page) {
                        setState(() => _page = page);
                        _restartTimer();
                      },
                      itemBuilder: (context, index) {
                        final item = widget.items[index];
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: widget.onMediaSource == null
                              ? null
                              : _chooseSource,
                          onLongPress: widget.onRemove == null
                              ? null
                              : () => widget.onRemove?.call(item.id),
                          child:
                              item.video != null && index == _page && _canPlay
                              ? _AvatarVideo(
                                  key: ValueKey(item.id),
                                  item: item,
                                  loadVideo: widget.loadVideo,
                                  downloadLabel: widget.downloadLabel,
                                  soundOnLabel: widget.soundOnLabel,
                                  soundOffLabel: widget.soundOffLabel,
                                )
                              : item.preview(context),
                        );
                      },
                    ),
                  ),
                  if (widget.items.length > 1)
                    Positioned(
                      bottom: 10,
                      left: 0,
                      right: 0,
                      child: IgnorePointer(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (
                              var index = 0;
                              index < widget.items.length;
                              index += 1
                            )
                              Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: index == _page
                                      ? Colors.white
                                      : Colors.white38,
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

class _AvatarVideo extends StatefulWidget {
  const _AvatarVideo({
    super.key,
    required this.item,
    required this.loadVideo,
    required this.downloadLabel,
    required this.soundOnLabel,
    required this.soundOffLabel,
  });

  final JobsAvatarMedia item;
  final JobsAvatarVideoLoader? loadVideo;
  final String downloadLabel;
  final String soundOnLabel;
  final String soundOffLabel;

  @override
  State<_AvatarVideo> createState() => _AvatarVideoState();
}

class _AvatarVideoState extends State<_AvatarVideo> {
  final _cancelled = Completer<void>();
  VideoPlayerController? _player;
  double? _progress;
  bool _downloading = false;
  bool _loading = true;
  bool _ready = false;
  bool _muted = true;

  @override
  void initState() {
    super.initState();
    _downloading = widget.loadVideo != null;
    unawaited(_play());
  }

  Future<void> _play() async {
    try {
      final load = widget.loadVideo;
      final player = load == null
          ? widget.item.video!()
          : await load(
              widget.item,
              (fraction) {
                if (mounted && _downloading) {
                  setState(() => _progress = fraction?.clamp(0.0, 1.0));
                }
              },
              _cancelled.future,
            );
      if (!mounted) {
        await player.dispose();
        return;
      }
      _player = player;
      if (_downloading) setState(() => _downloading = false);
      await player.initialize();
      if (!mounted) return;
      await player.setVolume(0);
      if (!mounted) return;
      await player.setLooping(true);
      if (!mounted) return;
      await player.play();
      if (mounted) {
        setState(() {
          _ready = true;
          _loading = false;
        });
      }
    } catch (_) {
      // Keep displaying the supplied preview when playback is unavailable.
      if (mounted) {
        setState(() {
          _downloading = false;
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _cancelled.complete();
    if (_player case final player?) unawaited(player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = _player;
    if (!_ready || player == null) {
      if (!_loading) return widget.item.preview(context);
      final progress = _progress;
      final title = progress == null
          ? widget.downloadLabel
          : '${widget.downloadLabel} ${(progress * 100).round()}%';
      return Stack(
        fit: StackFit.expand,
        children: [
          widget.item.preview(context),
          _loadingOverlay(_downloading ? title : null),
        ],
      );
    }
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: player,
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox.fromSize(
          size: player.value.size,
          child: VideoPlayer(player),
        ),
      ),
      builder:
          (
            context,
            value,
            video,
          ) {
            if (value.hasError) return widget.item.preview(context);
            return Stack(
              fit: StackFit.expand,
              children: [
                video!,
                if (value.isBuffering) _loadingOverlay(),
                Positioned(
                  top: 10,
                  right: 10,
                  child: IconButton.filled(
                    color: Colors.white,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black87,
                    ),
                    tooltip: _muted
                        ? widget.soundOnLabel
                        : widget.soundOffLabel,
                    icon: Icon(_muted ? Icons.volume_off : Icons.volume_up),
                    onPressed: () {
                      setState(() => _muted = !_muted);
                      unawaited(player.setVolume(_muted ? 0 : 1));
                    },
                  ),
                ),
              ],
            );
          },
    );
  }

  Widget _loadingOverlay([String? label]) => IgnorePointer(
    child: Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              ),
              if (label != null) ...[
                const SizedBox(
                  height: 8,
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
