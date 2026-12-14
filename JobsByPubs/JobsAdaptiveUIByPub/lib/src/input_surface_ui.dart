import 'dart:async';
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'collection_ui.dart';
import 'control_ui.dart';
import 'platform.dart';

// 作用：适配搜索栏、搜索建议界面和搜索控制器。

extension MaterialSearchBarUi on material.SearchBar {
  Widget get ui => useCupertinoUi
      ? _CupertinoSearchBar(
          source: this,
        )
      : this;
}

class _CupertinoSearchBar extends StatefulWidget {
  _CupertinoSearchBar({required this.source})
    : super(
        key: source.key,
      );

  final material.SearchBar source;

  @override
  State<_CupertinoSearchBar> createState() => _CupertinoSearchBarState();
}

class _CupertinoSearchBarState extends State<_CupertinoSearchBar> {
  FocusNode? _ownedFocus;
  bool _hovered = false;

  FocusNode get _focus =>
      widget.source.focusNode ?? (_ownedFocus ??= FocusNode());

  @override
  void dispose() {
    _ownedFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    final focus = _focus;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: ListenableBuilder(
        listenable: focus,
        builder: (context, _) {
          final states = {
            if (!source.enabled) WidgetState.disabled,
            if (focus.hasFocus) WidgetState.focused,
            if (_hovered) WidgetState.hovered,
          };
          final theme = cupertino.CupertinoTheme.of(context);
          final systemFill = cupertino.CupertinoColors.tertiarySystemFill
              .resolveFrom(context);
          final base = source.backgroundColor?.resolve(states) ?? systemFill;
          final overlay = source.overlayColor?.resolve(states);
          final background = overlay == null
              ? base
              : Color.alphaBlend(
                  cupertino.CupertinoDynamicColor.resolve(overlay, context),
                  cupertino.CupertinoDynamicColor.resolve(base, context),
                );
          final elevation = source.elevation?.resolve(states) ?? 0;
          final shadow = source.shadowColor?.resolve(states);
          final side = source.side?.resolve(states);
          final shape =
              source.shape?.resolve(states) ??
              const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(9)),
              );
          final trailing = source.trailing?.toList(
            growable: false,
          );
          final menuBuilder = source.contextMenuBuilder;
          final defaultBuilder = const material.SearchBar().contextMenuBuilder;
          final field = _CupertinoSearchField(
            controller: source.controller,
            focusNode: focus,
            enabled: source.enabled,
            autofocus: source.autoFocus,
            readOnly: source.readOnly,
            placeholder: source.hintText,
            placeholderStyle: source.hintStyle?.resolve(states),
            style: source.textStyle?.resolve(states),
            prefix: source.leading,
            suffix: trailing == null || trailing.isEmpty
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: trailing.map(_adaptSearchChild).toList(),
                  ),
            padding: source.padding?.resolve(states),
            textCapitalization:
                source.textCapitalization ?? TextCapitalization.none,
            textInputAction: source.textInputAction,
            keyboardType: source.keyboardType,
            scrollPadding: source.scrollPadding,
            smartDashesType: source.smartDashesType,
            smartQuotesType: source.smartQuotesType,
            contextMenuBuilder: menuBuilder == defaultBuilder
                ? const cupertino.CupertinoTextField().contextMenuBuilder
                : menuBuilder,
            onTap: source.onTap,
            onTapOutside: source.onTapOutside,
            onChanged: source.onChanged,
            onSubmitted: source.onSubmitted,
          );

          Widget result = DecoratedBox(
            decoration: ShapeDecoration(
              color: cupertino.CupertinoDynamicColor.resolve(
                background,
                context,
              ),
              shape: side == null
                  ? shape
                  : shape.copyWith(
                      side: side,
                    ),
              shadows: elevation <= 0
                  ? null
                  : [
                      BoxShadow(
                        color:
                            shadow ??
                            theme.barBackgroundColor.withValues(
                              alpha: 0.5,
                            ),
                        blurRadius: elevation,
                        offset: Offset(
                          0,
                          elevation / 2,
                        ),
                      ),
                    ],
            ),
            child: field,
          );
          if (source.constraints case final constraints?) {
            result = ConstrainedBox(
              constraints: constraints,
              child: result,
            );
          }
          return result;
        },
      ),
    );
  }
}

