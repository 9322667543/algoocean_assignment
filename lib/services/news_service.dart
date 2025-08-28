
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article.dart';

class NewsService {
  static const String NEWS_API_KEY = "bc30d2fdc547419cba50295fc5874326";
  static const String _base = "https://newsapi.org/v2";

  Future<List<Article>> fetchTopHeadlinesByCategory(String category, {int pageSize = 6}) async {
    final uri = Uri.parse('$_base/top-headlines').replace(queryParameters: {
      'country': 'us',
      'category': category,
      'pageSize': pageSize.toString(),
      'apiKey': NEWS_API_KEY,
    });
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final body = json.decode(res.body);
      final articles = (body['articles'] as List<dynamic>).map((e) => Article.fromJson(e)).toList();
      return articles;
    } else {
      throw Exception('Failed to load news: \${res.statusCode}');
    }
  }

  Future<List<Article>> searchEverything(String query, {int pageSize = 20}) async {
    final uri = Uri.parse('$_base/everything').replace(queryParameters: {
      'q': query,
      'pageSize': pageSize.toString(),
      'sortBy': 'publishedAt',
      'apiKey': NEWS_API_KEY,
    });
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final body = json.decode(res.body);
      final articles = (body['articles'] as List<dynamic>).map((e) => Article.fromJson(e)).toList();
      return articles;
    } else {
      throw Exception('Failed to search news: \${res.statusCode}');
    }
  }
}
