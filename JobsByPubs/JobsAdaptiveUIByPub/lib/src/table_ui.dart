import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'dialog_ui.dart';
import 'platform.dart';

// 作用：适配数据表、排序和分页表格的显示与交互。

extension JobsMaterialDataTableUi on material.DataTable {
  Widget get ui => useCupertinoUi
      ? _CupertinoDataTable(
          table: this,
        )
      : this;
}

extension JobsMaterialPaginatedDataTableUi on material.PaginatedDataTable {
  material.PaginatedDataTable get ui =>
      useCupertinoUi ? _CupertinoPaginatedDataTable(this) : this;
}

/// Cupertino has no data table. Use a platform-colored table with the source
/// columns, selection and sort callbacks instead of flattening it to a list.
class _CupertinoDataTable extends StatelessWidget {
  const _CupertinoDataTable({
    required this.table,
    this.controller,
    this.primary,
    this.dragStartBehavior = DragStartBehavior.start,
  });

  final material.DataTable table;
  final ScrollController? controller;
  final bool? primary;
  final DragStartBehavior dragStartBehavior;

  @override
  Widget build(BuildContext context) {
    final background = cupertino
        .CupertinoColors
        .secondarySystemGroupedBackground
        .resolveFrom(context);
    final separator = cupertino.CupertinoColors.separator.resolveFrom(context);
    final selectable = table.rows
        .where((row) => row.onSelectChanged != null)
        .toList(
          growable: false,
        );
    final selectionColumn = table.showCheckboxColumn && selectable.isNotEmpty;
    final offset = selectionColumn ? 1 : 0;
    return LayoutBuilder(
      builder: (context, constraints) => DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: const BorderRadius.all(Radius.circular(10)),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          controller: controller,
          primary: primary,
          dragStartBehavior: dragStartBehavior,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.hasBoundedWidth ? constraints.maxWidth : 0,
            ),
            child: Table(
              border: TableBorder(
                horizontalInside: BorderSide(
                  color: separator,
                  width: table.dividerThickness ?? 0.5,
                ),
                bottom: table.showBottomBorder
                    ? BorderSide(
                        color: separator,
                        width: table.dividerThickness ?? 0.5,
                      )
                    : BorderSide.none,
              ),
              columnWidths: {
                if (selectionColumn) 0: const FixedColumnWidth(44),
                for (var index = 0; index < table.columns.length; index++)
                  index + offset: ?table.columns[index].columnWidth,
              },
              defaultColumnWidth: const IntrinsicColumnWidth(),
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(
                  decoration: switch (table.headingRowColor?.resolve({})) {
                    final color? => BoxDecoration(
                      color: color,
                    ),
                    null => null,
                  },
                  children: [
                    if (selectionColumn) _selectAll(selectable),
                    for (var index = 0; index < table.columns.length; index++)
                      _heading(context, index),
                  ],
                ),
                for (final row in table.rows)
                  TableRow(
                    key: row.key,
                    decoration: _rowDecoration(context, row),
                    children: [
                      if (selectionColumn)
                        cupertino.CupertinoCheckbox(
                          value: row.selected,
                          onChanged: row.onSelectChanged,
                        ),
                      for (var index = 0; index < row.cells.length; index++)
                        _cell(row, index),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _selectAll(List<material.DataRow> rows) {
    final anySelected = rows.any((row) => row.selected);
    final allSelected = rows.every((row) => row.selected);
    return cupertino.CupertinoCheckbox(
      tristate: true,
      value: allSelected ? true : (anySelected ? null : false),
      onChanged: (_) {
        final next = !allSelected;
        if (table.onSelectAll case final selectAll?) {
          selectAll(next);
        } else {
          for (final row in rows) {
            if (row.selected != next) {
              row.onSelectChanged!(next);
            }
          }
        }
      },
    );
  }

  Widget _heading(BuildContext context, int index) {
    final column = table.columns[index];
    final sorted = table.sortColumnIndex == index;
    final label = DefaultTextStyle.merge(
      style:
          table.headingTextStyle ??
          const TextStyle(
            fontWeight: FontWeight.w600,
          ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment:
            column.headingRowAlignment ?? MainAxisAlignment.start,
        children: [
          Flexible(
            child: column.label,
          ),
          if (sorted || table.sortIconBuilder != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 6,
              ),
              child:
                  table.sortIconBuilder?.call(
                    context,
                    table.sortAscending,
                    sorted,
                  ) ??
                  Text(table.sortAscending ? '↑' : '↓'),
            ),
        ],
      ),
    );

    return _tableCell(
      minimumHeight: table.headingRowHeight ?? 44,
      numeric: column.numeric,
      child: column.onSort == null
          ? label
          : Semantics(
              button: true,
              label: column.tooltip,
              child: cupertino.CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => column.onSort!(
                  index,
                  !sorted || !table.sortAscending,
                ),
                child: label,
              ),
            ),
    );
  }

  BoxDecoration? _rowDecoration(BuildContext context, material.DataRow row) {
    final states = <WidgetState>{if (row.selected) WidgetState.selected};
    final color =
        row.color?.resolve(states) ??
        table.dataRowColor?.resolve(states) ??
        (row.selected
            ? cupertino.CupertinoColors.tertiarySystemFill.resolveFrom(context)
            : null);
    return color == null
        ? null
        : BoxDecoration(
            color: color,
          );
  }

  Widget _cell(material.DataRow row, int index) {
    final cell = row.cells[index];
    final content = table.dataTextStyle == null
        ? cell.child
        : DefaultTextStyle.merge(
            style: table.dataTextStyle!,
            child: cell.child,
          );
    final select = row.onSelectChanged;
    final onTap =
        cell.onTap ?? (select == null ? null : () => select(!row.selected));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onTapDown: cell.onTapDown,
      onTapCancel: cell.onTapCancel,
      onDoubleTap: cell.onDoubleTap,
      onLongPress: cell.onLongPress ?? row.onLongPress,
      child: Semantics(
        selected: row.selected,
        child: _tableCell(
          minimumHeight: table.dataRowMinHeight ?? 44,
          numeric: table.columns[index].numeric,
          child: content,
        ),
      ),
    );
  }

  Widget _tableCell({
    required double minimumHeight,
    required bool numeric,
    required Widget child,
  }) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: minimumHeight,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: table.horizontalMargin ?? 12,
          vertical: 4,
        ),
        child: Align(
          alignment: numeric
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          widthFactor: 1,
          child: child,
        ),
      ),
    );
  }
}

