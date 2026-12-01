part of 'demo_hub_app.dart';

const _homeToolbarHeight = 46.0;
const _homeMenuEndPadding = 16.0;
const _homeMenuButtonHeight = 44.0;
const _homeLogo = 'assets/Images/jobs-home-icon.png';
const _homeEntryGlyphs = {
  'parity-micro-bridge': JobsIconfontGlyph.iPhone,
  'session-isolation': JobsIconfontGlyph.switcher,
  'parity-mpaas': JobsIconfontGlyph.component,
  'parity-sandbox': JobsIconfontGlyph.verified,
  'parity-pwa': JobsIconfontGlyph.direction,
  'ui-parity-28': JobsIconfontGlyph.component,
  'platform-scenes': JobsIconfontGlyph.switcher,
};

TextStyle? _homeTextStyle(BuildContext context, TextStyle? style) =>
    Theme.of(context).platform == TargetPlatform.iOS
    ? style?.copyWith(fontFamily: 'Helvetica Neue')
    : style;

class _HomeNavigationTitle extends StatelessWidget {
  const _HomeNavigationTitle();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: Image.asset(
                _homeLogo,
                key: const ValueKey('home-jobs-icon'),
                width: 20,
                height: 20,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                tr(context, '功能实验室'),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: _homeTextStyle(
                  context,
                  TextStyle(
                    color: colors.onSurface,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    height: 1.15,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 1),
        Text(
          'JobsFlutterBaseConfigDemo',
          key: const ValueKey('home-project-source'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _homeTextStyle(
            context,
            TextStyle(fontSize: 10, color: colors.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _HomeNavigationButton extends StatelessWidget {
  const _HomeNavigationButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.buttonKey,
    this.expanded = false,
    this.isDrawer = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final Key? buttonKey;
  final bool expanded;
  final bool isDrawer;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const radius = BorderRadius.all(Radius.circular(24));
    return Center(
      child: Semantics(
        expanded: expanded,
        child: Tooltip(
          message: tooltip,
          child: Material(
            color: JobsDemoColors.homeBackground(context),
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: colors.outlineVariant, width: .5),
            ),
            child: InkWell(
              borderRadius: radius,
              onTap: onPressed,
              child: SizedBox(
                key: buttonKey,
                width: isDrawer ? 60 : 54,
                height: _homeMenuButtonHeight,
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: expanded && isDrawer
                          ? colors.surfaceContainerHighest
                          : Colors.transparent,
                      borderRadius: radius,
                    ),
                    child: SizedBox(
                      width: isDrawer ? 50 : 44,
                      height: 34,
                      child: Icon(icon, size: 24, color: colors.onSurface),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

typedef _HomeMenuAction = ({IconData icon, String label, VoidCallback? onTap});

class _HomeFunctionMenu extends StatelessWidget {
  const _HomeFunctionMenu({required this.actions, required this.dismiss});

  final List<_HomeMenuAction> actions;
  final VoidCallback dismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textStyle = _homeTextStyle(
      context,
      theme.textTheme.bodyLarge!.copyWith(fontSize: 16),
    )!;
    final dark = theme.brightness == Brightness.dark;
    final media = MediaQuery.of(context);
    final painter = TextPainter(
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: media.textScaler,
      locale: Localizations.maybeLocaleOf(context),
    );
    var width = 112.0;
    for (final action in actions) {
      painter.text = TextSpan(text: action.label, style: textStyle);
      painter.layout();
      width = math.max(width, painter.width.ceilToDouble() + 84);
    }
    painter.dispose();
    final maximumWidth = math.max(
      0.0,
      media.size.width - media.padding.horizontal - 32,
    );
    final maximumHeight = math.max(
      0.0,
      media.size.height - media.padding.vertical - _homeToolbarHeight,
    );

    final trailingInset = Directionality.of(context) == TextDirection.rtl
        ? media.padding.left
        : media.padding.right;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Stack(
        children: [
          Positioned.fill(
            child: ModalBarrier(
              dismissible: true,
              onDismiss: dismiss,
              semanticsLabel: tr(context, '关闭'),
            ),
          ),
          PositionedDirectional(
            end: trailingInset + _homeMenuEndPadding,
            top:
                media.padding.top +
                (_homeToolbarHeight + _homeMenuButtonHeight) / 2 +
                4,
            child: Material(
              key: const ValueKey('hub-function-panel'),
              color: dark ? const Color(0xFF232C28) : const Color(0xFFE8EFEB),
              shadowColor: dark ? Colors.black54 : Colors.black38,
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: colors.outlineVariant, width: .5),
              ),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: maximumHeight,
                  maxWidth: maximumWidth,
                ),
                child: SizedBox(
                  width: math.min(width, maximumWidth),
                  child: SingleChildScrollView(
                    primary: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final action in actions)
                          Semantics(
                            button: true,
                            enabled: action.onTap != null,
                            label: action.label,
                            onTap: action.onTap,
                            child: ExcludeSemantics(
                              child: InkWell(
                                onTap: action.onTap,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: 48,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 17,
                                      vertical: 6,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          action.icon,
                                          color: colors.onSurface,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            action.label,
                                            style: textStyle.copyWith(
                                              color: action.onTap == null
                                                  ? colors.onSurfaceVariant
                                                  : colors.onSurface,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeGroupHeader extends StatelessWidget {
  const _HomeGroupHeader({
    required this.group,
    required this.index,
    required this.count,
    required this.collapsed,
    required this.onToggle,
  });

  final String group;
  final int index;
  final int count;
  final bool collapsed;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final blue = theme.brightness == Brightness.dark
        ? const Color(0xFF63AEFF)
        : const Color(0xFF007AFF);
    final heading = Semantics(
      expanded: onToggle == null ? null : !collapsed,
      child: ListTile(
        key: ValueKey('group-toggle-$group'),
        minTileHeight: 64,
        minVerticalPadding: 10,
        minLeadingWidth: 22,
        horizontalTitleGap: 8,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        leading: ExcludeSemantics(
          child: SizedBox.square(
            dimension: 22,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: blue),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  textScaler: TextScaler.noScaling,
                  style: _homeTextStyle(
                    context,
                    TextStyle(
                      color: blue,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: Text(
                tr(context, switch (group) {
                  '@pinned' => '置顶',
                  '@recent' => '最近使用',
                  _ => group,
                }),
              ),
            ),
            const SizedBox(width: 8),
            Text('($count)'),
          ],
        ),
        titleTextStyle: _homeTextStyle(
          context,
          theme.textTheme.titleMedium?.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: colors.onSurface,
          ),
        ),
        subtitle: Text(
          '$count Demo · ${tr(context, collapsed ? '点击展开' : '已展开')}',
        ),
        subtitleTextStyle: _homeTextStyle(
          context,
          theme.textTheme.bodySmall?.copyWith(
            fontSize: 13,
            color: colors.onSurfaceVariant,
          ),
        ),
        trailing: onToggle == null
            ? null
            : AnimatedRotation(
                turns: collapsed ? 0 : .25,
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                child: Icon(
                  CupertinoIcons.chevron_right,
                  size: 15,
                  color: colors.onSurfaceVariant,
                ),
              ),
        onTap: onToggle,
      ),
    );
    if (group.startsWith('@')) return heading;
    return ReorderableDelayedDragStartListener(
      index: index,
      key: ValueKey('group-reorder-$group'),
      child: heading,
    );
  }
}
