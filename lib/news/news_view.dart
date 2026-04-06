import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'news_controller.dart';
import 'widgets/news_card.dart';
import 'widgets/news_detail_view.dart';
import 'widgets/util_tab_view.dart';
import 'widgets/login_view.dart';
import '../utils/app_theme.dart';
import '../utils/util_state_controller.dart';
import '../core/news_api/models/article.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  ROOT
// ─────────────────────────────────────────────────────────────────────────────
class NewsView extends StatefulWidget {
  const NewsView({super.key});
  @override
  State<NewsView> createState() => _NewsViewState();
}

class _NewsViewState extends State<NewsView> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NewsController>().initAll();
    });
  }

  void _goDetail(BuildContext ctx, Article article, List<Article> all) {
    final related = all.where((a) => a.url != article.url).toList();
    Navigator.push(ctx, MaterialPageRoute(
      builder: (_) => NewsDetailView(article: article, related: related),
    ));
  }

  void _goLogin() => Navigator.push(
        context, MaterialPageRoute(builder: (_) => const LoginView()));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.cBg,
      body: IndexedStack(
        index: _tab,
        children: [
          _HomeTab(onTap: _goDetail, onLoginTap: _goLogin),
          _CategoryTab(onTap: _goDetail),
          _HotTab(onTap: _goDetail),
          const _VideoTab(),
          UtilTabView(onLoginTap: _goLogin),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        current: _tab,
        onChange: (i) => setState(() => _tab = i),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  BOTTOM NAV
// ─────────────────────────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int current;
  final ValueChanged<int> onChange;
  const _BottomNav({required this.current, required this.onChange});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cBg,
        border: Border(top: BorderSide(color: context.cDivider, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              _NavBtn(icon: Icons.home_outlined,       activeIcon: Icons.home,
                  label: 'Trang chủ',  index: 0, current: current, onChange: onChange),
              _NavBtn(icon: Icons.grid_view_outlined,  activeIcon: Icons.grid_view,
                  label: 'Chuyên mục', index: 1, current: current, onChange: onChange),
              Expanded(
                child: GestureDetector(
                  onTap: () => onChange(2),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 42, height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.hotRed,
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: const Center(
                          child: Icon(Icons.local_fire_department,
                              color: Colors.white, size: 20),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text('Tin nóng',
                          style: TextStyle(
                            color: current == 2 ? AppColors.hotRed : context.cTextLow,
                            fontSize: 10,
                            fontWeight: current == 2 ? FontWeight.w600 : FontWeight.normal,
                          )),
                    ],
                  ),
                ),
              ),
              _NavBtn(icon: Icons.play_circle_outline, activeIcon: Icons.play_circle,
                  label: 'Video',      index: 3, current: current, onChange: onChange),
              _NavBtn(icon: Icons.apps_outlined,       activeIcon: Icons.apps,
                  label: 'Tien ich',   index: 4, current: current, onChange: onChange),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBtn extends StatelessWidget {
  final IconData icon, activeIcon;
  final String label;
  final int index, current;
  final ValueChanged<int> onChange;
  const _NavBtn({
    required this.icon, required this.activeIcon, required this.label,
    required this.index, required this.current, required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    final active = current == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChange(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(active ? activeIcon : icon,
                color: active ? AppColors.primary : context.cTextLow, size: 23),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                  color: active ? AppColors.primary : context.cTextLow,
                  fontSize: 10,
                  fontWeight: active ? FontWeight.w600 : FontWeight.normal,
                )),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  TAB 0 – TRANG CHU
// ─────────────────────────────────────────────────────────────────────────────
typedef _OnTap = void Function(BuildContext, Article, List<Article>);

class _HomeTab extends StatelessWidget {
  final _OnTap onTap;
  final VoidCallback onLoginTap;
  const _HomeTab({required this.onTap, required this.onLoginTap});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.cBg,
      body: NestedScrollView(
        headerSliverBuilder: (ctx, _) => [
          _DanTriAppBar(onLoginTap: onLoginTap),
        ],
        body: Consumer<NewsController>(
          builder: (ctx, ctrl, _) => switch (ctrl.homeState) {
            NewsState.loading => _LoadingList(),
            NewsState.error   => _ErrorBox(msg: ctrl.homeError!, onRetry: ctrl.loadHome),
            NewsState.loaded when ctrl.homeArticles.isEmpty => _EmptyBox(),
            _ => _HomeBody(
                articles: ctrl.homeArticles,
                onTap: (a) => onTap(ctx, a, ctrl.homeArticles),
              ),
          },
        ),
      ),
    );
  }
}

// ── AppBar ────────────────────────────────────────────────────────────────────
class _DanTriAppBar extends StatefulWidget {
  final VoidCallback onLoginTap;
  const _DanTriAppBar({required this.onLoginTap});
  @override
  State<_DanTriAppBar> createState() => _DanTriAppBarState();
}

class _DanTriAppBarState extends State<_DanTriAppBar> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      // TODO: connect SearchController
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      floating: false,
      backgroundColor: context.cBg,
      expandedHeight: 0,
      toolbarHeight: 0,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(148),
        child: _HeaderBlock(
          searchCtrl: _searchCtrl,
          onChanged: _onChanged,
          onLoginTap: widget.onLoginTap,
        ),
      ),
    );
  }
}