class _CupertinoPaginatedDataTable extends material.PaginatedDataTable {
  _CupertinoPaginatedDataTable(material.PaginatedDataTable source)
    : super(
        key: source.key,
        header: source.header,
        actions: source.actions,
        columns: source.columns,
        sortColumnIndex: source.sortColumnIndex,
        sortAscending: source.sortAscending,
        onSelectAll: source.onSelectAll,
        dataRowMinHeight: source.dataRowMinHeight,
        dataRowMaxHeight: source.dataRowMaxHeight,
        headingRowHeight: source.headingRowHeight,
        horizontalMargin: source.horizontalMargin,
        columnSpacing: source.columnSpacing,
        showCheckboxColumn: source.showCheckboxColumn,
        showFirstLastButtons: source.showFirstLastButtons,
        initialFirstRowIndex: source.initialFirstRowIndex,
        onPageChanged: source.onPageChanged,
        rowsPerPage: source.rowsPerPage,
        availableRowsPerPage: source.availableRowsPerPage,
        onRowsPerPageChanged: source.onRowsPerPageChanged,
        dragStartBehavior: source.dragStartBehavior,
        arrowHeadColor: source.arrowHeadColor,
        source: source.source,
        checkboxHorizontalMargin: source.checkboxHorizontalMargin,
        controller: source.controller,
        primary: source.primary,
        headingRowColor: source.headingRowColor,
        dividerThickness: source.dividerThickness,
        showEmptyRows: source.showEmptyRows,
        sortIconBuilder: source.sortIconBuilder,
      );

  @override
  material.PaginatedDataTableState createState() => _CupertinoPagedTableState();
}

class _CupertinoPagedTableState extends material.PaginatedDataTableState {
  final _rows = <int, material.DataRow?>{};
  late int _first;

  @override
  void initState() {
    super.initState();
    _first =
        PageStorage.maybeOf(context)?.readState(context) as int? ??
        widget.initialFirstRowIndex ??
        0;
    widget.source.addListener(_invalidateRows);
  }

