import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_media_grid/jobs_media_grid.dart';
import 'package:material_ui/material_ui.dart';
import '../../../demo_hub/ui_parity_strings.dart';
import '../../../demo_hub/ui_parity_support.dart';
import '../../Section@Flutter专属Demo/Section@基础功能与导航容器/Demo@九宫格/媒体资源.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：浏览朋友圈图文、动图和视频，支持点赞、键盘评论和混合媒体全屏翻页。
// 独立运行：flutter run -t "lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@朋友圈浏览/朋友圈浏览.dart"

void main() => runApp(
  const JobsDemoApp(
    home: MomentsBrowserDemo(),
    title: '朋友圈浏览',
  ),
);

const demoDescription = '浏览朋友圈图文、动图和视频，支持点赞、键盘评论和混合媒体全屏翻页。';

class MomentsBrowserDemo extends StatefulWidget {
  const MomentsBrowserDemo({super.key});

  @override
  State<MomentsBrowserDemo> createState() => _MomentsBrowserState();
}

class _MomentsBrowserState extends State<MomentsBrowserDemo> {
  static List<Map<String, dynamic>> examples() => [
    {
      'name': '林晴',
      'text': '周末与朋友见面，顺路去了巷口的店。回家后把一路的照片翻了一遍，发现平常不在意的窗景今天格外好看。下次想再带着相机沿河走一段，看看沿途还有哪些值得留下来的细节。',
      'likes': 0,
      'comments': ['沈亦：光线好舒服。'],
    },
    {
      'name': 'Alex',
      'text': '通勤路上，看见天边一点晚霞。',
      'likes': 0,
      'comments': <String>[],
      'media': 'none',
    },
    {
      'name': '🪴 沈亦',
      'text': '',
      'likes': 0,
      'comments': <String>[],
    },
  ];

  List<Map<String, dynamic>> posts = examples();
  final media = buildDemoMedia();
  final draft = TextEditingController();
  final keyboard = FocusNode();
  final expanded = <Map<String, dynamic>>{};
  Map<String, dynamic>? openMenu;
  Map<String, dynamic>? replyingTo;

  @override
  void initState() {
    super.initState();
    unawaited(reload());
  }

  @override
  void dispose() {
    draft.dispose();
    keyboard.dispose();
    super.dispose();
  }

  Future<void> reload() async {
    final value = await UiDemoStore.read(
      'moments',
      examples(),
    );
    if (mounted && value is List) {
      if (replyingTo != null) {
        keyboard.unfocus();
        draft.clear();
      }
      setState(() {
        posts = value
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();
        openMenu = null;
        replyingTo = null;
        expanded.clear();
      });
    }
  }

  Future<void> save() async {
    await UiDemoStore.write('moments', posts);
  }

