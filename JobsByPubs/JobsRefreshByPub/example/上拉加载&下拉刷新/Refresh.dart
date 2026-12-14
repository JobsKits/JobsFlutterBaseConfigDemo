import 'dart:async';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：演示另一种刷新、加载和列表反馈用法。

void main() => runApp(
      const JobsDemoApp(
        title: 'hi',
        home: GameRecordsPage(
          title: 'hi',
        ),
      ),
    );

/// =============================== 业务模型（自包含） ===============================
enum BetStatus { success, fail }

enum GameResult { win, lose, draw }

class BetRecord {
  final String gameName;
  final int amount; // 分制，展示时自己格式化
  final String memberId;
  final String orderNo;
  final DateTime betTime;
  final BetStatus status;
  final GameResult result;

  BetRecord({
    required this.gameName,
    required this.amount,
    required this.memberId,
    required this.orderNo,
    required this.betTime,
    required this.status,
    required this.result,
  });
}

class RecordQuery {
  final String? memberId;
  final String? gameCategory; // 用于 startsWith 过滤
  const RecordQuery({
    this.memberId,
    this.gameCategory,
  });
}

/// =============================== 页面主体 ===============================
class GameRecordsPage extends StatefulWidget {
  final String title;
  const GameRecordsPage({
    super.key,
    required this.title,
  });

  @override
  State<GameRecordsPage> createState() => _GameRecordsPageState();
}

class _GameRecordsPageState extends State<GameRecordsPage> {
  // ====== 上拉释放加载控制 ======
  static const double _pullUpTrigger = 72.0; // 触发阈值（像素）
  double _pullUpExtent = 0.0; // 当前越界上拉的距离
  bool _readyToReleaseToLoad = false; // 是否达到“释放加载”提示

  // ------- 模拟“服务端数据模板”（你可换成真实请求） -------
  final List<BetRecord> _seed = [
    BetRecord(
      gameName: 'MG电子-赏金猎人',
      amount: 231200,
      memberId: '112345222',
      orderNo: '112345222443',
      betTime: DateTime(
        2025,
        4,
        2,
        16,
        12,
        41,
      ),
      status: BetStatus.success,
      result: GameResult.win,
    ),
    BetRecord(
      gameName: 'MG电子-赏金猎人',
      amount: 231200,
      memberId: '112345222',
      orderNo: '112345222444',
      betTime: DateTime(
        2025,
        4,
        2,
        16,
        12,
        41,
      ),
      status: BetStatus.fail,
      result: GameResult.win,
    ),
    BetRecord(
      gameName: 'MG电子-赏金猎人',
      amount: 231200,
      memberId: '112345222',
      orderNo: '112345222445',
      betTime: DateTime(
        2025,
        4,
        2,
        16,
        12,
        41,
      ),
      status: BetStatus.success,
      result: GameResult.win,
    ),
  ];

  // ------- 分页 & 列表状态 -------
  final ScrollController _scrollController = ScrollController();
  final List<BetRecord> _data = [];
  bool _isRefreshing = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _page = 1;
  int _requestGeneration = 0;
  final int _pageSize = 10;

  RecordQuery? _lastQuery;

  @override
  void initState() {
    super.initState();
    _refresh(); // 进入页面先加载第一页
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  // 下拉刷新
  Future<void> _refresh() async {
    // 搜索或重载后，上一轮请求的结果不能再改动新列表。
    final generation = ++_requestGeneration;
    setState(() {
      _isRefreshing = true;
      _isLoadingMore = false;
      _page = 1;
      _hasMore = true;
      _data.clear();
    });
    await _fetchPage(generation);
    if (mounted && generation == _requestGeneration) {
      setState(() => _isRefreshing = false);
    }
  }

  // 接近底部自动加载（可与上拉释放并存；不想要就注释掉内部调用）
  void _onScroll() {
    if (!_hasMore || _isLoadingMore || _isRefreshing) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isRefreshing || _isLoadingMore || !_hasMore) return;
    final generation = _requestGeneration;
    setState(() => _isLoadingMore = true);
    await _fetchPage(generation);
    if (mounted && generation == _requestGeneration) {
      setState(() => _isLoadingMore = false);
    }
  }