class _CupertinoSearchField extends StatelessWidget {
  const _CupertinoSearchField({
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.autofocus = false,
    this.readOnly = false,
    this.placeholder,
    this.placeholderStyle,
    this.style,
    this.prefix,
    this.suffix,
    this.padding,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.keyboardType,
    this.scrollPadding = const EdgeInsets.all(20),
    this.smartDashesType,
    this.smartQuotesType,
    this.contextMenuBuilder,
    this.onTap,
    this.onTapOutside,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool enabled;
  final bool autofocus;
  final bool readOnly;
  final String? placeholder;
  final TextStyle? placeholderStyle;
  final TextStyle? style;
  final Widget? prefix;
  final Widget? suffix;
  final EdgeInsetsGeometry? padding;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final TextInputType? keyboardType;
  final EdgeInsets scrollPadding;
  final SmartDashesType? smartDashesType;
  final SmartQuotesType? smartQuotesType;
  final EditableTextContextMenuBuilder? contextMenuBuilder;
  final VoidCallback? onTap;
  final TapRegionCallback? onTapOutside;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final translations = cupertino.CupertinoLocalizations.of(context);
    return cupertino.CupertinoTextField.borderless(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      autofocus: autofocus,
      readOnly: readOnly,
      placeholder: placeholder ?? translations.searchTextFieldPlaceholderLabel,
      placeholderStyle:
          placeholderStyle ??
          TextStyle(
            color: cupertino.CupertinoColors.placeholderText.resolveFrom(
              context,
            ),
          ),
      style: style,
      prefix: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: 8,
          end: 4,
        ),
        child: IconTheme.merge(
          data: IconThemeData(
            color: cupertino.CupertinoColors.secondaryLabel.resolveFrom(
              context,
            ),
            size: 18,
          ),
          child: prefix == null
              ? const Icon(cupertino.CupertinoIcons.search)
              : _adaptSearchChild(prefix!),
        ),
      ),
      suffix: suffix,
      clearButtonMode: suffix == null && !readOnly && enabled
          ? cupertino.OverlayVisibilityMode.editing
          : cupertino.OverlayVisibilityMode.never,
      padding:
          padding ??
          const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 10,
          ),
      textCapitalization: textCapitalization,
      textInputAction: textInputAction ?? TextInputAction.search,
      keyboardType: keyboardType,
      scrollPadding: scrollPadding,
      smartDashesType: smartDashesType,
      smartQuotesType: smartQuotesType,
      contextMenuBuilder: contextMenuBuilder,
      onTap: onTap,
      onTapOutside: onTapOutside,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    );
  }
}

Widget _adaptSearchChild(Widget widget) => switch (widget) {
  material.SearchBar() => widget.ui,
  material.TextField() => widget.ui,
  material.IconButton() => widget.ui,
  material.ButtonStyleButton() => widget.ui,
  material.ListTile() => widget.ui,
  Icon(
    icon: material.Icons.search,
  ) =>
    const Icon(
      cupertino.CupertinoIcons.search,
    ),
  _ => widget,
};

/// Allows app code to open and close either the Cupertino search view or its
/// Material counterpart through the same external controller.
class JobsAdaptiveSearchController extends material.SearchController {
  _CupertinoSearchAnchorState? _cupertinoAnchor;

  @override
  bool get isAttached => _cupertinoAnchor != null || super.isAttached;

  @override
  bool get isOpen => _cupertinoAnchor?.isOpen ?? super.isOpen;

  @override
  void openView() {
    final anchor = _cupertinoAnchor;
    if (anchor == null) {
      super.openView();
      return;
    }
    anchor.open();
  }

  @override
  void closeView(String? selectedText) {
    final anchor = _cupertinoAnchor;
    if (anchor == null) {
      super.closeView(selectedText);
      return;
    }
    anchor.close(selectedText);
  }
}

extension MaterialSearchAnchorUi on material.SearchAnchor {
  Widget get ui {
    if (!useCupertinoUi) return this;
    final controller = searchController;
    if (controller != null && controller is! JobsAdaptiveSearchController) {
      return _materialSearchControllerBridge(this);
    }
    return _CupertinoSearchAnchor(
      source: this,
    );
  }
}

