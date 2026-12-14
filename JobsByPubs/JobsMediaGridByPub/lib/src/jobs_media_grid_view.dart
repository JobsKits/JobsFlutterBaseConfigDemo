import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jobs_media_source_sheet/jobs_media_source_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'jobs_grid_media.dart';
import 'jobs_media_preview.dart';

// 作用：显示图片和视频网格，处理添加、删除和打开预览。

class JobsMediaGrid extends StatefulWidget {
  const JobsMediaGrid({
    super.key,
    required this.items,
    this.onChanged,
    this.editing = false,
    this.onPreview,
  });

  static const maximumItems = 9;
  final List<JobsGridMedia> items;
  final ValueChanged<List<JobsGridMedia>>? onChanged;
  final bool editing;
  final VoidCallback? onPreview;

  @override
  State<JobsMediaGrid> createState() => _JobsMediaGridState();
}

class _JobsMediaGridState extends State<JobsMediaGrid>
    with SingleTickerProviderStateMixin {
  static const gap = 6.0;
  final picker = ImagePicker();
  final random = math.Random();
  final wigglePhases = <JobsGridMedia, double>{};
  late final wiggle = AnimationController(
    vsync: this,
    duration: const Duration(
      milliseconds: 320,
    ),
  );
  OverlayEntry? deleteOverlay;
  JobsGridMedia? dragged;
  bool choosing = false;

  bool get editing => widget.editing && widget.onChanged != null;
  List<JobsGridMedia> get items =>
      (Set<JobsGridMedia>.identity()..addAll(widget.items))
          .take(JobsMediaGrid.maximumItems)
          .toList(
            growable: false,
          );
  bool get canAdd => editing && items.length < JobsMediaGrid.maximumItems;
  bool get canAnimate => !MediaQuery.disableAnimationsOf(context);
  Duration get animationDuration => canAnimate
      ? const Duration(
          milliseconds: 220,
        )
      : Duration.zero;

  @override
  void didUpdateWidget(covariant JobsMediaGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!editing) {
      stopDrag();
    }
  }

  @override
  void dispose() {
    removeDeleteOverlay();
    wiggle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = items;
    final count = media.length + (canAdd ? 1 : 0);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (count == 0) {
          return const SizedBox.shrink();
        }
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : 240.0;
        final edge = math.max(
          0.0,
          (width - 2 * gap) / 3,
        );
        final rows = (count + 2) ~/ 3;
        return AnimatedContainer(
          width: width,
          height: rows * edge + (rows - 1) * gap,
          duration: animationDuration,
          child: Stack(
            children: [
              for (var i = 0; i < media.length; i++)
                position(
                  i,
                  edge,
                  ObjectKey(media[i]),
                  resource(
                    media[i],
                    i,
                    edge,
                  ),
                ),
              if (canAdd)
                position(
                  media.length,
                  edge,
                  const ValueKey('jobs.mediaGrid.add'),
                  addTile(),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget position(
    int index,
    double edge,
    Key key,
    Widget child,
  ) {
    return AnimatedPositioned(
      key: key,
      duration: animationDuration,
      curve: Curves.easeOutCubic,
      left: index % 3 * (edge + gap),
      top: index ~/ 3 * (edge + gap),
      width: edge,
      height: edge,
      child: child,
    );
  }

  Widget resource(
    JobsGridMedia item,
    int index,
    double edge,
  ) {
    final content = thumbnail(item);
    final tile = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => preview(index),
      onLongPress: editing
          ? null
          : () {
              HapticFeedback.heavyImpact();
              preview(index);
            },
      child: content,
    );
    if (!editing) {
      return tile;
    }
    return DragTarget<JobsGridMedia>(
      onWillAcceptWithDetails: (details) =>
          details.data != item && identical(details.data, dragged),
      onAcceptWithDetails: (details) => reorder(details.data, item),
      builder:
          (
            _,
            _,
            _,
          ) => LongPressDraggable<JobsGridMedia>(
            data: item,
            maxSimultaneousDrags: dragged == null || identical(dragged, item)
                ? 1
                : 0,
            hapticFeedbackOnStart: false,
            onDragStarted: () => startDrag(item),
            onDragEnd: (_) {
              if (identical(dragged, item)) {
                stopDrag();
              }
            },
            feedback: SizedBox.square(
              dimension: edge,
              child: Material(
                borderRadius: BorderRadius.circular(8),
                elevation: 8,
                clipBehavior: Clip.antiAlias,
                child: thumbnail(item),
              ),
            ),
            childWhenDragging: Opacity(
              opacity: .28,
              child: thumbnail(item),
            ),
            child: AnimatedBuilder(
              animation: wiggle,
              child: tile,
              builder: (_, child) => Transform.rotate(
                angle: dragged != null && canAnimate
                    ? math.sin(
                            (wiggle.value + (wigglePhases[item] ?? 0)) *
                                math.pi *
                                2,
                          ) *
                          .03
                    : 0,
                child: child,
              ),
            ),
          ),
    );
  }

  Widget thumbnail(JobsGridMedia item) {
    final isVideo = item.kind == JobsGridMediaKind.video;
    final poster = item.posterAsset;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!isVideo)
            item.image(BoxFit.cover)
          else if (poster != null)
            Image.asset(
              poster,
              fit: BoxFit.cover,
            )
          else
            ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
          if (isVideo)
            const Center(
              child: CircleAvatar(
                radius: 15,
                backgroundColor: Colors.black54,
                foregroundColor: Colors.white,
                child: Icon(
                  Icons.play_arrow,
                  size: 19,
                ),
              ),
            )
          else if (item.kind == JobsGridMediaKind.animated)
            const Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: EdgeInsets.all(6),
                child: Icon(
                  Icons.gif_box_outlined,
                  color: Colors.white,
                  size: 17,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget addTile() {
    final outline = Theme.of(context).colorScheme.outline;
    return Semantics(
      button: true,
      label: '添加资源',
      child: InkWell(
        onTap: choosing ? null : select,
        borderRadius: BorderRadius.circular(8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(
              color: outline,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(
            child: Icon(Icons.add),
          ),
        ),
      ),
    );
  }

  void startDrag(JobsGridMedia item) {
    if (dragged != null) {
      return;
    }
    HapticFeedback.heavyImpact();
    wigglePhases
      ..clear()
      ..addEntries(
        items.map(
          (media) => MapEntry(
            media,
            random.nextDouble(),
          ),
        ),
      );
    setState(() => dragged = item);
    if (canAnimate) {
      wiggle.repeat();
    }
    deleteOverlay = OverlayEntry(
      builder: (context) => Positioned(
        left: 12,
        right: 12,
        bottom: MediaQuery.viewPaddingOf(context).bottom + 12,
        child: DragTarget<JobsGridMedia>(
          onWillAcceptWithDetails: (details) =>
              identical(details.data, dragged),
          onAcceptWithDetails: (details) {
            widget.onChanged?.call(
              items.where((media) => media != details.data).toList(),
            );
          },
          builder:
              (
                context,
                candidates,
                _,
              ) => Material(
                color: candidates.isEmpty
                    ? const Color(0xFFB3261E)
                    : const Color(0xFF8C1D18),
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding: EdgeInsets.all(15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                      ),
                      SizedBox(
                        width: 8,
                      ),
                      Flexible(
                        child: Text(
                          '拖动到此处进行删除',
                          style: TextStyle(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ),
      ),
    );
    Overlay.of(
      context,
      rootOverlay: true,
    ).insert(deleteOverlay!);
  }

  void removeDeleteOverlay() {
    deleteOverlay?.remove();
    deleteOverlay?.dispose();
    deleteOverlay = null;
  }

  void stopDrag() {
    if (dragged == null || !mounted) {
      return;
    }
    removeDeleteOverlay();
    wiggle.stop();
    if (mounted) {
      setState(() => dragged = null);
    }
  }

  void reorder(JobsGridMedia source, JobsGridMedia target) {
    final next = items.toList();
    final from = next.indexOf(source);
    final to = next.indexOf(target);
    if (from < 0 || to < 0 || from == to) {
      return;
    }
    next[from] = target;
    next[to] = source;
    widget.onChanged?.call(next);
  }

  void preview(int index) {
    final media = items;
    if (index >= media.length) {
      return;
    }
    widget.onPreview?.call();
    Navigator.of(
      context,
      rootNavigator: true,
    ).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => JobsMediaPreview(
          items: media,
          start: index,
        ),
      ),
    );
  }

  Future<void> select() async {
    if (choosing || !canAdd) {
      return;
    }
    setState(() => choosing = true);
    try {
      final source = await showJobsMediaSourceSheet(context);
      if (!mounted || !canAdd || source == null) {
        return;
      }
      final files = source == JobsMediaSource.gallery
          ? await picker.pickMultipleMedia(
              limit: JobsMediaGrid.maximumItems - items.length,
            )
          : await capture();
      if (!mounted || !editing || files.isEmpty) {
        return;
      }
      widget.onChanged?.call(
        [
          ...items,
          ...files.map(mediaForFile),
        ].take(JobsMediaGrid.maximumItems).toList(),
      );
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text('无法读取所选资源'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => choosing = false);
      }
    }
  }

  Future<List<XFile>> capture() async {
    final kind = await showModalBottomSheet<JobsGridMediaKind>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('拍照'),
              onTap: () => Navigator.pop(context, JobsGridMediaKind.photo),
            ),
            ListTile(
              leading: const Icon(Icons.videocam_outlined),
              title: const Text('录像'),
              onTap: () => Navigator.pop(context, JobsGridMediaKind.video),
            ),
          ],
        ),
      ),
    );
    if (!mounted || kind == null) {
      return [];
    }
    final file = kind == JobsGridMediaKind.video
        ? await picker.pickVideo(
            source: ImageSource.camera,
          )
        : await picker.pickImage(
            source: ImageSource.camera,
          );
    return file == null ? [] : [file];
  }

  JobsGridMedia mediaForFile(XFile file) {
    final name = file.name.toLowerCase();
    final mime = file.mimeType ?? '';
    if (mime.startsWith('video/') ||
        RegExp(r'\.(mp4|mov|m4v|avi|webm|mkv|3gp)$').hasMatch(name)) {
      return JobsGridMedia.file(file, JobsGridMediaKind.video);
    }
    final animated = mime == 'image/gif' || name.endsWith('.gif');
    return JobsGridMedia.file(
      file,
      animated ? JobsGridMediaKind.animated : JobsGridMediaKind.photo,
    );
  }
}
