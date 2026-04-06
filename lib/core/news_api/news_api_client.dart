import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models/article_response.dart';

class NewsApiClient {
  static const String _authority = 'newsapi.org';

  // THAY BẰNG API KEY THẬT CỦA BẠN
  final String _apiKey = '6a48d944580c48599eecaf2e318cf241';

  /// Top headlines – dùng cho Trang chủ & Tin nóng
  Future<ArticleResponse> fetchTopHeadlines({
    String country = 'vn',
    String? category,   // business | entertainment | health | science | sports | technology
    int pageSize = 20,
  }) async {
    final params = <String, String>{
      'country': country,
      'pageSize': '$pageSize',
      'apiKey': _apiKey,
    };
    if (category != null) params['category'] = category;

    final uri = Uri.https(_authority, '/v2/top-headlines', params);
    return _get(uri);
  }

  /// Everything – dùng khi cần tìm kiếm hoặc chuyên mục mở rộng
  Future<ArticleResponse> fetchEverything({
    required String query,
    String language = 'vi',
    String sortBy = 'publishedAt',
    int pageSize = 20,
  }) async {
    final params = <String, String>{
      'q': query,
      'language': language,
      'sortBy': sortBy,
      'pageSize': '$pageSize',
      'apiKey': _apiKey,
    };
    final uri = Uri.https(_authority, '/v2/everything', params);
    return _get(uri);
  }

  Future<ArticleResponse> _get(Uri uri) async {
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['status'] == 'error') {
      throw Exception(body['message'] ?? 'NewsAPI error');
    }
    return ArticleResponse.fromJson(body);
  }
}