import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/news_api/models/article.dart';
import '../../utils/app_theme.dart';

enum CardStyle { featured, compact, list }

class NewsCard extends StatelessWidget {
  final Article article;
  final VoidCallback onTap;
  final CardStyle style;

  const NewsCard({
    super.key,
    required this.article,
    required this.onTap,
    this.style = CardStyle.compact,
  });

  @override
  Widget build(BuildContext context) {
    return switch (style) {
      CardStyle.featured => _FeaturedCard(article: article, onTap: onTap),
      CardStyle.compact  => _CompactCard(article: article, onTap: onTap),
      CardStyle.list     => _ListCard(article: article, onTap: onTap),
    };
  }
}

// ── Featured ─────────────────────────────────────────────────────────────────
class _FeaturedCard extends StatelessWidget {
  final Article article;
  final VoidCallback onTap;
  const _FeaturedCard({required this.article, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _NetImage(url: article.urlToImage, height: 220),
          ),
          const SizedBox(height: 12),
          Text(
            article.title,
            style: Theme.of(context).textTheme.headlineLarge,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          if (article.description != null && article.description!.isNotEmpty)
            Text(
              article.description!,
              style: Theme.of(context).textTheme.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          const SizedBox(height: 8),
          _MetaRow(article: article),
        ],
      ),
    );
  }
}

// ── Compact ──────────────────────────────────────────────────────────────────
class _CompactCard extends StatelessWidget {
  final Article article;
  final VoidCallback onTap;
  const _CompactCard({required this.article, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SourceBadge(article.source.name),
                  const SizedBox(height: 4),
                  Text(
                    article.title,
                    style: Theme.of(context).textTheme.headlineMedium,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  _MetaRow(article: article),
                ],
              ),
            ),
            if (article.urlToImage != null) ...[
              const SizedBox(width: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: _NetImage(
                    url: article.urlToImage, width: 100, height: 76),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── List ─────────────────────────────────────────────────────────────────────
class _ListCard extends StatelessWidget {
  final Article article;
  final VoidCallback onTap;
  const _ListCard({required this.article, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SourceBadge(article.source.name),
            const SizedBox(height: 6),
            Text(
              article.title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            if (article.description != null &&
                article.description!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                article.description!,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 6),
            _MetaRow(article: article),
          ],
        ),
      ),
    );
  }
}

// ── Shared helpers ───────────────────────────────────────────────────────────
class _SourceBadge extends StatelessWidget {
  final String name;
  const _SourceBadge(this.name);

  @override
  Widget build(BuildContext context) {
    if (name.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: context.cBadge,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.primary.withOpacity(0.25)),
      ),
      child: Text(
        name,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final Article article;
  const _MetaRow({required this.article});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 6, height: 6,
          decoration: const BoxDecoration(
              color: AppColors.live, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(article.timeAgo,
            style: TextStyle(color: context.cTextLow, fontSize: 12)),
        if (article.author != null && article.author!.isNotEmpty) ...[
          const SizedBox(width: 8),
          Text('·', style: TextStyle(color: context.cTextLow)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              article.author!,
              style: TextStyle(color: context.cTextLow, fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }
}

class _NetImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double height;
  const _NetImage({this.url, this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty)
      return _Placeholder(width: width, height: height);
    return CachedNetworkImage(
      imageUrl: url!,
      width: width,
      height: height,
      fit: BoxFit.cover,
      placeholder: (_, __) => _Shimmer(width: width, height: height),
      errorWidget: (_, __, ___) => _Placeholder(width: width, height: height),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final double? width;
  final double height;
  const _Placeholder({this.width, required this.height});

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        color: context.cSurfaceHigh,
        child: Center(
          child: Icon(Icons.image_not_supported_outlined,
              color: context.cTextLow, size: 28),
        ),
      );
}

class _Shimmer extends StatefulWidget {
  final double? width;
  final double height;
  const _Shimmer({this.width, required this.height});

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000))
      ..repeat(reverse: true);
    _anim = Tween(begin: 0.3, end: 0.7).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: widget.width,
        height: widget.height,
        color: context.cSurfaceHigh.withOpacity(_anim.value + 0.3),
      ),
    );
  }
}