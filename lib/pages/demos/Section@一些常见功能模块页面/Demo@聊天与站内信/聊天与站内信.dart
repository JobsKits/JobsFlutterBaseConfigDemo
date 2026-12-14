import 'dart:async';
import 'package:jobs_advanced_list/jobs_advanced_list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import '../../../demo_hub/ui_parity_strings.dart';
import '../../../demo_hub/ui_parity_support.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';

// 作用：一般站内信消息保留聊天交互。进阶系统消息可批量管理、左滑和置顶，并切换列表与网格。
// 独立运行：flutter run -t "lib/pages/demos/Section@一些常见功能模块页面/Demo@聊天与站内信/聊天与站内信.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: ChatInboxDemo(),
    title: '消息',
  ),
);

const demoDescription = '一般站内信消息保留聊天交互。进阶系统消息可批量管理、左滑和置顶，并切换列表与网格。';

class ChatInboxDemo extends StatelessWidget {
  const ChatInboxDemo({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      title: Text(uiTr(context, '消息')),
    ),
    body: ListView(
      children: [
        ListTile(
          title: Text(uiTr(context, '一般站内信消息')),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _showPanel(
            context,
            const _OrdinaryChatInbox(),
            .66,
          ),
        ),
        ListTile(
          title: Text(uiTr(context, '进阶系统消息页面')),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _showPanel(
            context,
            const _AdvancedChatInbox(),
            .90,
          ),
        ),
      ],
    ),
  );

  void _showPanel(
    BuildContext context,
    Widget panel,
    double heightFactor,
  ) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) => FractionallySizedBox(
          heightFactor: heightFactor,
          child: panel,
        ),
      ),
    );
  }
}

class _OrdinaryChatInbox extends StatefulWidget {
  const _OrdinaryChatInbox();

  @override
  State<_OrdinaryChatInbox> createState() => _ChatInboxState();
}

