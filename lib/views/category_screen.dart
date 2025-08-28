import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/news_controller.dart';
import '../widgets/article_card.dart';
import 'article_detail.dart';

class CategoryScreen extends StatefulWidget {
  final String category;
  const CategoryScreen({Key? key, required this.category}) : super(key: key);
  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  bool loading = true;
  String? error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { loading = true; error = null; });
    try {
      await context.read<NewsController>().fetchAllForCategory(widget.category);
    } catch (e) {
      error = e.toString();
    } finally {
      setState(() { loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = context.watch<NewsController>().categoryArticles[widget.category] ?? [];
    return Scaffold(
      appBar: AppBar(title: Text(widget.category.toUpperCase())),
      body: loading ? const Center(child: CircularProgressIndicator()) :
      error != null ? Center(child: Text('Error: $error')) :
      ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, idx) {
          final a = list[idx];
          return ArticleCard(article: a, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ArticleDetail(article: a))));
        },
      ),
    );
  }
}
