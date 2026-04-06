import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/news_api/models/article.dart';
import '../../utils/app_theme.dart';
import 'news_card.dart';

class NewsDetailView extends StatefulWidget {
  final Article article;
  final List<Article> related;

  const NewsDetailView({
    super.key,
    required this.article,
    this.related = const [],
  });

  @override
  State<NewsDetailView> createState() => _NewsDetailViewState();
}

class _NewsDetailViewState extends State<NewsDetailView> {
  bool _bookmarked = false;
  final _scrollCtrl = ScrollController();
  double _offset = 0;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(
        () => setState(() => _offset = _scrollCtrl.offset));
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  bool get _titleVisible => _offset > 220;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.cBg,
      body: CustomScrollView(
        controller: _scrollCtrl,
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: context.cBg,
            elevation: _titleVisible ? 1 : 0,
            leading: _CircleBtn(
              icon: Icons.arrow_back_ios_new,
              onTap: () => Navigator.pop(context),
            ),
            actions: [
              _CircleBtn(icon: Icons.share_outlined, onTap: _share),
              _CircleBtn(
                icon: _bookmarked
                    ? Icons.bookmark
                    : Icons.bookmark_border,
                color: _bookmarked ? AppColors.primary : null,
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() => _bookmarked = !_bookmarked);
                },
              ),
              const SizedBox(width: 4),
            ],
            title: AnimatedOpacity(
              opacity: _titleVisible ? 1 : 0,
              duration: const Duration(milliseconds: 180),
              child: Text(
                widget.article.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: context.cTextHigh,
                    fontSize: 14,
                    fontWeight: FontWeight.w600),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (widget.article.urlToImage != null)
                    CachedNetworkImage(
                      imageUrl: widget.article.urlToImage!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          Container(color: context.cSurface),
                      errorWidget: (_, __, ___) =>
                          Container(color: context.cSurface),
                    )
                  else
                    Container(color: context.cSurface),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                        stops: [0.45, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          widget.article.source.name.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Row(
                        children: [
                          Container(
                            width: 6, height: 6,
                            decoration: const BoxDecoration(
                                color: AppColors.live,
                                shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 5),
                          Text(widget.article.timeAgo,
                              style: TextStyle(
                                  color: context.cTextLow, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Text(
                    widget.article.title,
                    style: TextStyle(
                      color: context.cTextHigh,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (widget.article.description != null &&
                      widget.article.description!.isNotEmpty)
                    Text(
                      widget.article.description!,
                      style: TextStyle(
                        color: context.cTextHigh,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        height: 1.65,
                      ),
                    ),

                  const SizedBox(height: 16),
                  Container(height: 1, color: context.cDivider),
                  const SizedBox(height: 16),

                  if (widget.article.author != null &&
                      widget.article.author!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        children: [
                          Container(
                            width: 38, height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.person,
                                color: AppColors.primary, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(widget.article.author!,
                                  style: TextStyle(
                                    color: context.cTextHigh,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  )),
                              Text(widget.article.source.name,
                                  style: TextStyle(
                                      color: context.cTextLow,
                                      fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ),

                  if (widget.article.content != null &&
                      widget.article.content!.isNotEmpty)
                    _buildContent(context, widget.article.content!),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _openUrl,
                      icon: const Icon(Icons.open_in_browser, size: 18),
                      label: const Text('Đọc đầy đủ trên trang gốc'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),

                  if (widget.related.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        Container(
                          width: 4, height: 20,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('Tin liên quan',
                            style: TextStyle(
                              color: context.cTextHigh,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            )),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ...widget.related.take(4).map((a) => Column(
                          children: [
                            NewsCard(
                              article: a,
                              style: CardStyle.compact,
                              onTap: () => Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => NewsDetailView(
                                    article: a,
                                    related: widget.related
                                        .where((x) => x.url != a.url)
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                            Container(
                                height: 1, color: context.cDivider),
                          ],
                        )),
                  ],
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, String raw) {
    final cleaned =
        raw.replaceAll(RegExp(r'\[\+\d+ chars\]'), '').trim();
    final paragraphs =
        cleaned.split('\n').where((p) => p.trim().isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: paragraphs
          .map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(p.trim(),
                    style: TextStyle(
                      color: context.cTextMed,
                      fontSize: 15,
                      height: 1.7,
                    )),
              ))
          .toList(),
    );
  }

  Future<void> _openUrl() async {
    if (widget.article.url.isEmpty) return;
    final uri = Uri.parse(widget.article.url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _share() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Chia sẻ: ${widget.article.url}'),
      backgroundColor: context.cSurface,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      duration: const Duration(seconds: 2),
    ));
  }
}

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
  const _CircleBtn({required this.icon, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 3),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.45),
          shape: BoxShape.circle,
        ),
        child: Icon(icon,
            color: color ?? context.cTextHigh, size: 19),
      ),
    );
  }
}