  void dismissMenu() {
    if (openMenu != null && mounted) {
      setState(() => openMenu = null);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      title: Text(uiTr(context, '朋友圈浏览')),
      actions: [
        IconButton(
          tooltip: uiTr(context, '清空列表'),
          onPressed: () {
            setState(() {
              posts.clear();
              expanded.clear();
              openMenu = null;
              replyingTo = null;
            });
            unawaited(save());
          },
          icon: const Icon(Icons.clear_all),
        ),
      ],
    ),
    body: Column(
      children: [
        Expanded(
          child: posts.isEmpty
              ? uiEmpty(
                  context,
                  () {
                    setState(() => posts = examples());
                    unawaited(save());
                  },
                )
              : NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollStartNotification) {
                      dismissMenu();
                    }
                    return false;
                  },
                  child: JobsAdaptiveRefresh(
                    historyKey: 'demo.feed',
                    onRefresh: reload,
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: posts.length,
                      separatorBuilder: (_, _) => Divider(
                        height: JobsDemoScale.of(context).height(1),
                        indent: JobsDemoScale.of(context).width(68),
                      ),
                      itemBuilder: (context, index) => row(
                        posts[index],
                        index,
                      ),
                    ),
                  ),
                ),
        ),
        if (replyingTo != null) composer(),
      ],
    ),
    floatingActionButton: replyingTo != null
        ? null
        : FloatingActionButton(
            onPressed: () {
              setState(() {
                openMenu = null;
                posts.add({
                  'name': 'Jobs',
                  'text': 'Flutter ${posts.length + 1}',
                  'likes': 0,
                  'comments': <String>[],
                  'media': 'none',
                });
              });
              unawaited(save());
            },
            child: const Icon(Icons.add),
          ),
  );

  Widget row(Map<String, dynamic> post, int index) {
    final name = (post['name'] as String?) ?? '';
    final text = (post['text'] as String?) ?? '';
    final comments = List<String>.from(post['comments'] as List? ?? []);
    final photos = switch (post['media']) {
      'none' => <JobsGridMedia>[],
      _ when index == 0 => media,
      _ => media.where((item) => item.kind == JobsGridMediaKind.photo).toList(),
    };
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16.dw,
        vertical: 14.dh,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            child: Text(name.characters.isEmpty ? '?' : name.characters.first),
          ),
          SizedBox(
            width: 12.dw,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  name,
                  style: Theme.of(context).textTheme.titleMedium,
                  key: ValueKey('moments-author-$index'),
                ),
                if (text.isNotEmpty) ...[
                  SizedBox(
                    height: 6.dh,
                  ),
                  _MomentBody(
                    text: text,
                    expanded: expanded.contains(post),
                    toggle: () {
                      setState(() {
                        openMenu = null;
                        if (!expanded.add(post)) {
                          expanded.remove(post);
                        }
                      });
                    },
                  ),
                ],
                if (photos.isNotEmpty) ...[
                  SizedBox(
                    height: 8.dh,
                  ),
                  JobsMediaGrid(
                    items: photos,
                    onPreview: dismissMenu,
                  ),
                ],
                SizedBox(
                  height: 5.dh,
                ),
                footer(post, index),
                if (comments.isNotEmpty)
                  Material(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8.dr),
                    child: Padding(
                      padding: EdgeInsets.all(9.dr),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final comment in comments) Text(comment),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget footer(Map<String, dynamic> post, int index) {
    final active = identical(openMenu, post);
    final minutes = 609 - index * 4 % 480;
    final time =
        '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
        '${(minutes % 60).toString().padLeft(2, '0')}';
    return Row(
      children: [
        Text(
          time,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const Spacer(),
        if (active)
          Flexible(
            flex: 6,
            fit: FlexFit.tight,
            child: TapRegion(
              groupId: post,
              onTapOutside: (_) => dismissMenu(),
              child: actions(post),
            ),
          ),
        TapRegion(
          groupId: post,
          child: IconButton(
            key: ValueKey('moments-more-$index'),
            tooltip: uiTr(context, '更多操作'),
            onPressed: () => setState(() => openMenu = active ? null : post),
            icon: const Icon(Icons.more_horiz),
          ),
        ),
      ],
    );
  }

  Widget actions(Map<String, dynamic> post) {
    final liked = post['liked'] == true;
    final count = (post['likes'] as num?)?.toInt() ?? 0;
    final label = uiTr(
      context,
      liked ? '取消' : '点赞',
    );
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 212.dw,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 0,
              right: 0,
              child: Container(
                height: 36.dh,
                decoration: DemoDecorations.rounded(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  radius: 8.dr,
                ),
              ),
            ),
            SizedBox(
              height: 44.dh,
              child: Row(
                children: [
                  Expanded(
                    child: action(
                      count > 0 ? '$label $count' : label,
                      liked ? Icons.favorite : Icons.favorite_border,
                      () {
                        setState(() {
                          post['liked'] = !liked;
                          post['likes'] = liked && count > 0
                              ? count - 1
                              : count + (liked ? 0 : 1);
                          openMenu = null;
                        });
                        unawaited(save());
                      },
                      iconColor: Colors.red,
                    ),
                  ),
                  SizedBox(
                    height: 16.dh,
                    child: VerticalDivider(
                      width: 1.dw,
                    ),
                  ),
                  Expanded(
                    child: action(
                      uiTr(context, '评论'),
                      Icons.chat_bubble_outline,
                      () {
                        draft.clear();
                        setState(() {
                          replyingTo = post;
                          openMenu = null;
                        });
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted && identical(replyingTo, post)) {
                            keyboard.requestFocus();
                          }
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget action(
    String title,
    IconData icon,
    VoidCallback perform, {
    Color? iconColor,
  }) {
    return TextButton(
      onPressed: perform,
      style: TextButton.styleFrom(
        padding: EdgeInsets.symmetric(
          horizontal: 2.dw,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 14.dr,
            color: iconColor,
          ),
          SizedBox(
            width: 4.dw,
          ),
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget composer() => SafeArea(
    top: false,
    minimum: EdgeInsets.all(8.dr),
    child: TextFieldTapRegion(
      child: Row(
        children: [
          Expanded(
            // 输入框的 controller 负责读写文本，onChanged 接收用户输入变化，decoration 控制外观。
            child: TextField(
              focusNode: keyboard,
              controller: draft,
              decoration: InputDecoration(
                hintText: uiTr(context, '写评论'),
              ),
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => submit(),
              onTapOutside: (_) {
                keyboard.unfocus();
                setState(() => replyingTo = null);
              },
            ),
          ),
          TextButton(
            onPressed: submit,
            child: Text(uiTr(context, '发送')),
          ),
        ],
      ),
    ),
  );

  void submit() {
    final post = replyingTo;
    final comment = draft.text.trim();
    if (post == null || comment.isEmpty) {
      return;
    }
    setState(() {
      post['comments'] = [
        ...List<String>.from(post['comments'] as List? ?? []),
        comment,
      ];
      replyingTo = null;
    });
    draft.clear();
    keyboard.unfocus();
    unawaited(save());
  }
}

class _MomentBody extends StatefulWidget {
  const _MomentBody({
    required this.text,
    required this.expanded,
    required this.toggle,
  });
  final String text;
  final bool expanded;
  final VoidCallback toggle;

  @override
  State<_MomentBody> createState() => _MomentBodyState();
}

class _MomentBodyState extends State<_MomentBody> {
  final link = TapGestureRecognizer();

  @override
  void dispose() {
    link.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final style =
          Theme.of(context).textTheme.bodyMedium ?? AppTextStyles.inherited;
      final painter = TextPainter(
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 3,
      );
      bool fits(String content) {
        painter.text = TextSpan(
          text: content,
          style: style,
        );
        painter.layout(
          maxWidth: constraints.maxWidth,
        );
        return !painter.didExceedMaxLines;
      }

      if (fits(widget.text)) {
        painter.dispose();
        return Text(
          widget.text,
          style: style,
        );
      }
      final title = uiTr(
        context,
        widget.expanded ? '收起' : '显示',
      );
      var visible = widget.text;
      if (!widget.expanded) {
        var lower = 0;
        var upper = widget.text.characters.length;
        while (lower < upper) {
          final middle = (lower + upper + 1) ~/ 2;
          final prefix = widget.text.characters
              .take(middle)
              .toString()
              .trimRight();
          if (fits('$prefix…$title')) {
            lower = middle;
          } else {
            upper = middle - 1;
          }
        }
        visible =
            '${widget.text.characters.take(lower).toString().trimRight()}…';
      } else {
        visible += ' ';
      }
      painter.dispose();
      link.onTap = widget.toggle;
      return Text.rich(
        TextSpan(
          text: visible,
          style: style,
          children: [
            TextSpan(
              text: title,
              recognizer: link,
              style: AppTextStyles.colored(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        maxLines: widget.expanded ? null : 3,
      );
    },
  );
}
