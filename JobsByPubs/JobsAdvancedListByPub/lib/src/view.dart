import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'config.dart';
import 'model.dart';

// 作用：绘制高级列表与网格，处理编辑、置顶和删除操作。

const _deleteColor = Color(0xFFB3261E);

class JobsAdvancedList<T> extends StatefulWidget {
  const JobsAdvancedList({
    super.key,
    required this.model,
    this.cellBuilder,
    this.config,
    this.labels = const JobsListLabels(),
    this.onOpen,
    this.title,
  });

  final JobsAdvancedListModel<T> model;
  final JobsListCellBuilder<T>? cellBuilder;
  final JobsAdvancedListConfig<T>? config;
  final JobsListLabels labels;
  final ValueChanged<JobsListEntry<T>>? onOpen;
  final Widget? title;

  JobsAdvancedList<T> byConfig(JobsAdvancedListConfig<T> value) =>
      JobsAdvancedList(
        key: key,
        model: model,
        config: value,
        labels: labels,
        cellBuilder: cellBuilder,
        onOpen: onOpen,
        title: title,
      );

  JobsAdvancedList<T> byCellBuilder(JobsListCellBuilder<T> value) =>
      JobsAdvancedList(
        key: key,
        model: model,
        config: config,
        labels: labels,
        cellBuilder: value,
        onOpen: onOpen,
        title: title,
      );

  @override
  State<JobsAdvancedList<T>> createState() => _JobsAdvancedListState<T>();
}

enum _MenuAction { delete, pin }

class _JobsAdvancedListState<T> extends State<JobsAdvancedList<T>> {
  bool _editing = false;
  final Set<Object> _selected = {};
  Object? _openId;