  // 模拟接口请求：基于种子数据生成分页数据
  Future<void> _fetchPage(int generation) async {
    await Future.delayed(const Duration(
      milliseconds: 400,
    )); // 模拟网络耗时
    if (!mounted || generation != _requestGeneration) return;

    // 根据查询条件过滤“服务端数据”。真实项目你在接口里处理。
    final allServerData = List<BetRecord>.generate(
      200,
      (i) {
        final s = _seed[i % _seed.length];
        return BetRecord(
          gameName: s.gameName,
          amount: s.amount + (i % 7) * 100, // 随机变化一点
          memberId: s.memberId,
          orderNo: (int.parse(s.orderNo) + i).toString(),
          betTime: s.betTime.add(Duration(
            minutes: i,
          )),
          status: i % 5 == 0 ? BetStatus.fail : BetStatus.success,
          result: GameResult.win,
        );
      },
    ).where((e) {
      final okMember = _lastQuery?.memberId == null ||
          e.memberId.contains(_lastQuery!.memberId!);
      final okCate = _lastQuery?.gameCategory == null ||
          e.gameName.startsWith(_lastQuery!.gameCategory!);
      return okMember && okCate;
    }).toList();

    final start = (_page - 1) * _pageSize;
    final end = _page * _pageSize;
    final pageSlice = start < allServerData.length
        ? allServerData.sublist(
            start,
            end.clamp(0, allServerData.length),
          )
        : <BetRecord>[];

    if (pageSlice.isEmpty) {
      _hasMore = false;
      return;
    }

    _data.addAll(pageSlice);
    _page += 1;
    _hasMore = _data.length < allServerData.length;
  }