class _HeaderBlock extends StatelessWidget {
  final TextEditingController searchCtrl;
  final ValueChanged<String> onChanged;
  final VoidCallback onLoginTap;
  const _HeaderBlock({
    required this.searchCtrl, required this.onChanged, required this.onLoginTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.cBg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top bar
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onLoginTap,
                  child: Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.cSurface,
                      border: Border.all(color: context.cDivider),
                    ),
                    child: Icon(Icons.person_outline,
                        color: context.cTextMed, size: 22),
                  ),
                ),
                const Spacer(),
                RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(
                        text: 'DAN ',
                        style: TextStyle(
                          color: Color(0xFF00C070),
                          fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 2,
                        ),
                      ),
                      TextSpan(
                        text: 'TRI',
                        style: TextStyle(
                          color: Color(0xFF00C070),
                          fontSize: 26, fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic, letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    GestureDetector(
                      onTap: () {},
                      child: Container(
                        width: 38, height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.cSurface,
                          border: Border.all(color: context.cDivider),
                        ),
                        child: Icon(Icons.notifications_outlined,
                            color: context.cTextMed, size: 20),
                      ),
                    ),
                    Positioned(
                      top: 4, right: 4,
                      child: Container(
                        width: 12, height: 12,
                        decoration: const BoxDecoration(
                            color: AppColors.primary, shape: BoxShape.circle),
                        child: const Center(
                          child: Text('4',
                              style: TextStyle(color: Colors.white, fontSize: 7)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: context.cSurface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: context.cDivider),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  Icon(Icons.search, color: context.cTextLow, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: searchCtrl,
                      onChanged: onChanged,
                      style: TextStyle(color: context.cTextHigh, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Tim kiem tin tuc...',
                        hintStyle: TextStyle(color: context.cTextLow, fontSize: 13),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  if (searchCtrl.text.isNotEmpty)
                    GestureDetector(
                      onTap: () { searchCtrl.clear(); onChanged(''); },
                      child: Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Icon(Icons.clear, color: context.cTextLow, size: 18),
                      ),
                    )
                  else
                    const SizedBox(width: 14),
                ],
              ),
            ),
          ),
          // Pinned widgets strip
          _PinnedStrip(),
          Container(height: 0.5, color: context.cDivider),
        ],
      ),
    );
  }
}

// ── Pinned strip ──────────────────────────────────────────────────────────────
class _PinnedStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final pinned = context.watch<UtilStateController>().pinned;
    if (pinned.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 106,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        itemCount: pinned.length,
        itemBuilder: (_, i) => _PinnedCard(item: pinned[i]),
      ),
    );
  }
}

class _PinnedCard extends StatelessWidget {
  final UtilItem item;
  const _PinnedCard({required this.item});