class _ChatInboxState extends State<_OrdinaryChatInbox> {
  final input = TextEditingController();
  final scroll = ScrollController();
  List<Map<String, dynamic>> messages = [
    {
      'id': 0,
      'body': 'Flutter / iOS',
      'mine': false,
      'read': false,
    },
  ];
  bool inbox = false;
  final Set<int> selection = {};
  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    final value = await UiDemoStore.read('chat', messages);
    if (mounted && value is List) {
      setState(
        () => messages = value
            .map((v) => Map<String, dynamic>.from(v as Map))
            .toList(),
      );
    }
  }

  Future<void> save() async {
    final result = await UiDemoStore.write('chat', messages);
    if (mounted && result is List && !identical(result, messages)) {
      setState(
        () => messages = result
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList(),
      );
    }
  }

  void send() {
    final value = input.text.trim();
    if (value.isEmpty) return;
    setState(
      () => messages.add({
        'id': DateTime.now().microsecondsSinceEpoch,
        'body': value,
        'mine': true,
        'read': true,
      }),
    );
    input.clear();
    save();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scroll.hasClients) {
        scroll.animateTo(
          scroll.position.maxScrollExtent,
          duration: const Duration(
            milliseconds: 200,
          ),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      title: Text(uiTr(context, '一般站内信消息')),
      actions: [
        IconButton(
          tooltip: uiTr(context, '消息'),
          onPressed: () => setState(() => inbox = !inbox),
          icon: Icon(inbox ? Icons.chat_bubble_outline : Icons.inbox),
        ),
        if (selection.isNotEmpty)
          IconButton(
            tooltip: uiTr(context, '删除'),
            onPressed: () {
              setState(() {
                messages.removeWhere((m) => selection.contains(m['id']));
                selection.clear();
              });
              save();
            },
            icon: const Icon(Icons.delete_outline),
          ),
      ],
    ),
    body: Column(
      children: [
        Expanded(
          child: messages.isEmpty
              ? uiEmpty(context, reload)
              : JobsAdaptiveRefresh(
                  historyKey: 'demo.chat-messages',
                  onRefresh: reload,
                  // 列表按需构建可见条目。itemCount 是数量，itemBuilder 按索引提供每行。
                  child: ListView.builder(
                    controller: scroll,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.all(
                      JobsDemoScale.of(context).radius(12),
                    ),
                    itemCount: messages.length,
                    itemBuilder: (context, i) {
                      final demoScale = JobsDemoScale.of(context);
                      final m = messages[i];
                      if (inbox) {
                        return CheckboxListTile(
                          dense: true,
                          value: selection.contains(m['id']),
                          onChanged: (v) => setState(
                            () => v!
                                ? selection.add(m['id'] as int)
                                : selection.remove(m['id']),
                          ),
                          title: Text('${m['body']}'),
                          subtitle: Text(
                            uiTr(
                              context,
                              m['read'] == true ? '成功' : '未读',
                            ),
                          ),
                          secondary: IconButton(
                            onPressed: () {
                              setState(() => m['read'] = true);
                              save();
                            },
                            icon: const Icon(Icons.mark_email_read),
                          ),
                        );
                      }
                      return Align(
                        alignment: m['mine'] == true
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: GestureDetector(
                          onLongPress: () async {
                            final action = await showMenu<String>(
                              context: context,
                              position: RelativeRect.fromLTRB(
                                demoScale.width(100),
                                demoScale.height(150),
                                demoScale.width(30),
                                0,
                              ),
                              items: [
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text(uiTr(context, '删除')),
                                ),
                                PopupMenuItem(
                                  value: 'reply',
                                  child: Text(uiTr(context, '回复')),
                                ),
                              ],
                            );
                            if (!mounted) return;
                            if (action == 'delete') {
                              setState(() => messages.removeAt(i));
                              save();
                            }
                            if (action == 'reply') {
                              input.text = '↪ ${m['body']} ';
                            }
                          },
                          child: Container(
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.sizeOf(context).width * .78,
                            ),
                            margin: EdgeInsets.symmetric(
                              vertical: JobsDemoScale.of(context).height(6),
                            ),
                            padding: EdgeInsets.all(
                              JobsDemoScale.of(context).radius(14),
                            ),
                            decoration: DemoDecorations.rounded(
                              color: m['mine'] == true
                                  ? Theme.of(context)
                                        .colorScheme
                                        .primaryContainer
                                  : Theme.of(context)
                                        .colorScheme
                                        .surfaceContainerHighest,
                              radius: JobsDemoScale.of(context).radius(16),
                            ),
                            child: Text('${m['body']}'),
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.all(JobsDemoScale.of(context).radius(12)),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: input,
                    onSubmitted: (_) => send(),
                    decoration: InputDecoration(
                      labelText: uiTr(context, '消息'),
                    ),
                  ),
                ),
                SizedBox(
                  width: JobsDemoScale.of(context).width(8),
                ),
                IconButton(
                  tooltip: uiTr(context, '发送'),
                  onPressed: send,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _AdvancedChatInbox extends StatefulWidget {
  const _AdvancedChatInbox();

  @override
  State<_AdvancedChatInbox> createState() => _AdvancedChatInboxState();
}

class _AdvancedChatInboxState extends State<_AdvancedChatInbox> {
  final _model = JobsAdvancedListModel<int>().byEntries(
    List.generate(
      12,
      (index) => JobsListEntry(
        id: index,
        value: index + 1,
      ),
    ),
  );
  bool _grid = false;
  bool _checkboxes = true;

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final labels = JobsListLabels(
      edit: uiTr(context, '编辑'),
      done: uiTr(context, '完成'),
      delete: uiTr(context, '删除'),
      cancel: uiTr(context, '取消'),
      confirmDelete: uiTr(context, '删除选中的条目？'),
      pin: tr(context, '置顶'),
      unpin: tr(context, '取消置顶'),
      empty: tr(context, '暂无记录'),
    );
    final config = JobsAdvancedListConfig<int>()
        .byCheckboxes(_checkboxes)
        .byGrid(
          _grid
              ? SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: demoScale.height(88),
                  crossAxisSpacing: demoScale.width(4),
                  mainAxisSpacing: demoScale.height(4),
                )
              : null,
        )
        .bySwipeActions(
          (
            context,
            entry,
            delete,
          ) => [
            JobsListAction(
              label: entry.pinned ? labels.unpin : labels.pin,
              icon: Icons.push_pin_outlined,
              onTap: (entry) => _model.byPinning(
                entry.id,
                !entry.pinned,
              ),
            ),
            delete,
          ],
        );
    return SafeArea(
      top: false,
      child: Column(
        children: [
          Expanded(
            child:
                JobsAdvancedList<int>(
                      model: _model,
                      labels: labels,
                      title: Text(
                        uiTr(context, '进阶系统消息页面'),
                        maxLines: 2,
                        textAlign: TextAlign.center,
                      ),
                      onOpen: (entry) => unawaited(
                        showDialog<void>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text(
                              '${uiTr(context, '消息')} ${entry.value}',
                            ),
                            content: const Text('Flutter / iOS'),
                            actions: [
                              TextButton(
                                // pop 关闭当前路由。需要向上一页回传时，可把结果作为参数传入。
                                onPressed: () => Navigator.pop(context),
                                child: Text(tr(context, '关闭')),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .byConfig(config)
                    .byCellBuilder(
                      (context, entry) => ListTile(
                        dense: true,
                        title: Text('${uiTr(context, '消息')} ${entry.value}'),
                        subtitle: const Text('Flutter / iOS'),
                      ),
                    ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: uiTr(
                  context,
                  _grid ? '列表' : '网格',
                ),
                icon: Icon(_grid ? Icons.view_list : Icons.grid_view),
                onPressed: () => setState(() => _grid = !_grid),
              ),
              IconButton(
                tooltip: uiTr(context, '多选'),
                isSelected: _checkboxes,
                selectedIcon: const Icon(Icons.check_box),
                icon: const Icon(Icons.check_box_outline_blank),
                onPressed: () => setState(() => _checkboxes = !_checkboxes),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
