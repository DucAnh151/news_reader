import 'package:flutter/material.dart';
import '../core/news_api/news_api_client.dart';
import '../core/news_api/models/article.dart';

enum NewsState { initial, loading, loaded, error }

/// Danh sách chuyên mục NewsAPI hỗ trợ (country=us vì VN rất ít bài)
class NewsCategory {
  final String label;   // Hiển thị
  final String? value;  // Giá trị gửi lên API (null = tất cả)
  const NewsCategory(this.label, this.value);
}

const List<NewsCategory> kCategories = [
  NewsCategory('Tất cả',       null),
  NewsCategory('Kinh doanh',   'business'),
  NewsCategory('Giải trí',     'entertainment'),
  NewsCategory('Sức khoẻ',     'health'),
  NewsCategory('Khoa học',     'science'),
  NewsCategory('Thể thao',     'sports'),
  NewsCategory('Công nghệ',    'technology'),
];

class NewsController with ChangeNotifier {
  final _api = NewsApiClient();

  // ── Trang chủ ──────────────────────────────────────────────
  List<Article> homeArticles = [];
  NewsState homeState = NewsState.initial;
  String? homeError;

  // ── Chuyên mục ─────────────────────────────────────────────
  int selectedCategoryIndex = 0;
  List<Article> categoryArticles = [];
  NewsState categoryState = NewsState.initial;
  String? categoryError;

  // ── Tin nóng (sort by popularity) ─────────────────────────
  List<Article> hotArticles = [];
  NewsState hotState = NewsState.initial;
  String? hotError;

  // ── Load trang chủ ────────────────────────────────────────
  Future<void> loadHome({bool refresh = false}) async {
    if (homeState == NewsState.loading) return;
    homeState = NewsState.loading;
    homeError = null;
    notifyListeners();
    try {
      final res = await _api.fetchTopHeadlines(country: 'us', pageSize: 20);
      homeArticles = res.articles;
      homeState = NewsState.loaded;
    } catch (e) {
      homeError = _friendlyError(e);
      homeState = NewsState.error;
    }
    notifyListeners();
  }

  // ── Load chuyên mục ───────────────────────────────────────
  Future<void> loadCategory(int index) async {
    selectedCategoryIndex = index;
    categoryArticles = [];
    categoryState = NewsState.loading;
    categoryError = null;
    notifyListeners();
    try {
      final cat = kCategories[index];
      final res = await _api.fetchTopHeadlines(
        country: 'us',
        category: cat.value,
        pageSize: 20,
      );
      categoryArticles = res.articles;
      categoryState = NewsState.loaded;
    } catch (e) {
      categoryError = _friendlyError(e);
      categoryState = NewsState.error;
    }
    notifyListeners();
  }

  // ── Load tin nóng ─────────────────────────────────────────
  Future<void> loadHot({bool refresh = false}) async {
    if (hotState == NewsState.loading) return;
    hotState = NewsState.loading;
    hotError = null;
    notifyListeners();
    try {
      // "everything" + sortBy=popularity cho cảm giác "tin nóng"
      final res = await _api.fetchEverything(
        query: 'Vietnam OR breaking',
        language: 'en',
        sortBy: 'popularity',
        pageSize: 15,
      );
      hotArticles = res.articles;
      hotState = NewsState.loaded;
    } catch (e) {
      hotError = _friendlyError(e);
      hotState = NewsState.error;
    }
    notifyListeners();
  }

  // ── Init tất cả ───────────────────────────────────────────
  void initAll() {
    loadHome();
    loadCategory(0);
    loadHot();
  }

  String _friendlyError(Object e) {
    final msg = e.toString();
    if (msg.contains('apiKeyInvalid') || msg.contains('401')) {
      return 'API key không hợp lệ. Kiểm tra lại key trong news_api_client.dart';
    }
    if (msg.contains('rateLimited') || msg.contains('429')) {
      return 'Đã vượt giới hạn request. Thử lại sau ít phút.';
    }
    if (msg.contains('SocketException') || msg.contains('connection')) {
      return 'Không có kết nối mạng.';
    }
    return 'Lỗi: $msg';
  }
}