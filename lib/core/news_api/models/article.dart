import 'source.dart';

class Article {
  final Source source;
  final String? author;
  final String title;
  final String? description;
  final String url;
  final String? urlToImage;
  final String publishedAt;
  final String? content;

  const Article({
    required this.source,
    this.author,
    required this.title,
    this.description,
    required this.url,
    this.urlToImage,
    required this.publishedAt,
    this.content,
  });

  factory Article.fromJson(Map<String, dynamic> json) => Article(
        source: Source.fromJson(json['source'] as Map<String, dynamic>),
        author: json['author'] as String?,
        title: json['title'] as String? ?? '',
        description: json['description'] as String?,
        url: json['url'] as String? ?? '',
        urlToImage: json['urlToImage'] as String?,
        publishedAt: json['publishedAt'] as String? ?? '',
        content: json['content'] as String?,
      );

  /// Trả về thời gian dạng "X phút/giờ/ngày trước"
  String get timeAgo {
    try {
      final dt = DateTime.parse(publishedAt).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
      if (diff.inHours < 24) return '${diff.inHours} giờ trước';
      return '${diff.inDays} ngày trước';
    } catch (_) {
      return publishedAt.length >= 10 ? publishedAt.substring(0, 10) : publishedAt;
    }
  }
}