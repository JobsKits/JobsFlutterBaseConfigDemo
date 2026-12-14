# JobsAdvancedList

`JobsAdvancedListModel<T>` 接收宿主的稳定 ID、原始数据和置顶状态。`JobsAdvancedListConfig<T>` 链式配置多选、网格、左滑菜单与长按。视图可用 `byConfig` 和 `byCellBuilder` 接入配置与自定义单元格。

默认使用列表，多选编辑、左滑删除和长按删除／置顶均可用。`byCheckboxes(false)` 关闭编辑多选，`byLongPress(false)` 关闭长按。自定义左滑菜单可复用默认删除项，按钮过多时横向滚动。删除确认后模型更新，宿主可监听并写回自己的数据源。

```dart
final model = JobsAdvancedListModel<String>()
  .byEntries(const [JobsListEntry(id: 'one', value: '示例')]);
final config = JobsAdvancedListConfig<String>()
  .byCheckboxes(true)
  .byLongPress(false);
final list = JobsAdvancedList<String>(model: model)
  .byConfig(config)
  .byCellBuilder((context, item) => ListTile(title: Text(item.value)));
```

[消息 Demo](../../lib/pages/demos/Section@一些常见功能模块页面/Demo@聊天与站内信/聊天与站内信.dart)

目录说明见 [lib/](./lib/README.md)。