  @override
  Widget build(BuildContext context) {
    if (item.label == 'Am lich')   return _CalendarCard();
    if (item.label == 'Thoi tiet') return _WeatherCard();
    if (item.label == 'Gia vang')  return _GoldCard();
    if (item.label == 'Gia xang')  return _FuelCard();
    // Vietnamese labels without diacritics for matching
    switch (item.label) {
      case '\u00c2m l\u1ecbch':  return _CalendarCard();
      case 'Th\u1eddi ti\u1ebft': return _WeatherCard();
      case 'Gi\u00e1 v\u00e0ng': return _GoldCard();
      case 'Gi\u00e1 x\u0103ng': return _FuelCard();
    }
    return _GenericCard(item: item);
  }
}

class _CardShell extends StatelessWidget {
  final Widget child;
  const _CardShell({required this.child});
  @override
  Widget build(BuildContext context) => Container(
        width: 128, height: 90,
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: context.cSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.cDivider),
        ),
        child: child,
      );
}

class _CalendarCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.calendar_month, color: Color(0xFFE53935), size: 13),
            const SizedBox(width: 3),
            Text(days[now.weekday % 7],
                style: TextStyle(color: context.cTextMed, fontSize: 10)),
          ]),
          const SizedBox(height: 2),
          Text('${now.day}',
              style: TextStyle(
                  color: context.cTextHigh, fontSize: 30,
                  fontWeight: FontWeight.w900, height: 1.1)),
          Text('Thang ${now.month}',
              style: TextStyle(color: context.cTextMed, fontSize: 10)),
          Text('19/2 AL',
              style: const TextStyle(color: AppColors.primary,
                  fontSize: 9, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _CardShell(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.cloud, color: Color(0xFF1E88E5), size: 13),
              const SizedBox(width: 3),
              Text('Ha Noi',
                  style: TextStyle(color: context.cTextMed, fontSize: 10)),
            ]),
            const SizedBox(height: 4),
            Row(children: [
              const Text('?', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 4),
              Text('32degC',
                  style: TextStyle(
                      color: context.cTextHigh, fontSize: 18,
                      fontWeight: FontWeight.w800)),
            ]),
            Text('Do am 75%',
                style: TextStyle(color: context.cTextMed, fontSize: 10)),
          ],
        ),
      );
}

class _GoldCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _CardShell(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.monetization_on,
                  color: Color(0xFFFFB300), size: 13),
              const SizedBox(width: 3),
              Text('Gia vang',
                  style: TextStyle(color: context.cTextMed, fontSize: 10)),
            ]),
            const SizedBox(height: 4),
            Text('17.5tr',
                style: TextStyle(
                    color: context.cTextHigh, fontSize: 20,
                    fontWeight: FontWeight.w800, height: 1.1)),
            Text('Ban: 17.8tr',
                style: TextStyle(color: context.cTextMed, fontSize: 10)),
            Row(children: [
              const Icon(Icons.arrow_drop_up, color: AppColors.live, size: 14),
              const Text('+0.3%',
                  style: TextStyle(color: AppColors.live, fontSize: 9,
                      fontWeight: FontWeight.w600)),
            ]),
          ],
        ),
      );
}

class _FuelCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _CardShell(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.local_gas_station,
                  color: Color(0xFF43A047), size: 13),
              const SizedBox(width: 3),
              Text('Gia xang',
                  style: TextStyle(color: context.cTextMed, fontSize: 10)),
            ]),
            const SizedBox(height: 4),
            Text('21,310d',
                style: TextStyle(
                    color: context.cTextHigh, fontSize: 17,
                    fontWeight: FontWeight.w800, height: 1.1)),
            Text('RON 95-III',
                style: TextStyle(color: context.cTextMed, fontSize: 10)),
            Text('Khong doi',
                style: TextStyle(color: context.cTextLow, fontSize: 9)),
          ],
        ),
      );
}

class _GenericCard extends StatelessWidget {
  final UtilItem item;
  const _GenericCard({required this.item});
  @override
  Widget build(BuildContext context) => _CardShell(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icon, color: item.color, size: 28),
            const SizedBox(height: 6),
            Text(item.label,
                style: TextStyle(color: context.cTextMed, fontSize: 10),
                textAlign: TextAlign.center, maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      );
}