  // 本地过滤（这里暂不启用；示例保留）
  List<BetRecord> _applyLocalFilter(List<BetRecord> src, RecordQuery? q) {
    if (q == null) return src;
    return src.where((e) {
      final okMember = q.memberId == null || e.memberId.contains(q.memberId!);
      final okCate =
          q.gameCategory == null || e.gameName.startsWith(q.gameCategory!);
      return okMember && okCate;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: Text(widget.title),
      ),
      body: Container(
        padding: EdgeInsets.fromLTRB(
          scale.width(12),
          scale.height(14),
          scale.width(12),
          scale.height(12),
        ),
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: BorderRadius.circular(scale.radius(4)),
          border: Border.all(
            color: JobsDemoColors.divider(context),
          ),
        ),
        margin: EdgeInsets.all(scale.width(12)),
        child: Column(
          children: [
            RecordSearchBar(
              categories: const ['全部', 'MG电子', 'AG真人', 'PG电子'],
              onSearch: (q) async {
                _lastQuery = q;
                await _refresh(); // 搜索后重置分页并重新加载
              },
            ),
            SizedBox(
              height: scale.height(8),
            ),
            Expanded(
              child: RefreshIndicator(
                color: colors.onPrimary,
                backgroundColor: colors.primary,
                onRefresh: _refresh,
                child: _buildListView(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListView(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final view = _applyLocalFilter(_data, null);

    Widget inner;
    if (view.isEmpty) {
      inner = ListView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        children: [
          SizedBox(
            height: scale.height(280),
            child: JobsEmptyState(
              title: '暂无数据',
              onReload: _refresh,
            ),
          ),
        ],
      );
    } else {
      inner = ListView.builder(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: EdgeInsets.only(
          bottom: scale.height(12),
        ),
        itemCount: view.length + 1,
        itemBuilder: (context, i) {
          if (i < view.length) {
            return BetRecordTile(
              record: view[i],
              memberQuery: _lastQuery?.memberId ?? '',
            );
          }
          return _buildFooter(context);
        },
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        // 1) 只关心在“底部”的越界（向上拉）
        if (n is OverscrollNotification) {
          final atBottom = n.metrics.pixels >= n.metrics.maxScrollExtent;
          if (atBottom && n.overscroll > 0) {
            _pullUpExtent += n.overscroll;
            final ready = _pullUpExtent >= _pullUpTrigger;
            if (ready != _readyToReleaseToLoad) {
              setState(() => _readyToReleaseToLoad = ready);
            }
          }
        }

        // 2) 手指松开且滚动停止：如果达到阈值就加载
        if (n is ScrollEndNotification) {
          if (_readyToReleaseToLoad && !_isLoadingMore && _hasMore) {
            _pullUpExtent = 0;
            _readyToReleaseToLoad = false;
            _loadMore(); // 触发加载更多
          } else {
            // 没达阈值或不该加载时，重置
            _pullUpExtent = 0;
            if (_readyToReleaseToLoad) {
              setState(() => _readyToReleaseToLoad = false);
            }
          }
        }
        return false; // 不拦截，继续向下分发
      },
      child: inner,
    );
  }

  Widget _buildFooter(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    if (_isLoadingMore) {
      return Padding(
        padding: EdgeInsets.symmetric(
          vertical: scale.height(12),
        ),
        child: Center(
          child: SizedBox.square(
            dimension: scale.width(18),
            child: CircularProgressIndicator(
              strokeWidth: scale.radius(2),
              color: colors.primary,
            ),
          ),
        ),
      );
    }

    final String message;
    if (!_hasMore) {
      message = '— 没有更多了 —';
    } else {
      message = _readyToReleaseToLoad ? '释放加载更多' : '上拉加载更多';
    }
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: scale.height(_hasMore ? 16 : 12),
      ),
      child: Center(
        child: Text(
          message,
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: scale.font(12),
          ),
        ),
      ),
    );
  }
}

/// =============================== 搜索条（自包含） ===============================
class RecordSearchBar extends StatefulWidget {
  final List<String> categories; // 含“全部”
  final FutureOr<void> Function(RecordQuery query) onSearch;
  const RecordSearchBar({
    super.key,
    required this.categories,
    required this.onSearch,
  });

  @override
  State<RecordSearchBar> createState() => _RecordSearchBarState();
}

class _RecordSearchBarState extends State<RecordSearchBar> {
  final TextEditingController _memberCtrl = TextEditingController();
  late String _category;

  @override
  void initState() {
    super.initState();
    _category = widget.categories.first; // 默认“全部”
  }

  @override
  void dispose() {
    _memberCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    final fieldHeight = scale.height(36);
    final fieldStyle = TextStyle(
      color: colors.onSurface,
      fontSize: scale.font(14),
    );
    final fieldFill = colors.surfaceContainerHigh;
    final divider = JobsDemoColors.divider(context);
    return Row(
      children: [
        // 会员ID输入
        Expanded(
          child: SizedBox(
            height: fieldHeight,
            child: TextField(
              controller: _memberCtrl,
              cursorColor: colors.primary,
              style: fieldStyle,
              decoration: InputDecoration(
                hintText: '会员ID（可选）',
                hintStyle: fieldStyle.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: scale.width(12),
                  vertical: scale.height(8),
                ),
                filled: true,
                fillColor: fieldFill,
                enabledBorder: _border(scale, divider),
                focusedBorder: _border(
                  scale,
                  colors.primary,
                  width: 1.2,
                ),
                isDense: true,
              ),
            ),
          ),
        ),
        SizedBox(
          width: scale.width(8),
        ),
        // 分类下拉
        SizedBox(
          width: scale.width(140),
          height: fieldHeight,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fieldFill,
              borderRadius: BorderRadius.circular(scale.radius(6)),
              border: Border.all(
                color: divider,
                width: scale.radius(1),
                strokeAlign: BorderSide.strokeAlignOutside,
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: scale.width(8),
              ),
              child: DropdownButton<String>(
                value: _category,
                isExpanded: true,
                isDense: true,
                underline: const SizedBox.shrink(),
                iconEnabledColor: colors.primary,
                dropdownColor: fieldFill,
                style: fieldStyle,
                items: widget.categories
                    .map((e) => DropdownMenuItem<String>(
                          value: e,
                          child: Text(e),
                        ))
                    .toList(),
                onChanged: (v) => setState(() {
                  if (v != null) _category = v;
                }),
              ),
            ),
          ),
        ),
        SizedBox(
          width: scale.width(8),
        ),
        // 搜索按钮
        SizedBox(
          height: fieldHeight,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              padding: EdgeInsets.symmetric(
                horizontal: scale.width(14),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(scale.radius(6)),
              ),
            ),
            onPressed: () {
              final cate = _category == '全部' ? null : _category;
              widget.onSearch(RecordQuery(
                memberId: _memberCtrl.text.trim().isEmpty
                    ? null
                    : _memberCtrl.text.trim(),
                gameCategory: cate,
              ));
            },
            child: Text(
              '搜索',
              style: TextStyle(
                fontSize: scale.font(14),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(
    JobsDemoScale scale,
    Color color, {
    double width = 1,
  }) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(scale.radius(6)),
        borderSide: BorderSide(
          color: color,
          width: scale.radius(width),
        ),
      );
}

/// =============================== 列表项（自包含） ===============================
class BetRecordTile extends StatelessWidget {
  final BetRecord record;
  final String memberQuery;
  const BetRecordTile({
    super.key,
    required this.record,
    this.memberQuery = '',
  });

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    final amountYuan = (record.amount / 100).toStringAsFixed(2);
    final (statusBackground, statusColor) = switch (record.status) {
      BetStatus.success => (colors.primaryContainer, colors.onPrimaryContainer),
      BetStatus.fail => (colors.errorContainer, colors.onErrorContainer),
    };
    final timeStr =
        "${record.betTime.year.toString().padLeft(4, '0')}-${record.betTime.month.toString().padLeft(2, '0')}-${record.betTime.day.toString().padLeft(2, '0')} "
        "${record.betTime.hour.toString().padLeft(2, '0')}:${record.betTime.minute.toString().padLeft(2, '0')}:${record.betTime.second.toString().padLeft(2, '0')}";

    return Container(
      margin: EdgeInsets.only(
        bottom: scale.height(8),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: scale.width(12),
        vertical: scale.height(10),
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(scale.radius(6)),
        border: Border.all(
          color: JobsDemoColors.divider(context),
        ),
      ),
      child: Row(
        children: [
          // 左：游戏名 + 订单/时间
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.gameName,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: scale.font(14),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(
                  height: scale.height(6),
                ),
                Wrap(
                  spacing: scale.width(12),
                  runSpacing: scale.height(4),
                  children: [
                    _kv(
                      context,
                      '会员',
                      record.memberId,
                      query: memberQuery,
                    ),
                    _kv(context, '单号', record.orderNo),
                  ],
                ),
                SizedBox(
                  height: scale.height(4),
                ),
                _kv(context, '时间', timeStr),
              ],
            ),
          ),
          // 右：金额 + 状态
          SizedBox(
            width: scale.width(8),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '¥$amountYuan',
                style: TextStyle(
                  color: colors.primary,
                  fontSize: scale.font(16),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(
                height: scale.height(6),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: scale.width(8),
                  vertical: scale.height(2),
                ),
                decoration: BoxDecoration(
                  color: statusBackground,
                  borderRadius: BorderRadius.circular(scale.radius(999)),
                  border: Border.all(
                    color: statusColor,
                    width: scale.radius(.8),
                  ),
                ),
                child: Text(
                  record.status == BetStatus.success ? '成功' : '失败',
                  style: TextStyle(
                    color: statusColor,
                    fontSize: scale.font(12),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kv(
    BuildContext context,
    String k,
    String v, {
    String query = '',
  }) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$k：',
            style: TextStyle(
              color: colors.onSurfaceVariant,
            ),
          ),
          jobsSearchHighlight(
            context,
            v,
            query,
            style: TextStyle(
              color: colors.onSurface,
            ),
          ),
        ],
      ),
      style: TextStyle(
        fontSize: scale.font(12),
      ),
    );
  }
}
