part of 'demo_hub_app.dart';

// 作用：实现首页标题、工具栏和菜单导航组件。

const _homeToolbarHeight = 46.0;
const _homeMenuEndPadding = 16.0;
const _homeMenuButtonHeight = 44.0;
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
    ? style?.merge(AppFonts.helveticaNeue)
    : style;

class _HomeNavigationTitle extends StatelessWidget {
  const _HomeNavigationTitle();

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(demoScale.radius(5)),
              child: Image(
                image: AppImages.homeLogo,
                key: ValueKey('home-jobs-icon'),
                width: demoScale.width(20),
                height: demoScale.height(20),
                excludeFromSemantics: true,
              ),
            ),
            SizedBox(
              width: demoScale.width(5),
            ),
            Flexible(
              child: Text(
                tr(context, '功能实验室'),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: _homeTextStyle(
                  context,
                  AppTextStyles.text(
                    color: colors.onSurface,
                    fontSize: demoScale.font(17),
                    fontWeight: FontWeight.w600,
                    height: 1.15,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(
          height: demoScale.height(1),
        ),
        Text(
          'JobsFlutterBaseConfigDemo',
          key: const ValueKey('home-project-source'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _homeTextStyle(
            context,
            AppTextStyles.text(
              fontSize: demoScale.font(10),
              color: colors.onSurfaceVariant,
            ),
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
    final demoScale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(demoScale.radius(24));
    return Center(
      child: Semantics(
        expanded: expanded,
        child: Tooltip(
          message: tooltip,
          child: Material(
            color: JobsDemoColors.homeBackground(context),
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(
                color: colors.outlineVariant,
                width: demoScale.radius(.5),
              ),
            ),
            child: InkWell(
              borderRadius: radius,
              onTap: onPressed,
              child: SizedBox(
                key: buttonKey,
                width: isDrawer ? demoScale.width(60) : demoScale.width(54),
                height: demoScale.height(_homeMenuButtonHeight),
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: expanded && isDrawer
                          ? colors.surfaceContainerHighest
                          : Colors.transparent,
                      borderRadius: radius,
                    ),
                    child: SizedBox(
                      width: isDrawer
                          ? demoScale.width(50)
                          : demoScale.width(44),
                      height: demoScale.height(34),
                      child: Icon(
                        icon,
                        size: demoScale.radius(24),
                        color: colors.onSurface,
                      ),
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

typedef _HomeMenuAction = ({
  IconData icon,
  String label,
  VoidCallback? onTap,
});

class _HomeFunctionMenu extends StatelessWidget {
  const _HomeFunctionMenu({
    required this.actions,
    required this.dismiss,
  });

  final List<_HomeMenuAction> actions;
  final VoidCallback dismiss;

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textStyle = _homeTextStyle(
      context,
      theme.textTheme.bodyLarge!.copyWith(
        fontSize: demoScale.font(16),
      ),
    )!;
    final palette = context.appColors;
    final media = MediaQuery.of(context);
    final painter = TextPainter(
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: media.textScaler,
      locale: Localizations.maybeLocaleOf(context),
    );
    var width = demoScale.width(112);
    for (final action in actions) {
      painter.text = TextSpan(
        text: action.label,
        style: textStyle,
      );
      painter.layout();
      width = math.max(
        width,
        painter.width.ceilToDouble() + demoScale.width(84),
      );
    }
    painter.dispose();
    final maximumWidth = math.max(
      0.0,
      media.size.width - media.padding.horizontal - demoScale.width(32),
    );
    final maximumHeight = math.max(
      0.0,
      media.size.height -
          media.padding.vertical -
          demoScale.height(_homeToolbarHeight),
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
            end: trailingInset + demoScale.width(_homeMenuEndPadding),
            top:
                media.padding.top +
                demoScale.height(
                  (_homeToolbarHeight + _homeMenuButtonHeight) / 2 + 4,
                ),
            child: Material(
              key: const ValueKey('hub-function-panel'),
              color: palette.menuSurface,
              shadowColor: palette.menuShadow,
              elevation: demoScale.radius(8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(demoScale.radius(8)),
                side: BorderSide(
                  color: colors.outlineVariant,
                  width: demoScale.radius(.5),
                ),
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
                                  constraints: BoxConstraints(
                                    minHeight: demoScale.height(48),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: demoScale.width(17),
                                      vertical: demoScale.height(6),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          action.icon,
                                          color: colors.onSurface,
                                          size: demoScale.radius(20),
                                        ),
                                        SizedBox(
                                          width: demoScale.width(10),
                                        ),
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
    final demoScale = JobsDemoScale.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final blue = context.appColors.sectionAccent;
    final unit = group == flutterOnlyDemoGroup ? tr(context, '个分组') : 'Demo';
    final heading = Semantics(
      expanded: onToggle == null ? null : !collapsed,
      child: ListTile(
        key: ValueKey('group-toggle-$group'),
        minTileHeight: demoScale.height(64),
        minVerticalPadding: demoScale.height(10),
        minLeadingWidth: demoScale.width(22),
        horizontalTitleGap: demoScale.width(8),
        contentPadding: EdgeInsets.symmetric(
          horizontal: demoScale.width(16),
        ),
        leading: ExcludeSemantics(
          child: SizedBox.square(
            dimension: demoScale.radius(22),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: blue,
                  width: demoScale.width(1),
                ),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  textScaler: TextScaler.noScaling,
                  style: _homeTextStyle(
                    context,
                    AppTextStyles.text(
                      color: blue,
                      fontSize: demoScale.font(13),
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
                tr(
                  context,
                  switch (group) {
                    '@pinned' => '置顶',
                    '@recent' => '最近使用',
                    _ => group,
                  },
                ),
              ),
            ),
            SizedBox(
              width: demoScale.width(8),
            ),
            Text('($count)'),
          ],
        ),
        titleTextStyle: _homeTextStyle(
          context,
          theme.textTheme.titleMedium?.copyWith(
            fontSize: demoScale.font(17),
            fontWeight: FontWeight.w500,
            color: colors.onSurface,
          ),
        ),
        subtitle: Text(
          '$count $unit · ${tr(
            context,
            collapsed ? '点击展开' : '已展开',
          )}',
        ),
        subtitleTextStyle: _homeTextStyle(
          context,
          theme.textTheme.bodySmall?.copyWith(
            fontSize: demoScale.font(13),
            color: colors.onSurfaceVariant,
          ),
        ),
        trailing: onToggle == null
            ? null
            : AnimatedRotation(
                turns: collapsed ? 0 : .25,
                duration: const Duration(
                  milliseconds: 350,
                ),
                curve: Curves.easeOutCubic,
                child: Icon(
                  CupertinoIcons.chevron_right,
                  size: demoScale.radius(15),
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