// ── Home body ─────────────────────────────────────────────────────────────────
class _HomeBody extends StatelessWidget {
  final List<Article> articles;
  final void Function(Article) onTap;
  const _HomeBody({required this.articles, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (articles.isEmpty) return _EmptyBox();
    final featured = articles.first;
    final rest = articles.skip(1).toList();
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context.read<NewsController>().loadHome(refresh: true),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          const SizedBox(height: 16),
          NewsCard(article: featured, style: CardStyle.featured,
              onTap: () => onTap(featured)),
          Container(height: 1, color: context.cDivider),
          ...rest.map((a) => Column(children: [
                NewsCard(article: a, style: CardStyle.compact,
                    onTap: () => onTap(a)),
                Container(height: 1, color: context.cDivider),
              ])),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  TAB 1 – CHUYEN MUC  (fix: TabController thu cong, bo DefaultTabController
//  de tranh BOTTOM OVERFLOWED)
// ─────────────────────────────────────────────────────────────────────────────
class _CategoryTab extends StatefulWidget {
  final _OnTap onTap;
  const _CategoryTab({required this.onTap});
  @override
  State<_CategoryTab> createState() => _CategoryTabState();
}

class _CategoryTabState extends State<_CategoryTab>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  @override
  bool get wantKeepAlive => true;

  late final TabController _tc;

  @override
  void initState() {
    super.initState();
    _tc = TabController(length: kCategories.length, vsync: this);
    _tc.addListener(() {
      if (_tc.indexIsChanging) return;
      context.read<NewsController>().loadCategory(_tc.index);
    });
  }

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Consumer<NewsController>(
      builder: (ctx, ctrl, _) {
        return Scaffold(
          backgroundColor: context.cBg,
          appBar: AppBar(
            backgroundColor: context.cBg,
            toolbarHeight: 0, elevation: 0,
            bottom: TabBar(
              controller: _tc,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: AppColors.primary,
              indicatorWeight: 2.5,
              labelColor: context.cTextHigh,
              unselectedLabelColor: context.cTextLow,
              labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              unselectedLabelStyle: const TextStyle(fontSize: 14),
              tabs: kCategories.map((c) => Tab(text: c.label, height: 44)).toList(),
            ),
          ),
          body: _buildBody(ctx, ctrl),
        );
      },
    );
  }

  Widget _buildBody(BuildContext ctx, NewsController ctrl) {
    switch (ctrl.categoryState) {
      case NewsState.loading:
        return _LoadingList();
      case NewsState.error:
        return _ErrorBox(
            msg: ctrl.categoryError!,
            onRetry: () => ctrl.loadCategory(ctrl.selectedCategoryIndex));
      case NewsState.loaded when ctrl.categoryArticles.isEmpty:
        return _EmptyBox();
      default:
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => ctrl.loadCategory(ctrl.selectedCategoryIndex),
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: ctrl.categoryArticles.length,
            separatorBuilder: (_, __) =>
                Container(height: 1, color: ctx.cDivider),
            itemBuilder: (_, i) {
              final a = ctrl.categoryArticles[i];
              return NewsCard(
                article: a,
                style: i == 0 ? CardStyle.featured : CardStyle.list,
                onTap: () => widget.onTap(ctx, a, ctrl.categoryArticles),
              );
            },
          ),
        );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  TAB 2 – TIN NONG
// ─────────────────────────────────────────────────────────────────────────────
class _HotTab extends StatelessWidget {
  final _OnTap onTap;
  const _HotTab({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Consumer<NewsController>(
      builder: (ctx, ctrl, _) => Scaffold(
        backgroundColor: context.cBg,
        body: switch (ctrl.hotState) {
          NewsState.loading => _LoadingList(header: true),
          NewsState.error   => _ErrorBox(msg: ctrl.hotError!, onRetry: ctrl.loadHot),
          NewsState.loaded when ctrl.hotArticles.isEmpty => _EmptyBox(),
          _ => RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => ctrl.loadHot(refresh: true),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Container(
                      color: AppColors.hotRed,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.local_fire_department,
                              color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          Text('Tin nong cap nhat',
                              style: TextStyle(color: Colors.white,
                                  fontSize: 17, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) {
                        final a = ctrl.hotArticles[i];
                        return _HotItem(
                            article: a,
                            onTap: () => onTap(ctx, a, ctrl.hotArticles));
                      },
                      childCount: ctrl.hotArticles.length,
                    ),
                  ),
                ],
              ),
            ),
        },
      ),
    );
  }
}

class _HotItem extends StatelessWidget {
  final Article article;
  final VoidCallback onTap;
  const _HotItem({required this.article, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (article.urlToImage != null)
            CachedNetworkImage(
              imageUrl: article.urlToImage!,
              width: double.infinity, height: 210, fit: BoxFit.cover,
              placeholder: (_, __) =>
                  Container(height: 210, color: context.cSurface),
              errorWidget: (_, __, ___) =>
                  Container(height: 210, color: context.cSurface),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(article.title,
                    style: TextStyle(color: context.cTextHigh,
                        fontSize: 19, fontWeight: FontWeight.w800, height: 1.3)),
                const SizedBox(height: 8),
                if (article.description != null)
                  Text(article.description!,
                      style: TextStyle(
                          color: context.cTextMed, fontSize: 14, height: 1.5),
                      maxLines: 3, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 10),
                Row(children: [
                  const Icon(Icons.local_fire_department,
                      color: AppColors.hotRed, size: 15),
                  const SizedBox(width: 4),
                  Text(article.timeAgo,
                      style: TextStyle(color: context.cTextLow, fontSize: 12)),
                  const Spacer(),
                  Icon(Icons.bookmark_border,
                      color: context.cTextLow, size: 18),
                ]),
              ],
            ),
          ),
          Container(height: 8, color: context.cSurface),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  TAB 3 – VIDEO
// ─────────────────────────────────────────────────────────────────────────────
class _VideoTab extends StatelessWidget {
  const _VideoTab();
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: context.cBg,
        appBar: AppBar(
          title: Text('Video',
              style: TextStyle(color: context.cTextHigh)),
          backgroundColor: context.cBg,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: context.cDivider),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.play_circle_outline, color: context.cTextLow, size: 64),
              const SizedBox(height: 12),
              Text('Tinh nang Video se co trong phien ban tiep theo',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.cTextLow, fontSize: 15)),
            ],
          ),
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  SHARED WIDGETS
// ─────────────────────────────────────────────────────────────────────────────
class _LoadingList extends StatelessWidget {
  final bool header;
  const _LoadingList({this.header = false});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          if (header)
            Container(
              color: AppColors.hotRed,
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: const Center(
                child: Text('Tin nong cap nhat',
                    style: TextStyle(color: Colors.white,
                        fontSize: 17, fontWeight: FontWeight.w800)),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: List.generate(5, (i) => Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Skel(height: i == 0 ? 200 : 14, radius: i == 0 ? 8 : 4),
                    const SizedBox(height: 10),
                    _Skel(height: 14),
                    const SizedBox(height: 6),
                    _Skel(height: 14, width: 220),
                    const SizedBox(height: 6),
                    _Skel(height: 11, width: 120),
                  ],
                ),
              )),
            ),
          ),
        ],
      ),
    );
  }
}

