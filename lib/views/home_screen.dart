import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../controllers/news_controller.dart';
import '../widgets/article_card.dart';
import 'category_screen.dart';
import 'article_detail.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Map<String, GlobalKey> _categoryKeys = {};
  final ScrollController _scrollController = ScrollController();
  String _selectedCategory = "";

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _scrollToCategory(String category) async {
    final key = _categoryKeys[category];
    if (key == null) return;
    final ctx = key.currentContext;
    if (ctx == null) return;

    setState(() => _selectedCategory = category);

    await Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<NewsController>();
    final theme = Theme.of(context);
    final categories = ctrl.categories;

    for (final c in categories) {
      _categoryKeys.putIfAbsent(c, () => GlobalKey());
    }

    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [

          SliverAppBar(
            floating: false,
            pinned: false,
            snap: false,
            expandedHeight: 80,
            elevation: 0,
            backgroundColor: theme.scaffoldBackgroundColor,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              title: Text(
                "News App",
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              centerTitle: true,
            ),
            actions: [
              IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
                icon: const Icon(Icons.settings),
              ),
            ],
          ),

    
          SliverToBoxAdapter(
            child: SizedBox(
              height: 60,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (ctx, i) {
                  final cat = categories[i];
                  final isSelected = _selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(
                      cat,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (_) => _scrollToCategory(cat),
                    selectedColor: theme.colorScheme.primary,
                    backgroundColor: theme.colorScheme.surfaceVariant,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  );
                },
              ),
            ),
          ),

        
          SliverToBoxAdapter(
            child: Column(
              children: [
                for (final cat in categories)
                  _CategoryBlock(
                    key: _categoryKeys[cat],
                    category: cat,
                    articles: ctrl.categoryArticles[cat],
                    isLoading: ctrl.isLoading,
                    onSeeAll: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CategoryScreen(category: cat),
                      ),
                    ),
                    onArticleTap: (article) => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ArticleDetail(article: article),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SliverToBoxAdapter(child: const SizedBox(height: 96)),
        ],
      ),
    );
  }
}


class _CategoryBlock extends StatelessWidget {
  final String category;
  final List? articles;
  final bool isLoading;
  final VoidCallback onSeeAll;
  final Function(dynamic) onArticleTap;

  const _CategoryBlock({
    Key? key,
    required this.category,
    required this.articles,
    required this.isLoading,
    required this.onSeeAll,
    required this.onArticleTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
       
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                category.toUpperCase(),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              TextButton(
                onPressed: onSeeAll,
                child: Text(
                  'See All',
                  style: TextStyle(color: theme.colorScheme.secondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (isLoading)
            _ShimmerList()
          else if (articles != null && articles!.isNotEmpty)
            SizedBox(
              height: 220,
              child: ListView.separated(
                padding: const EdgeInsets.only(left: 2, right: 12),
                scrollDirection: Axis.horizontal,
                itemCount: articles!.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final a = articles![i];
                  return SizedBox(
                    width: 320,
                    child: ArticleCard(
                      article: a,
                      large: true,
                      onTap: () => onArticleTap(a),
                    ),
                  );
                },
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'No articles',
                style: theme.textTheme.bodyMedium,
              ),
            ),
        ],
      ),
    );
  }
}


class _ShimmerList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: ListView.separated(
        padding: const EdgeInsets.only(left: 2, right: 12),
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          return Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              width: 320,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          );
        },
      ),
    );
  }
}