material.SearchAnchor _materialSearchControllerBridge(
  material.SearchAnchor source,
) => material.SearchAnchor(
  key: source.key,
  searchController: source.searchController,
  builder: (context, controller) =>
      _adaptSearchChild(source.builder(context, controller)),
  suggestionsBuilder: source.suggestionsBuilder,
  isFullScreen: source.isFullScreen,
  viewBuilder: source.viewBuilder,
  viewLeading: source.viewLeading,
  viewTrailing: source.viewTrailing,
  viewHintText: source.viewHintText,
  viewBackgroundColor: source.viewBackgroundColor,
  viewElevation: source.viewElevation,
  viewSurfaceTintColor: source.viewSurfaceTintColor,
  viewSide: source.viewSide,
  viewShape: source.viewShape,
  viewBarPadding: source.viewBarPadding,
  headerHeight: source.headerHeight,
  headerTextStyle: source.headerTextStyle,
  headerHintStyle: source.headerHintStyle,
  dividerColor: source.dividerColor,
  viewConstraints: source.viewConstraints,
  viewPadding: source.viewPadding,
  shrinkWrap: source.shrinkWrap,
  textCapitalization: source.textCapitalization,
  viewOnChanged: source.viewOnChanged,
  viewOnSubmitted: source.viewOnSubmitted,
  viewOnClose: source.viewOnClose,
  viewOnOpen: source.viewOnOpen,
  textInputAction: source.textInputAction,
  keyboardType: source.keyboardType,
  enabled: source.enabled,
  smartDashesType: source.smartDashesType,
  smartQuotesType: source.smartQuotesType,
  enableTapHandling: source.enableTapHandling,
);

class _CupertinoSearchAnchor extends StatefulWidget {
  _CupertinoSearchAnchor({required this.source})
    : super(
        key: source.key,
      );

  final material.SearchAnchor source;

  @override
  State<_CupertinoSearchAnchor> createState() => _CupertinoSearchAnchorState();
}

class _CupertinoSearchAnchorState extends State<_CupertinoSearchAnchor> {
  JobsAdaptiveSearchController? _ownedController;
  late JobsAdaptiveSearchController _controller;
  Route<void>? _route;

  bool get isOpen => _route != null;

  @override
  void initState() {
    super.initState();
    _attachController();
  }

  void _attachController() {
    _controller =
        widget.source.searchController as JobsAdaptiveSearchController? ??
        (_ownedController ??= JobsAdaptiveSearchController());
    _controller._cupertinoAnchor = this;
  }

  void _detachController() {
    if (identical(
      _controller._cupertinoAnchor,
      this,
    )) {
      _controller._cupertinoAnchor = null;
    }
  }

  @override
  void didUpdateWidget(covariant _CupertinoSearchAnchor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(
      oldWidget.source.searchController,
      widget.source.searchController,
    )) {
      _removeRoute();
      _detachController();
      _attachController();
    }
  }

  void _removeRoute({VoidCallback? afterRemoval}) {
    final route = _route;
    _route = null;
    if (route?.navigator case final navigator?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (navigator.mounted && route!.isActive) navigator.removeRoute(route);
        afterRemoval?.call();
      });
    } else {
      afterRemoval?.call();
    }
  }

  @override
  void dispose() {
    _detachController();
    _removeRoute(
      afterRemoval: _ownedController?.dispose,
    );
    super.dispose();
  }

  void open() {
    final source = widget.source;
    if (isOpen || !source.enabled || !mounted) return;
    final controller = _controller;
    final fullScreen = source.isFullScreen ?? true;
    final navigator = Navigator.of(context);
    final themes = InheritedTheme.capture(
      from: context,
      to: navigator.context,
    );
    Widget buildView(BuildContext context) {
      final content = _CupertinoSearchView(
        source: source,
        controller: controller,
      );
      if (fullScreen) {
        return themes.wrap(content);
      }
      return themes.wrap(
        FractionallySizedBox(
          heightFactor: 0.65,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(14),
            ),
            child: content,
          ),
        ),
      );
    }

    final Route<void> route = fullScreen
        ? cupertino.CupertinoPageRoute<void>(
            builder: buildView,
            fullscreenDialog: true,
          )
        : cupertino.CupertinoModalPopupRoute<void>(
            builder: buildView,
            semanticsDismissible: true,
          );
    setState(() => _route = route);
    final release = navigator.push(route);
    source.viewOnOpen?.call();
    unawaited(
      release.whenComplete(() {
        if (mounted && identical(_route, route)) {
          setState(() => _route = null);
        }
        source.viewOnClose?.call();
      }),
    );
  }

  void close(String? selectedText) {
    final route = _route;
    final navigator = route?.navigator;
    if (route == null || navigator == null || !route.isActive) return;
    if (selectedText != null) {
      _controller.value = TextEditingValue(
        text: selectedText,
      );
    }
    if (route.isCurrent) {
      navigator.pop();
    } else {
      navigator.removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    final anchor = _adaptSearchChild(source.builder(context, _controller));
    return Opacity(
      opacity: isOpen ? 0 : (source.enabled ? 1 : 0.38),
      child: IgnorePointer(
        ignoring: isOpen || !source.enabled,
        child: source.enableTapHandling
            ? GestureDetector(
                onTap: open,
                child: anchor,
              )
            : anchor,
      ),
    );
  }
}

