
import 'package:flutter/foundation.dart';
import '../models/article.dart';
import '../services/news_service.dart';

class NewsController extends ChangeNotifier {
  final NewsService _service = NewsService();

  bool isLoading = false;
  String? error;

  // basic categories
  final List<String> categories = [
    'business',
    'entertainment',
    'general',
    'health',
    'science',
    'sports',
    'technology',
  ];

  // map category -> list
  final Map<String, List<Article>> categoryArticles = {};

  Future<void> initialize() async {
    isLoading = true;
    notifyListeners();
    try {
      await Future.wait(categories.map((c) => _loadCategory(c)));
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadCategory(String category) async {
    final list = await _service.fetchTopHeadlinesByCategory(category, pageSize: 6);
    categoryArticles[category] = list;
  }

  Future<List<Article>> fetchAllForCategory(String category) async {
    try {
      final list = await _service.fetchTopHeadlinesByCategory(category, pageSize: 100);
      categoryArticles[category] = list;
      notifyListeners();
      return list;
    } catch (e) {
      rethrow;
    }
  }
}