  @override
  void didUpdateWidget(material.PaginatedDataTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source != widget.source) {
      oldWidget.source.removeListener(_invalidateRows);
      widget.source.addListener(_invalidateRows);
      _invalidateRows();
    }
  }

  @override
  void reassemble() {
    super.reassemble();
    _invalidateRows();
  }

  @override
  void dispose() {
    widget.source.removeListener(_invalidateRows);
    super.dispose();
  }

  void _invalidateRows() => _rows.clear();

  @override
  void pageTo(int rowIndex) {
    final pageStart =
        (math.max(rowIndex, 0) ~/ widget.rowsPerPage) * widget.rowsPerPage;
    if (pageStart == _first) {
      return;
    }
    setState(() => _first = pageStart);
    PageStorage.maybeOf(context)?.writeState(context, pageStart);
    widget.onPageChanged?.call(pageStart);
  }

  @override
  Widget build(BuildContext context) {
    final strings =
        Localizations.of<material.MaterialLocalizations>(
          context,
          material.MaterialLocalizations,
        ) ??
        const material.DefaultMaterialLocalizations();
    final data = widget.source;
    final end = _first + widget.rowsPerPage;
    final hasPrevious = _first > 0;
    final hasNext = data.isRowCountApproximate || end < data.rowCount;
    final actions = widget.actions ?? const <Widget>[];
    final header = widget.header == null || data.selectedRowCount == 0
        ? widget.header
        : Text(strings.selectedRowCountTitle(data.selectedRowCount));
    final rows = <material.DataRow>[];
    var loadingShown = false;
    for (var index = _first; index < end; index++) {
      final eligible = index < data.rowCount || data.isRowCountApproximate;
      final row = eligible
          ? _rows.putIfAbsent(
              index,
              () => data.getRow(index),
            )
          : null;
      if (row != null) {
        rows.add(row);
      } else if (eligible && !loadingShown) {
        loadingShown = true;
        rows.add(
          _placeholderRow(
            index,
            loading: true,
          ),
        );
      } else if (widget.showEmptyRows) {
        rows.add(_placeholderRow(index));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (header != null || actions.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              12,
              0,
              12,
              8,
            ),
            child: Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [?header, ...actions],
            ),
          ),
        _CupertinoDataTable(
          controller: widget.controller,
          primary: widget.primary,
          dragStartBehavior: widget.dragStartBehavior,
          table: material.DataTable(
            columns: widget.columns,
            rows: rows,
            sortColumnIndex: widget.sortColumnIndex,
            sortAscending: widget.sortAscending,
            sortIconBuilder: widget.sortIconBuilder,
            onSelectAll: widget.onSelectAll,
            dataRowMinHeight: widget.dataRowMinHeight,
            dataRowMaxHeight: widget.dataRowMaxHeight,
            headingRowHeight: widget.headingRowHeight,
            horizontalMargin: widget.horizontalMargin,
            columnSpacing: widget.columnSpacing,
            showCheckboxColumn: widget.showCheckboxColumn,
            checkboxHorizontalMargin: widget.checkboxHorizontalMargin,
            headingRowColor: widget.headingRowColor,
            dividerThickness: widget.dividerThickness,
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            12,
            6,
            12,
            0,
          ),
          child: Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            children: [
              if (widget.onRowsPerPageChanged != null)
                cupertino.CupertinoButton(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                  ),
                  onPressed: () => _selectRowsPerPage(context, strings),
                  child: Text(
                    '${strings.rowsPerPageTitle} ${strings.formatDecimal(widget.rowsPerPage)}',
                  ),
                ),
              Text(
                strings.pageRowsInfoTitle(
                  data.rowCount == 0 ? 0 : _first + 1,
                  math.min(end, data.rowCount),
                  data.rowCount,
                  data.isRowCountApproximate,
                ),
              ),
              if (widget.showFirstLastButtons)
                _pageButton(
                  strings.firstPageTooltip,
                  const Text('«'),
                  hasPrevious ? () => pageTo(0) : null,
                ),
              _pageButton(
                strings.previousPageTooltip,
                const Text('‹'),
                hasPrevious ? () => pageTo(_first - widget.rowsPerPage) : null,
              ),
              _pageButton(
                strings.nextPageTooltip,
                const Text('›'),
                hasNext ? () => pageTo(end) : null,
              ),
              if (widget.showFirstLastButtons)
                _pageButton(
                  strings.lastPageTooltip,
                  const Text('»'),
                  hasNext && data.rowCount > 0
                      ? () => pageTo(data.rowCount - 1)
                      : null,
                ),
            ],
          ),
        ),
      ],
    );
  }

  material.DataRow _placeholderRow(
    int index, {
    bool loading = false,
  }) {
    return material.DataRow.byIndex(
      index: index,
      cells: [
        for (var column = 0; column < widget.columns.length; column++)
          if (loading && column == 0)
            const material.DataCell(cupertino.CupertinoActivityIndicator())
          else
            material.DataCell.empty,
      ],
    );
  }

  Widget _pageButton(
    String label,
    Widget icon,
    VoidCallback? onPressed,
  ) {
    return Semantics(
      label: label,
      child: cupertino.CupertinoButton(
        onPressed: onPressed,
        foregroundColor: widget.arrowHeadColor,
        padding: EdgeInsets.zero,
        child: ExcludeSemantics(
          child: Directionality.of(context) == TextDirection.rtl
              ? Transform.flip(
                  flipX: true,
                  child: icon,
                )
              : icon,
        ),
      ),
    );
  }

  Future<void> _selectRowsPerPage(
    BuildContext context,
    material.MaterialLocalizations strings,
  ) async {
    final size = await showJobsActionSheet<int>(
      context: context,
      builder: (sheetContext) => cupertino.CupertinoActionSheet(
        title: Text(strings.rowsPerPageTitle),
        actions: [
          for (final count in widget.availableRowsPerPage)
            if (count <= widget.source.rowCount || count == widget.rowsPerPage)
              cupertino.CupertinoActionSheetAction(
                isDefaultAction: count == widget.rowsPerPage,
                onPressed: () => Navigator.pop(sheetContext, count),
                child: Text(strings.formatDecimal(count)),
              ),
        ],
        cancelButton: cupertino.CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(sheetContext),
          child: Text(strings.cancelButtonLabel),
        ),
      ),
    );
    if (mounted && size != null) {
      widget.onRowsPerPageChanged?.call(size);
    }
  }
}