class _Skel extends StatefulWidget {
  final double height;
  final double? width;
  final double radius;
  const _Skel({required this.height, this.width, this.radius = 4});
  @override
  State<_Skel> createState() => _SkelState();
}

class _SkelState extends State<_Skel> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _a;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _a = Tween(begin: 0.4, end: 0.9).animate(_c);
  }
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _a,
        builder: (_, __) => Container(
          width: widget.width, height: widget.height,
          decoration: BoxDecoration(
            color: context.cSurfaceHigh.withOpacity(_a.value),
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        ),
      );
}

class _ErrorBox extends StatelessWidget {
  final String msg;
  final VoidCallback onRetry;
  const _ErrorBox({required this.msg, required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.wifi_off_outlined, color: context.cTextLow, size: 56),
              const SizedBox(height: 16),
              Text(msg, textAlign: TextAlign.center,
                  style: TextStyle(color: context.cTextMed,
                      fontSize: 14, height: 1.5)),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Thu lai'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ),
      );
}

class _EmptyBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 80),
          child: Column(children: [
            Icon(Icons.article_outlined, color: context.cTextLow, size: 56),
            const SizedBox(height: 12),
            Text('Khong co bai viet',
                style: TextStyle(color: context.cTextLow, fontSize: 15)),
          ]),
        ),
      );
}