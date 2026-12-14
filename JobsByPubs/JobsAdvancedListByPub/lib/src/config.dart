import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'model.dart';

// 作用：定义列表的选择、长按、滑动操作和网格布局配置。

typedef JobsListCellBuilder<T> = Widget Function(
  BuildContext context,
  JobsListEntry<T> entry,
);

typedef JobsListActionBuilder<T> = List<JobsListAction<T>> Function(
  BuildContext context,
  JobsListEntry<T> entry,
  JobsListAction<T> defaultDelete,
);

class JobsListAction<T> {
  const JobsListAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.destructive = false,
  });

  final String label;
  final IconData icon;
  final FutureOr<void> Function(JobsListEntry<T>) onTap;
  final bool destructive;
}

class JobsAdvancedListConfig<T> {
  bool _checkboxes = true;
  bool _longPress = true;
  SliverGridDelegate? _grid;
  JobsListActionBuilder<T>? _swipeActions;

  bool get checkboxes => _checkboxes;
  bool get longPress => _longPress;
  SliverGridDelegate? get grid => _grid;
  JobsListActionBuilder<T>? get swipeActions => _swipeActions;

  JobsAdvancedListConfig<T> byCheckboxes(bool visible) {
    _checkboxes = visible;
    return this;
  }

  JobsAdvancedListConfig<T> byLongPress(bool enabled) {
    _longPress = enabled;
    return this;
  }

  /// Pass null for a vertical list.
  JobsAdvancedListConfig<T> byGrid(SliverGridDelegate? delegate) {
    _grid = delegate;
    return this;
  }

  JobsAdvancedListConfig<T> bySwipeActions(JobsListActionBuilder<T>? builder) {
    _swipeActions = builder;
    return this;
  }
}

class JobsListLabels {
  const JobsListLabels({
    this.edit = '编辑',
    this.done = '完成',
    this.delete = '删除',
    this.cancel = '取消',
    this.confirmDelete = '删除选中的条目？',
    this.pin = '置顶',
    this.unpin = '取消置顶',
    this.empty = '暂无记录',
  });

  final String edit;
  final String done;
  final String delete;
  final String cancel;
  final String confirmDelete;
  final String pin;
  final String unpin;
  final String empty;
}
