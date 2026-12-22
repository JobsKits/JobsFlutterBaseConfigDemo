part of 'demo_hub_app.dart';

// 作用：实现 Demo 首页与搜索、侧栏、设置等入口的交互。

enum HubFilter { all, recent }

PreferredSizeWidget _platformHubBar(AppBar bar) =>
    useCupertinoUi ? bar.ui : bar;

String? _entrySubtitle(LegacyDemoEntry entry) =>
    !entry.showsCatalogSubtitle || entry.tags.isEmpty
    ? null
    : entry.tags.take(2).join(' · ');

class DemoHome extends StatefulWidget {
  const DemoHome({
    super.key,
    required this.repository,
    this.host = JobsAppHost.get,
  });
  final CatalogRepository repository;
  final JobsAppHost host;
  @override
  State<DemoHome> createState() => _DemoHomeState();
}

class _DemoHomeState extends State<DemoHome> {
  final menu = JobsSideMenuController();
  final scroll = ScrollController();
  final floating = HomeFloatingController();
  final layout = HomeLayout();
  final List<String> recent = [];
  final List<String> history = [];
  final demos = hubDirectoryDemos;
  HubFilter filter = HubFilter.all;
  bool fullMenu = false;
  bool pushMenu = true;
  bool moreOpen = false;
  bool showClock = true;
  bool fuseAtEnd = false;
  bool homeActive = true;
  int loadGeneration = 0;
  int layoutRevision = 0;
  SharedPreferences? preferences;
  JobsDemoSettings? observedSettings;
  Map<String, String> previousSettings = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final settings = JobsDemoScope.of(context);
    if (observedSettings != settings) {
      observedSettings?.removeListener(syncSettings);
      observedSettings = settings;
      previousSettings = settingsSnapshot;
      settings.addListener(syncSettings);
    }
  }

  Map<String, String> get settingsSnapshot => {
    'theme': observedSettings!.themeMode.name,
    'locale': observedSettings!.locale.toLanguageTag(),
    'refreshStyle': observedSettings!.refreshStyle.name,
    'refreshHaptics': '${observedSettings!.refreshHaptics}',
    'refreshSound': '${observedSettings!.refreshSound}',
  };

  void syncSettings() {
    final next = settingsSnapshot;
    for (final entry in next.entries) {
      if (previousSettings[entry.key] != entry.value) {
        unawaited(widget.repository.savePreference(entry.key, entry.value));
      }
    }
    previousSettings = next;
  }

  void resetLayout() {
    layout.restore({});
    restoreDemoDirectoryLayout(layout);
  }

  @override
  void initState() {
    super.initState();
    restoreDemoDirectoryLayout(layout);
    unawaited(loadPreferences().then((_) => mounted ? reload() : null));
  }

  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    preferences = prefs;
    setState(() {
      final knownIds = demos.map((entry) => entry.id).toSet();
      recent.addAll(
        (prefs.getStringList('hub.recent') ?? [])
            .map(demoDirectoryId)
            .where(knownIds.contains)
            .toSet()
            .take(30),
      );
      history.addAll(prefs.getStringList('hub.history') ?? []);
      fullMenu = prefs.getBool('hub.fullMenu') ?? false;
      pushMenu = prefs.getBool('hub.pushMenu') ?? true;
      showClock = prefs.getBool('hub.showClock') ?? true;
      layout.remember = prefs.getBool('hub.rememberLayout') ?? true;
      if (layout.remember) {
        layout.restore({
          for (final key in layout.snapshot.keys)
            key: [
              for (final value in prefs.getStringList('hub.layout.$key') ?? [])
                key == 'entries' || key == 'pinned'
                    ? demoDirectoryId(value)
                    : value,
            ],
        });
      }
      restoreDemoDirectoryLayout(layout);
    });
  }

  Future<void> reload() async {
    final generation = ++loadGeneration;
    final revision = layoutRevision;
    final ids = await widget.repository.loadOrder();
    if (!mounted ||
        generation != loadGeneration ||
        ids == null ||
        revision != layoutRevision) {
      return;
    }
    final known = demos.map((e) => e.id).toSet();
    setState(() {
      layout.entries
        ..clear()
        ..addAll(ids.map(demoDirectoryId).where(known.contains).toSet());
      restoreNativeScrollSection(layout.entries);
    });
  }

  void persist(String key, List<String> value) {
    unawaited(
      preferences?.setStringList(
        'hub.$key',
        value,
      ),
    );
    unawaited(widget.repository.savePreference(key, value));
  }

  void setFlag(String key, bool value) {
    unawaited(
      preferences?.setBool(
        'hub.$key',
        value,
      ),
    );
    unawaited(widget.repository.savePreference(key, value));
  }

  void saveLayout() {
    layoutRevision++;
    for (final item in layout.snapshot.entries) {
      if (layout.remember) {
        unawaited(
          preferences?.setStringList(
            'hub.layout.${item.key}',
            item.value,
          ),
        );
      } else {
        unawaited(preferences?.remove('hub.layout.${item.key}'));
      }
    }
    unawaited(
      widget.repository.savePreference(
        'layout',
        {
          'remember': layout.remember,
          ...layout.snapshot,
        },
      ),
    );
  }

  Future<void> visit(
    WidgetBuilder builder, {
    String? routeName,
  }) async {
    if (!homeActive) return;
    final navigator = Navigator.of(context);
    final route = widget.host.page(
      builder,
      name: routeName,
    );
    menu.close();
    closeMoreMenu();
    setState(() => homeActive = false);
    try {
      await navigator.push(route);
      await route.completed;
    } finally {
      if (mounted) setState(() => homeActive = true);
    }
  }

  void open(
    LegacyDemoEntry entry, [
    BuildContext? from,
  ]) {
    recent
      ..remove(entry.id)
      ..insert(0, entry.id);
    if (recent.length > 30) recent.removeLast();
    persist('recent', recent);
    setState(() {});
    final routeName = '/demo/${entry.id}';
    if (from == null) {
      unawaited(
        visit(
          entry.buildPage,
          routeName: routeName,
        ),
      );
    } else {
      unawaited(
        Navigator.of(from).push(
          widget.host.page(
            entry.buildPage,
            name: routeName,
          ),
        ),
      );
    }
  }

  void searchDemos({bool browsePreviousUI = false}) => visit(
    (_) => _DemoSearchPage(
      demos: browsePreviousUI
          ? demos.where(isPreviousUiExample).toList()
          : demos,
      browsePreviousUI: browsePreviousUI,
      history: history,
      repository: widget.repository,
      saveHistory: () => persist('history', history),
      onOpen: open,
    ),
  );

  void closeMoreMenu() {
    if (moreOpen) setState(() => moreOpen = false);
  }

  Widget withMoreMenu(
    Widget child,
    List<String> groups,
    bool anyExpanded,
    JobsDemoSettings settings,
  ) => Stack(
    fit: StackFit.expand,
    children: [
      ExcludeSemantics(
        excluding: moreOpen,
        child: child,
      ),
      if (moreOpen)
        _HomeFunctionMenu(
          dismiss: closeMoreMenu,
          actions: [
            (
              icon: CupertinoIcons.search,
              label: tr(context, '搜索Demo'),
              onTap: () => searchDemos(),
            ),
            (
              icon: anyExpanded
                  ? CupertinoIcons.chevron_up
                  : CupertinoIcons.chevron_down,
              label: tr(
                context,
                anyExpanded ? '全部收缩' : '全部展开',
              ),
              onTap: filter == HubFilter.all
                  ? () {
                      setState(() {
                        moreOpen = false;
                        if (anyExpanded) {
                          layout.collapsed.addAll(groups);
                        } else {
                          layout.collapsed.clear();
                        }
                      });
                      saveLayout();
                    }
                  : null,
            ),
            (
              icon: CupertinoIcons.gear_alt,
              label: tr(context, '设置'),
              onTap: () => showSettings(settings),
            ),
          ],
        ),
    ],
  );

  void pin(LegacyDemoEntry entry) {
    setState(() {
      if (!layout.pinned.remove(entry.id)) {
        layout.pinned.insert(0, entry.id);
        layout.collapsed.remove('@pinned');
      } else {
        layout.collapsed.remove(demoDirectoryGroup(entry));
      }
    });
    saveLayout();
    if (layout.pinned.contains(entry.id) && scroll.hasClients) {
      unawaited(
        scroll.animateTo(
          0,
          duration: const Duration(
            milliseconds: 260,
          ),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  List<LegacyDemoEntry> get visible => demos
      .where(
        (e) => switch (filter) {
          HubFilter.all => true,
          HubFilter.recent => recent.contains(e.id),
        },
      )
      .toList();

  @override
  void dispose() {
    observedSettings?.removeListener(syncSettings);
    menu.dispose();
    scroll.dispose();
    floating.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final settings = JobsDemoScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final systemBars = jobsDemoSystemOverlayStyle(theme.brightness);
    final entries = visible;
    final byId = {
      for (final entry in entries) entry.id: entry,
    };
    final grouped = <String, List<String>>{};
    final ids = layout.ordered(
      byId.keys,
      filter == HubFilter.recent ? recent : layout.entries,
    );
    final pinned = layout.pinned.where(byId.containsKey).toList();
    if (filter == HubFilter.recent) {
      grouped['@recent'] = ids;
    } else {
      if (pinned.isNotEmpty) grouped['@pinned'] = pinned;
      grouped[flutterOnlyDemoGroup] = flutterSectionNames;
      for (final id in ids.where((id) => !layout.pinned.contains(id))) {
        final group = demoDirectoryGroup(byId[id]!);
        if (group == flutterOnlyDemoGroup) continue;
        grouped.putIfAbsent(group, () => []).add(id);
      }
    }
    final groups = [
      if (filter == HubFilter.recent)
        '@recent'
      else ...[
        if (pinned.isNotEmpty) '@pinned',
        ...layout.ordered(
          demoGroups.where(grouped.containsKey),
          layout.groups,
        ),
      ],
    ];
    final anyExpanded = groups.any((key) => !layout.collapsed.contains(key));
    // iOS 会将 AppBar 转为 Cupertino 导航栏，浮钟应读取转换后的高度。
    final navigationBar = _platformHubBar(
      AppBar(
        centerTitle: true,
        toolbarHeight: demoScale.height(_homeToolbarHeight),
        leadingWidth: demoScale.width(90),
        systemOverlayStyle: systemBars,
        backgroundColor: JobsDemoColors.homeBackground(context),
        surfaceTintColor: Colors.transparent,
        leading: SizedBox(
          width: demoScale.width(60),
          child: AnimatedBuilder(
            animation: menu,
            builder: (context, _) => _HomeNavigationButton(
              tooltip: tr(context, '打开菜单'),
              icon: widget.host.usesCupertino
                  ? CupertinoIcons.list_bullet
                  : Icons.menu,
              onPressed: menu.toggle,
              expanded: menu.isOpen,
              isDrawer: true,
            ),
          ),
        ),
        title: const _HomeNavigationTitle(),
        actions: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              end: demoScale.width(_homeMenuEndPadding),
            ),
            child: _HomeNavigationButton(
              buttonKey: const ValueKey('hub-menu'),
              tooltip: tr(context, '更多'),
              icon: widget.host.usesCupertino
                  ? (moreOpen
                        ? CupertinoIcons.ellipsis_circle_fill
                        : CupertinoIcons.ellipsis_circle)
                  : Icons.more_vert,
              onPressed: () => setState(() => moreOpen = !moreOpen),
              expanded: moreOpen,
            ),
          ),
        ],
      ),
    );
    final home = JobsSideMenu(
      controller: menu,
      fullWidth: fullMenu,
      widthFactor: .5,
      presentation: pushMenu
          ? JobsSideMenuPresentation.push
          : JobsSideMenuPresentation.overlay,
      enabled: homeActive && !moreOpen,
      menu: Material(
        color: colors.surface,
        child: SafeArea(
          child: ListView(
            children: [
              ListTile(
                title: Text(
                  'Jobs Flutter',
                  style: AppTextStyles.homeHeading(JobsDemoScale.of(context)),
                ),
              ),
              const Divider(),
              for (final value in HubFilter.values)
                ListTile(
                  selected: filter == value,
                  selectedColor: colors.onPrimaryContainer,
                  selectedTileColor: colors.primaryContainer,
                  leading: Icon(switch (value) {
                    HubFilter.all => Icons.apps,
                    HubFilter.recent => Icons.history,
                  }),
                  title: Text(
                    tr(
                      context,
                      filterName(value),
                    ),
                  ),
                  onTap: () {
                    setState(() => filter = value);
                    menu.close();
                  },
                ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: Text(tr(context, '设置')),
                onTap: () => showSettings(settings),
              ),
              ListTile(
                leading: const Icon(Icons.widgets_outlined),
                title: Text(tr(context, previousUiExamples)),
                onTap: () => searchDemos(
                  browsePreviousUI: true,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.play_circle_outline),
                title: Text(tr(context, '开屏演示')),
                onTap: () => visit(
                  (_) => DemoSplash(
                    next: () => const _SplashDone(),
                    destinationName: '/preview/splash/complete',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      child: withMoreMenu(
        HomeFloatingControls(
          controller: floating,
          active: homeActive,
          navigationBarHeight: navigationBar.preferredSize.height,
          showClock: showClock,
          onOpenClock: () => visit(
            (_) => WorldClockPage(
              onFormatChanged: (value) => unawaited(
                widget.repository.savePreference('worldClock12Hour', value),
              ),
            ),
          ),
          onClockVisibilityChanged: (value) {
            setState(() => showClock = value);
            setFlag('showClock', value);
          },
          onPress: () {
            if (!scroll.hasClients) return;
            fuseAtEnd = !fuseAtEnd;
            unawaited(
              scroll.animateTo(
                fuseAtEnd ? scroll.position.maxScrollExtent : 0,
                duration: const Duration(
                  milliseconds: 320,
                ),
                curve: Curves.easeOutCubic,
              ),
            );
          },
          child: Scaffold(
            key: const ValueKey('demo-home'),
            backgroundColor: JobsDemoColors.homeBackground(context),
            appBar: navigationBar,
            body: SafeArea(
              top: false,
              child: Column(
                children: [
                  if (filter == HubFilter.recent)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: demoScale.width(20),
                        vertical: demoScale.height(8),
                      ),
                      child: Row(
                        children: [
                          Text(
                            tr(
                              context,
                              filterName(filter),
                            ),
                          ),
                          const Spacer(),
                          Text('${entries.length}'),
                        ],
                      ),
                    ),
                  Expanded(
                    child: entries.isEmpty
                        ? JobsEmptyState(
                            title: tr(context, '尚无浏览记录'),
                            message: tr(context, '选择一个功能开始探索'),
                            onReload: reload,
                            action: FilledButton(
                              onPressed: () =>
                                  setState(() => filter = HubFilter.all),
                              child: Text(tr(context, '全部功能')),
                            ),
                          )
                        : JobsAdaptiveRefresh(
                            historyKey: 'demo-hub.${filter.name}',
                            onRefresh: reload,
                            child: ReorderableListView.builder(
                              key: const PageStorageKey('demo-list'),
                              scrollController: scroll,
                              padding: EdgeInsets.fromLTRB(
                                demoScale.width(16),
                                demoScale.height(8),
                                demoScale.width(16),
                                demoScale.height(100),
                              ),
                              physics: const JobsRefreshScrollPhysics(
                                parent: AlwaysScrollableScrollPhysics(),
                              ),
                              buildDefaultDragHandles: false,
                              itemCount: groups.length,
                              onReorderItem: (from, to) {
                                if (to > from) to++;
                                if (filter == HubFilter.recent ||
                                    groups[from] == '@pinned') {
                                  return;
                                }
                                final movable = groups
                                    .where((g) => g != '@pinned')
                                    .toList();
                                final offset = pinned.isEmpty ? 0 : 1;
                                setState(
                                  () => layout.reorder(
                                    movable,
                                    layout.groups,
                                    from - offset,
                                    (to - offset).clamp(0, movable.length),
                                  ),
                                );
                                saveLayout();
                              },
                              itemBuilder: (context, index) {
                                final demoScale = JobsDemoScale.of(context);
                                final group = groups[index];
                                final collapsed =
                                    group != '@recent' &&
                                    layout.collapsed.contains(group);
                                final groupIds = grouped[group]!;
                                return Padding(
                                  key: ValueKey('group-$group'),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: demoScale.width(10),
                                    vertical: demoScale.height(8),
                                  ),
                                  child: Material(
                                    color: JobsDemoColors.homeGroupSurface(
                                      context,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      demoScale.radius(AppRadii.card),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Column(
                                      children: [
                                        _HomeGroupHeader(
                                          group: group,
                                          index: index,
                                          count: groupIds.length,
                                          collapsed: collapsed,
                                          onToggle: group == '@recent'
                                              ? null
                                              : () {
                                                  setState(() {
                                                    if (!layout.collapsed
                                                        .remove(group)) {
                                                      layout.collapsed.add(
                                                        group,
                                                      );
                                                    }
                                                  });
                                                  saveLayout();
                                                },
                                        ),
                                        AnimatedSwitcher(
                                          duration: const Duration(
                                            milliseconds: 350,
                                          ),
                                          switchInCurve: Curves.easeOutCubic,
                                          switchOutCurve: Curves.easeInCubic,
                                          transitionBuilder:
                                              (child, animation) =>
                                                  SizeTransition(
                                                    sizeFactor: animation,
                                                    alignment:
                                                        Alignment.topCenter,
                                                    child: FadeTransition(
                                                      opacity: animation,
                                                      child: child,
                                                    ),
                                                  ),
                                          child: collapsed
                                              ? const SizedBox.shrink()
                                              : group == flutterOnlyDemoGroup
                                              ? _flutterSections(context)
                                              : ReorderableListView.builder(
                                                  padding: EdgeInsets.symmetric(
                                                    vertical: demoScale.height(
                                                      10,
                                                    ),
                                                  ),
                                                  shrinkWrap: true,
                                                  primary: false,
                                                  physics:
                                                      const NeverScrollableScrollPhysics(),
                                                  buildDefaultDragHandles:
                                                      false,
                                                  itemCount: groupIds.length,
                                                  onReorderItem: (from, to) {
                                                    if (filter ==
                                                        HubFilter.recent) {
                                                      return;
                                                    }
                                                    if (to > from) to++;
                                                    setState(
                                                      () => layout.reorder(
                                                        groupIds,
                                                        group == '@pinned'
                                                            ? layout.pinned
                                                            : filter ==
                                                                  HubFilter
                                                                      .recent
                                                            ? recent
                                                            : layout.entries,
                                                        from,
                                                        to,
                                                      ),
                                                    );
                                                    saveLayout();
                                                    if (filter ==
                                                        HubFilter.recent) {
                                                      persist('recent', recent);
                                                    }
                                                  },
                                                  itemBuilder: (context, row) {
                                                    final demoScale =
                                                        JobsDemoScale.of(
                                                          context,
                                                        );
                                                    final entry =
                                                        byId[groupIds[row]]!;
                                                    final section =
                                                        group.startsWith('@')
                                                        ? null
                                                        : demoDirectorySection(
                                                            entry,
                                                          );
                                                    final previous = row == 0
                                                        ? null
                                                        : demoDirectorySection(
                                                            byId[groupIds[row -
                                                                1]]!,
                                                          );
                                                    return Column(
                                                      key: ValueKey(
                                                        'entry-row-${entry.id}',
                                                      ),
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .stretch,
                                                      children: [
                                                        if (section != null &&
                                                            section != previous)
                                                          Padding(
                                                            padding:
                                                                EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      demoScale
                                                                          .width(
                                                                            16,
                                                                          ),
                                                                  vertical:
                                                                      demoScale
                                                                          .height(
                                                                            6,
                                                                          ),
                                                                ),
                                                            child: Text(
                                                              tr(
                                                                context,
                                                                section,
                                                              ),
                                                              style: _homeTextStyle(
                                                                context,
                                                                theme
                                                                    .textTheme
                                                                    .bodySmall
                                                                    ?.copyWith(
                                                                      fontSize:
                                                                          13,
                                                                      color: colors
                                                                          .onSurfaceVariant,
                                                                    ),
                                                              ),
                                                            ),
                                                          ),
                                                        entryTile(entry, row),
                                                        if (row <
                                                            groupIds.length - 1)
                                                          Divider(
                                                            height: demoScale
                                                                .height(1),
                                                            thickness: demoScale
                                                                .radius(.5),
                                                            indent: demoScale
                                                                .width(58),
                                                            endIndent: demoScale
                                                                .width(8),
                                                            color: colors
                                                                .outlineVariant,
                                                          ),
                                                      ],
                                                    );
                                                  },
                                                ),
                                        ),
                                      ],
                                    ),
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
        groups,
        anyExpanded,
        settings,
      ),
    );
    return PopScope(
      canPop: !moreOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) closeMoreMenu();
      },
      child: home,
    );
  }

  String filterName(HubFilter value) => switch (value) {
    HubFilter.all => '全部功能',
    HubFilter.recent => '最近使用',
  };

  Widget _flutterSections(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return ListView.separated(
      padding: EdgeInsets.symmetric(
        vertical: demoScale.height(10),
      ),
      shrinkWrap: true,
      primary: false,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: flutterSectionNames.length,
      itemBuilder: (context, index) {
        final section = flutterSectionNames[index];
        return _directoryTile(
          context,
          key: ValueKey('flutter-section-$section'),
          title: section,
          onTap: () => visit(
            (context) => _flutterSectionPage(context, section),
            routeName: '/flutter-section/$section',
          ),
        );
      },
      separatorBuilder: (context, _) => Divider(
        height: demoScale.height(1),
        thickness: demoScale.radius(.5),
        indent: demoScale.width(16),
        endIndent: demoScale.width(8),
        color: Theme.of(context).colorScheme.outlineVariant,
      ),
    );
  }

  Widget _flutterSectionPage(BuildContext context, String section) => Scaffold(
    appBar: _platformHubBar(
      AppBar(
        title: Text(tr(context, section)),
        centerTitle: true,
      ),
    ),
    body: SafeArea(
      // 二级路由独立刷新排序，返回首页时仍从同一份布局偏好恢复。
      child: StatefulBuilder(
        builder: (context, update) {
          final entries = flutterSectionEntries(section, layout);
          return ReorderableListView.builder(
            key: ValueKey('flutter-section-list-$section'),
            buildDefaultDragHandles: false,
            itemCount: entries.length,
            itemBuilder: (context, index) => entryTile(
              entries[index],
              index,
              from: context,
            ),
            onReorderItem: (from, to) {
              update(
                () => layout.reorder(
                  entries.map((entry) => entry.id).toList(),
                  layout.entries,
                  from,
                  to > from ? to + 1 : to,
                ),
              );
              saveLayout();
            },
          );
        },
      ),
    ),
  );

  Widget entryTile(
    LegacyDemoEntry entry,
    int index, {
    BuildContext? from,
  }) {
    final singleLineTitle = usesSwiftDirectoryRowStyle(entry);
    return _directoryTile(
      from ?? context,
      key: ValueKey('demo-${entry.id}'),
      title: demoDirectoryTitle(entry),
      singleLineTitle: singleLineTitle,
      subtitle: singleLineTitle ? null : _entrySubtitle(entry),
      glyph: _homeEntryGlyphs[entry.id],
      onTap: () => open(entry, from),
      onLongPress: () => _showHomeEntryActions(entry),
      dragIndex: filter == HubFilter.recent ? null : index,
    );
  }

  Widget _directoryTile(
    BuildContext context, {
    required Key key,
    required String title,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
    bool singleLineTitle = false,
    String? subtitle,
    JobsIconfontGlyph? glyph,
    int? dragIndex,
  }) {
    final demoScale = JobsDemoScale.of(context);
    final theme = Theme.of(context);
    final chevron = Icon(
      CupertinoIcons.chevron_right,
      size: demoScale.radius(15),
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ListTile(
      key: key,
      contentPadding: EdgeInsets.symmetric(
        horizontal: demoScale.width(16),
      ),
      minTileHeight: demoScale.height(56),
      minVerticalPadding: demoScale.height(8),
      leading: glyph == null
          ? null
          : ExcludeSemantics(
              child: SizedBox.square(
                dimension: demoScale.radius(30),
                child: Center(
                  child: glyph.build(
                    size: demoScale.font(22),
                    color: const Color(0xFF0098FF),
                  ),
                ),
              ),
            ),
      title: Text(
        tr(context, title),
        maxLines: singleLineTitle ? 1 : null,
        overflow: singleLineTitle ? TextOverflow.ellipsis : null,
      ),
      titleTextStyle: _homeTextStyle(
        context,
        theme.textTheme.titleMedium?.copyWith(
          fontSize: demoScale.font(17),
          color: theme.colorScheme.onSurface,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
      subtitleTextStyle: theme.textTheme.bodySmall?.copyWith(
        fontSize: demoScale.font(12),
        color: theme.colorScheme.onSurfaceVariant,
      ),
      onTap: onTap,
      onLongPress: onLongPress,
      // 长按正文打开操作菜单，长按箭头排序。最近使用始终按打开时间排列。
      trailing: dragIndex == null
          ? chevron
          : ReorderableDelayedDragStartListener(
              index: dragIndex,
              child: chevron,
            ),
    );
  }

  Future<void> _showHomeEntryActions(LegacyDemoEntry entry) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.push_pin_outlined),
              title: Text(
                tr(
                  context,
                  layout.pinned.contains(entry.id) ? '取消置顶' : '置顶',
                ),
              ),
              onTap: () => Navigator.pop(context, 'pin'),
            ),
            ListTile(
              leading: const Icon(Icons.code),
              title: Text(tr(context, '源码位置')),
              onTap: () => Navigator.pop(context, 'source'),
            ),
            ListTile(
              leading: const Icon(Icons.copy),
              title: Text(tr(context, '复制运行命令')),
              onTap: () => Navigator.pop(context, 'run'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    _handleHomeEntryAction(entry, action);
  }

  void _handleHomeEntryAction(LegacyDemoEntry entry, String? action) {
    if (action == 'pin') pin(entry);
    if (action == 'source') {
      unawaited(
        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(tr(context, '源码位置')),
            content: SelectableText(entry.sourcePath),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(tr(context, '取消')),
              ),
            ],
          ),
        ),
      );
    }
    if (action == 'run') {
      unawaited(
        Clipboard.setData(
          ClipboardData(
            text: 'flutter run -t "${entry.entryPath}"',
          ),
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr(context, '复制运行命令')),
        ),
      );
    }
  }

  void showSettings(JobsDemoSettings settings) => visit(
    (_) => StatefulBuilder(
      builder: (context, update) => Scaffold(
        appBar: _platformHubBar(
          AppBar(
            title: Text(tr(context, '设置')),
            automaticallyImplyActions: false,
          ),
        ),
        body: ListView(
          key: const ValueKey('hub-settings-list'),
          children: [
            // 公共面板统一负责主题、语言和全局控件样式。
            const JobsDemoSettingsPanel(
              scrollable: false,
            ),
            const Divider(),
            SwitchListTile(
              title: Text(tr(context, '侧滑菜单')),
              subtitle: Text(
                tr(
                  context,
                  fullMenu ? '全开' : '半开',
                ),
              ),
              value: fullMenu,
              onChanged: (value) {
                setState(() => fullMenu = value);
                update(() {});
                setFlag('fullMenu', value);
              },
            ).ui,
            SwitchListTile(
              title: Text(tr(context, '菜单展开方式')),
              subtitle: Text(
                tr(
                  context,
                  pushMenu ? '平移首页' : '覆盖首页',
                ),
              ),
              value: pushMenu,
              onChanged: (value) {
                setState(() => pushMenu = value);
                update(() {});
                setFlag('pushMenu', value);
              },
            ).ui,
            SwitchListTile(
              title: Text(tr(context, '记住列表布局')),
              subtitle: layout.remember ? null : Text(tr(context, '重启后恢复默认布局')),
              value: layout.remember,
              onChanged: (value) {
                setState(() => layout.remember = value);
                update(() {});
                setFlag('rememberLayout', value);
                saveLayout();
              },
            ).ui,
            ListTile(
              title: Text(tr(context, '恢复默认布局')),
              onTap: () {
                setState(resetLayout);
                update(() {});
                saveLayout();
              },
            ),
            SwitchListTile(
              title: Text(tr(context, '悬浮时间按钮')),
              value: showClock,
              onChanged: (value) {
                setState(() => showClock = value);
                update(() {});
                setFlag('showClock', value);
              },
            ).ui,
            ListTile(
              leading: const Icon(Icons.bug_report_outlined),
              title: Text(tr(context, '调试工具')),
              onTap: () {
                floating.showDebugEntry();
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    ),
  );
}

class _DemoSearchPage extends StatefulWidget {
  const _DemoSearchPage({
    required this.demos,
    required this.history,
    required this.repository,
    required this.saveHistory,
    required this.onOpen,
    this.browsePreviousUI = false,
  });
  final List<LegacyDemoEntry> demos;
  final List<String> history;
  final CatalogRepository repository;
  final VoidCallback saveHistory;
  final void Function(LegacyDemoEntry, BuildContext) onOpen;
  final bool browsePreviousUI;
  @override
  State<_DemoSearchPage> createState() => _DemoSearchPageState();
}

class _DemoSearchPageState extends State<_DemoSearchPage> {
  final search = TextEditingController();
  @override
  void initState() {
    super.initState();
    search.addListener(changed);
  }

  void changed() => setState(() {});
  void remember() {
    final query = search.text.trim();
    if (query.isEmpty) return;
    widget.history
      ..remove(query)
      ..insert(0, query);
    if (widget.history.length > 20) widget.history.removeLast();
    widget.saveHistory();
  }

  Future<void> _clearHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr(dialogContext, '清空历史')),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(tr(dialogContext, '清空')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr(dialogContext, '取消')),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(widget.history.clear);
    widget.saveHistory();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = search.text.trim().toLowerCase();
    final results = widget.demos
        .where(
          (entry) => [entry, ...?demoCollections[entry.id]?.members].any(
            (item) =>
                '${tr(
                          context,
                          demoDirectoryTitle(item),
                        )} ${demoDirectoryTitle(item)} '
                        '${tr(context, item.title)} ${item.title} ${item.group} '
                        '${demoDirectorySwiftID(item) ?? ''} '
                        '${tr(
                          context,
                          demoDirectoryGroup(entry),
                        )} '
                        '${item.tags.join(' ')} ${item.sourcePath}'
                    .toLowerCase()
                    .contains(query),
          ),
        )
        .toList();
    final searchField = TextField(
      key: const ValueKey('hub-search'),
      controller: search,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      autofocus: !widget.browsePreviousUI,
      onSubmitted: (_) {
        remember();
        setState(() {});
      },
      decoration: InputDecoration(
        hintText: tr(
          context,
          widget.browsePreviousUI ? previousUiExamples : '搜索功能',
        ),
        prefixIcon: const Icon(Icons.search),
        suffixIcon: query.isEmpty
            ? null
            : IconButton(
                tooltip: tr(context, '清空搜索'),
                onPressed: search.clear,
                icon: const Icon(Icons.close),
              ).ui,
      ),
    );
    final cancel = TextButton(
      onPressed: () => Navigator.pop(context),
      child: Text(tr(context, '取消')),
    );
    return Scaffold(
      key: const ValueKey('hub-search-page'),
      appBar: useCupertinoUi
          ? CupertinoNavigationBar(
              automaticallyImplyLeading: false,
              transitionBetweenRoutes: false,
              middle: searchField.ui,
              trailing: cancel.ui,
            )
          : AppBar(
              automaticallyImplyLeading: false,
              title: searchField,
              actions: [cancel],
            ),
      body: SafeArea(
        child: query.isEmpty && !widget.browsePreviousUI
            ? (widget.history.isEmpty
                  ? JobsEmptyState(
                      title: tr(context, '没有搜索历史'),
                      message: tr(context, '搜索功能'),
                      onReload: () async {
                        await widget.repository.loadOrder();
                      },
                    )
                  : ListView(
                      children: [
                        ListTile(
                          title: Text(tr(context, '搜索历史')),
                          trailing: TextButton(
                            onPressed: _clearHistory,
                            child: Text(tr(context, '清空历史')),
                          ),
                        ),
                        for (final word in widget.history)
                          ListTile(
                            leading: const Icon(Icons.history),
                            title: Text(word),
                            onTap: () => search.text = word,
                            trailing: IconButton(
                              tooltip: '${tr(context, '删除')} $word',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () {
                                setState(() => widget.history.remove(word));
                                widget.saveHistory();
                              },
                            ),
                          ),
                      ],
                    ))
            : results.isEmpty
            ? JobsEmptyState(
                title: tr(context, '没有匹配的功能'),
                message: tr(context, '搜索功能'),
                onReload: () async {
                  await widget.repository.loadOrder();
                },
                action: FilledButton(
                  onPressed: search.clear,
                  child: Text(tr(context, '清空搜索')),
                ),
              )
            : ListView.builder(
                itemCount: results.length,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                itemBuilder: (context, index) {
                  final demoScale = JobsDemoScale.of(context);
                  final entry = results[index];
                  final subtitle = _entrySubtitle(entry);
                  final theme = Theme.of(context);
                  return ListTile(
                    minTileHeight: demoScale.height(56),
                    minVerticalPadding: demoScale.height(8),
                    title: Text.rich(
                      jobsSearchHighlight(
                        context,
                        tr(
                          context,
                          demoDirectoryTitle(entry),
                        ),
                        query,
                      ),
                    ),
                    titleTextStyle: theme.textTheme.titleMedium?.copyWith(
                      fontSize: demoScale.font(17),
                      color: theme.colorScheme.onSurface,
                    ),
                    subtitle: subtitle == null
                        ? null
                        : Text.rich(
                            jobsSearchHighlight(context, subtitle, query),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                    subtitleTextStyle: theme.textTheme.bodySmall?.copyWith(
                      fontSize: demoScale.font(12),
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    onTap: () {
                      remember();
                      widget.onOpen(entry, context);
                    },
                  );
                },
              ),
      ),
    );
  }
}
