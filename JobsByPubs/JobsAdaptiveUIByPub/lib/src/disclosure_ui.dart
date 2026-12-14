import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';

// 作用：适配可展开列表项和长按上下文菜单。

extension ExpansionTileUi on material.ExpansionTile {
  /// Uses an iOS list header while keeping the expansion controller and body.
  /// Header interaction uses Cupertino feedback and its own control states.
  Widget get ui => useCupertinoUi ? _CupertinoDisclosure(this) : this;
}

extension CupertinoExpansionTileUi on cupertino.CupertinoExpansionTile {
  /// Uses Material expansion motion and keeps the body mounted when closed.
  Widget get ui {
    if (!useMaterialUi) {
      return this;
    }
    return material.ExpansionTile(
      key: key,
      title: title,
      controller: controller,
      maintainState: true,
      children: [child],
    );
  }
}

class _CupertinoDisclosure extends StatefulWidget {
  _CupertinoDisclosure(this.source)
    : super(
        key: source.key,
      );

  final material.ExpansionTile source;

  @override
  State<_CupertinoDisclosure> createState() => _CupertinoDisclosureState();
}

class _CupertinoDisclosureState extends State<_CupertinoDisclosure> {
  late ExpansibleController _controller;

  @override
  void initState() {
    super.initState();
    final source = widget.source;
    _controller = source.controller ?? ExpansibleController();
    if (source.initiallyExpanded) {
      _controller.expand();
    }
    _controller.addListener(_reportExpansion);
  }

  @override
  void didUpdateWidget(covariant _CupertinoDisclosure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.source.controller == oldWidget.source.controller) {
      return;
    }
    _controller.removeListener(_reportExpansion);
    if (oldWidget.source.controller == null) {
      _controller.dispose();
    }
    _controller = widget.source.controller ?? ExpansibleController();
    _controller.addListener(_reportExpansion);
  }

  @override
  void dispose() {
    _controller.removeListener(_reportExpansion);
    if (widget.source.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _reportExpansion() {
    widget.source.onExpansionChanged?.call(_controller.isExpanded);
  }

  Widget _header(BuildContext context, Animation<double> animation) {
    final source = widget.source;
    final theme = material.ExpansionTileTheme.of(context);
    final expanded = _controller.isExpanded;
    final textColor = expanded
        ? source.textColor ?? theme.textColor
        : source.collapsedTextColor ?? theme.collapsedTextColor;
    final iconColor = expanded
        ? source.iconColor ?? theme.iconColor
        : source.collapsedIconColor ?? theme.collapsedIconColor;
    final localizations = cupertino.CupertinoLocalizations.of(context);
    final tapHint = expanded
        ? localizations.expansionTileExpandedTapHint
        : localizations.expansionTileCollapsedTapHint;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final arrow = RotationTransition(
      turns: animation.drive(
        Tween(
          begin: 0.0,
          end: isRtl ? -0.25 : 0.25,
        ),
      ),
      child: Transform.flip(
        flipX: isRtl,
        child: Icon(
          cupertino.CupertinoIcons.right_chevron,
          size: 16,
          color: iconColor ?? cupertino.CupertinoTheme.of(context).primaryColor,
        ),
      ),
    );
    final affinity =
        source.controlAffinity ??
        material.ListTileTheme.of(context).controlAffinity;
    final arrowLeading = affinity == material.ListTileControlAffinity.leading;
    final subtitle = source.subtitle;

    return Semantics(
      expanded: expanded,
      enabled: source.enabled,
      onTapHint: source.enabled ? tapHint : null,
      child: IconTheme.merge(
        data: IconThemeData(
          color: iconColor,
        ),
        child: cupertino.CupertinoListTile(
          title: _withTextColor(source.title, textColor),
          subtitle: subtitle == null
              ? null
              : _withTextColor(subtitle, textColor),
          leading: source.leading ?? (arrowLeading ? arrow : null),
          trailing:
              source.trailing ??
              (!arrowLeading && source.showTrailingIcon ? arrow : null),
          padding: source.tilePadding ?? theme.tilePadding,
          backgroundColorActivated: cupertino.CupertinoColors.transparent,
          onTap: !source.enabled
              ? null
              : expanded
              ? _controller.collapse
              : _controller.expand,
        ),
      ),
    );
  }

  Widget _withTextColor(Widget child, Color? color) {
    if (color == null) {
      return child;
    }
    return DefaultTextStyle.merge(
      style: TextStyle(
        color: color,
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    final theme = material.ExpansionTileTheme.of(context);

    return Expansible(
      controller: _controller,
      maintainState: source.maintainState,
      animationStyle:
          source.expansionAnimationStyle ??
          theme.expansionAnimationStyle ??
          const AnimationStyle(
            duration: Duration(
              milliseconds: 200,
            ),
            curve: Curves.easeInOut,
          ),
      headerBuilder: (context, animation) {
        final header = _header(context, animation);
        return ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: source.minTileHeight ?? 0,
          ),
          child: header,
        );
      },
      bodyBuilder: (context, animation) => Align(
        alignment:
            source.expandedAlignment ??
            theme.expandedAlignment ??
            Alignment.center,
        child: Padding(
          padding:
              source.childrenPadding ??
              theme.childrenPadding ??
              EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                source.expandedCrossAxisAlignment ?? CrossAxisAlignment.center,
            children: source.children,
          ),
        ),
      ),
      expansibleBuilder:
          (
            context,
            header,
            body,
            animation,
          ) {
            final background = Color.lerp(
              source.collapsedBackgroundColor ?? theme.collapsedBackgroundColor,
              source.backgroundColor ?? theme.backgroundColor,
              animation.value,
            );
            final collapsedShape =
                source.collapsedShape ?? theme.collapsedShape;
            final expandedShape = source.shape ?? theme.shape;
            final child = Column(
              mainAxisSize: MainAxisSize.min,
              children: [header, body],
            );

            if (collapsedShape == null && expandedShape == null) {
              return DecoratedBox(
                decoration: BoxDecoration(
                  color: background,
                ),
                child: child,
              );
            }
            final shape = ShapeBorder.lerp(
              collapsedShape ?? const RoundedRectangleBorder(),
              expandedShape ?? const RoundedRectangleBorder(),
              animation.value,
            )!;
            return Container(
              decoration: ShapeDecoration(
                color: background,
                shape: shape,
              ),
              clipBehavior:
                  source.clipBehavior ?? theme.clipBehavior ?? Clip.antiAlias,
              child: child,
            );
          },
    );
  }
}