class _CupertinoSearchView extends StatefulWidget {
  const _CupertinoSearchView({
    required this.source,
    required this.controller,
  });

  final material.SearchAnchor source;
  final JobsAdaptiveSearchController controller;

  @override
  State<_CupertinoSearchView> createState() => _CupertinoSearchViewState();
}

class _CupertinoSearchViewState extends State<_CupertinoSearchView> {
  String? _query;
  int _generation = 0;
  List<Widget> _suggestions = const [];

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _handleChange();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleChange);
    super.dispose();
  }

  void _handleChange() {
    final text = widget.controller.text;
    if (_query == text) return;
    _query = text;
    unawaited(_updateSuggestions(++_generation));
  }

  Future<void> _updateSuggestions(int generation) async {
    try {
      final result = await widget.source.suggestionsBuilder(
        context,
        widget.controller,
      );
      if (mounted && generation == _generation) {
        final suggestions = result
            .map(_adaptSearchChild)
            .toList(
              growable: false,
            );
        setState(() => _suggestions = suggestions);
      }
    } catch (error, stack) {
      if (mounted && generation == _generation) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'jobs_adaptive_ui',
            context: ErrorDescription('while loading search suggestions'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    final cancelLabel = cupertino.CupertinoLocalizations.of(context)
        .cancelButtonLabel;
    final leading = source.viewLeading;
    Widget header = Row(
      spacing: 8,
      children: [
        if (leading != null) _adaptSearchChild(leading),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: cupertino.CupertinoColors.tertiarySystemFill.resolveFrom(
                context,
              ),
              borderRadius: BorderRadius.circular(9),
            ),
            child: _CupertinoSearchField(
              controller: widget.controller,
              autofocus: true,
              placeholder: source.viewHintText,
              placeholderStyle: source.headerHintStyle,
              style: source.headerTextStyle,
              keyboardType: source.keyboardType,
              textCapitalization:
                  source.textCapitalization ?? TextCapitalization.none,
              textInputAction: source.textInputAction,
              smartDashesType: source.smartDashesType,
              smartQuotesType: source.smartQuotesType,
              contextMenuBuilder:
                  const cupertino.CupertinoTextField().contextMenuBuilder,
              onChanged: source.viewOnChanged,
              onSubmitted: source.viewOnSubmitted,
            ),
          ),
        ),
        ...?source.viewTrailing?.map(_adaptSearchChild),
        if (leading == null)
          cupertino.CupertinoButton(
            sizeStyle: cupertino.CupertinoButtonSize.small,
            padding: const EdgeInsets.all(8),
            onPressed: () => widget.controller.closeView(null),
            child: Text(cancelLabel),
          ),
      ],
    );
    if (source.headerHeight case final height?) {
      header = ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: height,
        ),
        child: header,
      );
    }
    final buildSuggestions = source.viewBuilder;
    final suggestions = buildSuggestions == null
        ? ListView(
            padding: source.viewPadding ?? EdgeInsets.zero,
            shrinkWrap: source.shrinkWrap ?? false,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: _suggestions,
          )
        : buildSuggestions(_suggestions);
    final content = SafeArea(
      bottom: source.isFullScreen == false,
      child: Column(
        children: [
          Padding(
            padding:
                source.viewBarPadding ??
                const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
            child: header,
          ),
          if (source.dividerColor case final color?)
            SizedBox(
              height: 1,
              child: ColoredBox(
                color: color,
              ),
            ),
          Expanded(
            child: suggestions,
          ),
        ],
      ),
    );
    return cupertino.CupertinoPageScaffold(
      backgroundColor: source.viewBackgroundColor,
      child: source.viewConstraints == null
          ? content
          : Center(
              child: ConstrainedBox(
                constraints: source.viewConstraints!,
                child: content,
              ),
            ),
    );
  }
}
