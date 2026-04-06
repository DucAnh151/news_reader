import '../core/news_api/models/article.dart';

class NewsModel {
  NewsModel._();
  static NewsModel? _instance;
  static NewsModel get instance => _instance ??= NewsModel._();

  final topHeadlines = <Article>[];
  final everythingSection1 = <Article>[];
  final everythingSection2 = <Article>[];
}