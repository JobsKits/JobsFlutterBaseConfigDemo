import 'package:flutter/foundation.dart';

// 作用：保存列表项、置顶和选中状态，并通知界面刷新。

@immutable
class JobsListEntry<T> {
  const JobsListEntry({
    required this.id,
    required this.value,
    this.pinned = false,
  });

  final Object id;
  final T value;
  final bool pinned;

  JobsListEntry<T> byPinned(bool pinned) => JobsListEntry(
    id: id,
    value: value,
    pinned: pinned,
  );
}

class JobsAdvancedListModel<T> extends ChangeNotifier {
  List<JobsListEntry<T>> _entries = const [];
  List<JobsListEntry<T>> get entries => _entries;

  JobsAdvancedListModel<T> byEntries(Iterable<JobsListEntry<T>> entries) {
    _entries = List.unmodifiable(entries);
    assert(_entries.map((entry) => entry.id).toSet().length == _entries.length);
    notifyListeners();
    return this;
  }

  JobsAdvancedListModel<T> byDeleting(Iterable<Object> ids) {
    final removed = ids.toSet();
    return byEntries(_entries.where((entry) => !removed.contains(entry.id)));
  }

  JobsAdvancedListModel<T> byPinning(Object id, bool pinned) => byEntries(
    _entries.map((entry) => entry.id == id ? entry.byPinned(pinned) : entry),
  );
}