  @override
  void didUpdateWidget(covariant JobsAdvancedList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.model != widget.model || widget.config?.checkboxes == false) {
      _editing = false;
      _selected.clear();
      _openId = null;
    }
  }

  Future<void> _delete(Set<Object> ids) async {
    if (ids.isEmpty) return;
    final model = widget.model;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(widget.labels.confirmDelete),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _deleteColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(widget.labels.delete),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(widget.labels.cancel),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true || widget.model != model) return;
    setState(() {
      _selected.removeAll(ids);
      _openId = null;
    });
    model.byDeleting(ids);
  }

  Future<void> _longPress(JobsListEntry<T> entry, Offset position) async {
    final model = widget.model;
    final bounds = Overlay.of(context).context.findRenderObject()! as RenderBox;
    final origin = bounds.globalToLocal(position);
    final action = await showMenu<_MenuAction>(
      context: context,
      position: RelativeRect.fromSize(
        origin & Size.zero,
        bounds.size,
      ),
      items: [
        PopupMenuItem(
          value: _MenuAction.delete,
          child: Text(widget.labels.delete),
        ),
        PopupMenuItem(
          value: _MenuAction.pin,
          child: Text(entry.pinned ? widget.labels.unpin : widget.labels.pin),
        ),
      ],
    );
    if (!mounted || widget.model != model) return;
    if (action == _MenuAction.delete) await _delete({entry.id});
    if (action == _MenuAction.pin) {
      model.byPinning(
        entry.id,
        !entry.pinned,
      );
    }
  }

  void _setChecked(Object id, bool checked) {
    setState(() {
      if (checked) {
        _selected.add(id);
      } else {
        _selected.remove(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.model,
    builder: (context, _) {
      final entries = widget.model.entries;
      final ordered = [
        ...entries.where((entry) => entry.pinned),
        ...entries.where((entry) => !entry.pinned),
      ];
      final selected = {
        for (final entry in ordered)
          if (_selected.contains(entry.id)) entry.id,
      };
      final grid = widget.config?.grid;
      return Column(
        children: [
          if ((widget.config?.checkboxes ?? true) || widget.title != null)
            Row(
              children: [
                SizedBox(
                  width: 48,
                  child: widget.config?.checkboxes == false
                      ? null
                      : IconButton(
                          tooltip: _editing
                              ? widget.labels.done
                              : widget.labels.edit,
                          icon: Icon(
                            _editing ? Icons.check : Icons.edit_outlined,
                          ),
                          onPressed: () => setState(() {
                            _editing = !_editing;
                            _selected.clear();
                            _openId = null;
                          }),
                        ),
                ),
                Expanded(
                  child: Center(
                    child: widget.title,
                  ),
                ),
                if (_editing)
                  IconButton.filled(
                    tooltip: widget.labels.delete,
                    style: IconButton.styleFrom(
                      backgroundColor: _deleteColor,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: selected.isEmpty
                        ? null
                        : () => _delete(selected),
                    icon: const Icon(Icons.delete_outline),
                  )
                else
                  const SizedBox(
                    width: 48,
                  ),
              ],
            ),
          Expanded(
            child: ordered.isEmpty
                ? Center(
                    child: Text(widget.labels.empty),
                  )
                : grid == null
                ? ListView.builder(
                    itemCount: ordered.length,
                    itemBuilder: (context, index) => _cell(ordered[index]),
                  )
                : GridView.builder(
                    gridDelegate: grid,
                    itemCount: ordered.length,
                    itemBuilder: (context, index) => _cell(ordered[index]),
                  ),
          ),
        ],
      );
    },
  );

  Widget _cell(JobsListEntry<T> entry) {
    final checked = _selected.contains(entry.id);
    final content =
        widget.cellBuilder?.call(context, entry) ??
        ListTile(
          title: Text('${entry.value}'),
          dense: true,
        );
    final surface = Material(
      color: Theme.of(context).colorScheme.surface,
      child: InkWell(
        onTap: _editing
            ? () => _setChecked(
                entry.id,
                !checked,
              )
            : widget.onOpen == null
            ? null
            : () => widget.onOpen!(entry),
        child: Row(
          children: [
            if (_editing)
              Checkbox(
                value: checked,
                checkColor: Theme.of(context).brightness == Brightness.dark
                    ? Colors.greenAccent
                    : const Color(0xFF15803D),
                fillColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? Theme.of(context).colorScheme.surfaceContainerHighest
                      : null,
                ),
                onChanged: (value) => _setChecked(
                  entry.id,
                  value ?? false,
                ),
              ),
            if (entry.pinned)
              const Padding(
                padding: EdgeInsetsDirectional.only(
                  start: 8,
                ),
                child: Icon(
                  Icons.push_pin_outlined,
                  size: 16,
                ),
              ),
            Expanded(
              child: content,
            ),
          ],
        ),
      ),
    );
    if (_editing) {
      return KeyedSubtree(
        key: ValueKey(entry.id),
        child: surface,
      );
    }
    final erase = JobsListAction<T>(
      label: widget.labels.delete,
      icon: Icons.delete_outline,
      destructive: true,
      onTap: (_) => _delete({entry.id}),
    );
    final actions =
        widget.config?.swipeActions?.call(context, entry, erase) ?? [erase];
    return _SwipeListCell<T>(
      key: ValueKey(entry.id),
      entry: entry,
      actions: actions,
      open: _openId == entry.id,
      onReveal: (open) => setState(() => _openId = open ? entry.id : null),
      onLongPress: (widget.config?.longPress ?? true)
          ? (position) => unawaited(_longPress(entry, position))
          : null,
      child: surface,
    );
  }
}

class _SwipeListCell<T> extends StatefulWidget {
  const _SwipeListCell({
    super.key,
    required this.entry,
    required this.actions,
    required this.open,
    required this.onReveal,
    this.onLongPress,
    required this.child,
  });

  final JobsListEntry<T> entry;
  final List<JobsListAction<T>> actions;
  final bool open;
  final ValueChanged<bool> onReveal;
  final ValueChanged<Offset>? onLongPress;
  final Widget child;

  @override
  State<_SwipeListCell<T>> createState() => _SwipeListCellState<T>();
}

class _SwipeListCellState<T> extends State<_SwipeListCell<T>> {
  double? _drag;

  @override
  Widget build(BuildContext context) {
    final longPress = widget.onLongPress;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final span = (width * .72).clamp(
          0.0,
          widget.actions.length * 64.0,
        );
        final sign = Directionality.of(context) == TextDirection.ltr
            ? -1.0
            : 1.0;
        final reveal = _drag ?? (widget.open ? span : 0.0);
        return ClipRect(
          child: Stack(
            children: [
              if (span > 0)
                PositionedDirectional(
                  top: 0,
                  bottom: 0,
                  end: 0,
                  width: span,
                  child: ExcludeSemantics(
                    excluding: !widget.open,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final action in widget.actions)
                            SizedBox(
                              width: 64,
                              child: ColoredBox(
                                color: action.destructive
                                    ? _deleteColor
                                    : Theme.of(context)
                                          .colorScheme
                                          .secondaryContainer,
                                child: IconButton(
                                  tooltip: action.label,
                                  color: action.destructive
                                      ? Colors.white
                                      : null,
                                  icon: Icon(action.icon),
                                  onPressed: () {
                                    widget.onReveal(false);
                                    unawaited(
                                      Future.sync(
                                        () => action.onTap(widget.entry),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              AnimatedSlide(
                offset: Offset(
                  width > 0 ? sign * reveal / width : 0,
                  0,
                ),
                duration:
                    _drag == null && !MediaQuery.disableAnimationsOf(context)
                    ? const Duration(
                        milliseconds: 160,
                      )
                    : Duration.zero,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onLongPressStart: longPress == null
                      ? null
                      : (details) => longPress(details.globalPosition),
                  onHorizontalDragStart: span == 0
                      ? null
                      : (_) => setState(() => _drag = reveal),
                  onHorizontalDragUpdate: span == 0
                      ? null
                      : (details) => setState(() {
                          _drag = ((_drag ?? reveal) + sign * details.delta.dx)
                              .clamp(0.0, span);
                        }),
                  onHorizontalDragCancel: () => setState(() => _drag = null),
                  onHorizontalDragEnd: span == 0
                      ? null
                      : (_) {
                          final open = (_drag ?? 0) >= span * .35;
                          setState(() => _drag = null);
                          widget.onReveal(open);
                        },
                  child: widget.child,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