extension CupertinoContextMenuUi on cupertino.CupertinoContextMenu {
  /// Uses an Android Material popup opened at the long-press position.
  /// Its preview stays inline, so an animated preview builder receives the
  /// closed state. Each action retains its original dismissal behavior.
  Widget get ui => useMaterialUi ? _MaterialContextMenu(this) : this;
}

class _MaterialContextMenu extends StatefulWidget {
  _MaterialContextMenu(this.source)
    : super(
        key: source.key,
      );

  final cupertino.CupertinoContextMenu source;

  @override
  State<_MaterialContextMenu> createState() => _MaterialContextMenuState();
}

class _MaterialContextMenuState extends State<_MaterialContextMenu> {
  bool _showing = false;

  Future<void> _show(Offset globalPosition) async {
    if (_showing || widget.source.actions.isEmpty) {
      return;
    }
    final source = widget.source;
    final navigator = Navigator.of(
      context,
      rootNavigator: true,
    );
    final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
    final anchor = overlay.globalToLocal(globalPosition);
    _showing = true;

    try {
      if (source.enableHapticFeedback) {
        HapticFeedback.heavyImpact();
      }
      await material.showMenu<void>(
        context: context,
        useRootNavigator: true,
        position: RelativeRect.fromSize(
          anchor & Size.zero,
          overlay.size,
        ),
        items: [
          for (final child in source.actions) _MaterialContextEntry(child),
        ],
      );
    } finally {
      _showing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPressStart: (details) => _show(details.globalPosition),
      child:
          source.child ??
          source.builder(
            context,
            const AlwaysStoppedAnimation<double>(0),
          ),
    );
  }
}

class _MaterialContextEntry extends material.PopupMenuEntry<Never> {
  const _MaterialContextEntry(this.source);

  final Widget source;

  @override
  double get height => 48;

  @override
  bool represents(Never? value) => false;

  @override
  State<_MaterialContextEntry> createState() => _MaterialContextEntryState();
}

class _MaterialContextEntryState extends State<_MaterialContextEntry> {
  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    if (source is! cupertino.CupertinoContextMenuAction ||
        source.runtimeType != cupertino.CupertinoContextMenuAction) {
      return widget.source;
    }

    final colors = material.Theme.of(context).colorScheme;
    final color = source.isDestructiveAction ? colors.error : null;
    final icon = source.trailingIcon;
    return material.ListTile(
      enabled: source.onPressed != null,
      onTap: source.onPressed,
      minTileHeight: widget.height,
      title: DefaultTextStyle.merge(
        style: TextStyle(
          fontWeight: source.isDefaultAction ? FontWeight.w600 : null,
          color: color,
        ),
        child: source.child,
      ),
      trailing: icon == null
          ? null
          : Icon(
              icon,
              color: color,
            ),
    );
  }
}
