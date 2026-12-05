import 'package:flutter/material.dart';

import '../../data/health_education_content.dart';
import '../../models/health_article.dart';
import 'health_article_detail_screen.dart';

class HealthEducationScreen extends StatefulWidget {
  const HealthEducationScreen({super.key});

  @override
  State<HealthEducationScreen> createState() => _HealthEducationScreenState();
}

class _HealthEducationScreenState extends State<HealthEducationScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'All';
  final Set<String> _bookmarkedArticles = {};

  List<HealthArticle> get _filteredArticles {
    return healthArticles.where((article) {
      final matchesSearch = article.title.toLowerCase().contains(
        _searchController.text.toLowerCase(),
      );

      final matchesCategory =
          _selectedCategory == 'All' || article.category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  void _toggleBookmark(String articleId) {
    setState(() {
      if (_bookmarkedArticles.contains(articleId)) {
        _bookmarkedArticles.remove(articleId);
      } else {
        _bookmarkedArticles.add(articleId);
      }
    });
  }

  Future<void> _openArticle(HealthArticle article) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => HealthArticleDetailScreen(
          article: article,
          isBookmarked: _bookmarkedArticles.contains(article.id),
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        if (result) {
          _bookmarkedArticles.add(article.id);
        } else {
          _bookmarkedArticles.remove(article.id);
        }
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final articles = _filteredArticles;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        title: const Text(
          'Health Education',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF183B56),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Bookmarks',
            icon: const Icon(Icons.bookmark_outline),
            onPressed: () {
              setState(() {
                _selectedCategory = 'All';
                _searchController.clear();
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${_bookmarkedArticles.length} bookmarked articles',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Learn. Understand. Stay Healthy.',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF183B56),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Explore helpful health information and build '
                    'healthy habits.',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search articles...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Categories',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF183B56),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['All', ...healthCategories].map((category) {
                        final selected = _selectedCategory == category;

                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: selected,
                            onSelected: (_) {
                              setState(() {
                                _selectedCategory = category;
                              });
                            },
                            selectedColor: const Color(0xFFB9E5DC),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: articles.isEmpty
                  ? const Center(
                      child: Text(
                        'No articles found.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: articles.length,
                      itemBuilder: (context, index) {
                        final article = articles[index];

                        return _ArticleCard(
                          article: article,
                          isBookmarked: _bookmarkedArticles.contains(
                            article.id,
                          ),
                          onTap: () => _openArticle(article),
                          onBookmark: () => _toggleBookmark(article.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  final HealthArticle article;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback onBookmark;

  const _ArticleCard({
    required this.article,
    required this.isBookmarked,
    required this.onTap,
    required this.onBookmark,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      article.category,
                      style: const TextStyle(
                        color: Color(0xFF16856D),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: isBookmarked
                        ? 'Remove bookmark'
                        : 'Bookmark article',
                    onPressed: onBookmark,
                    icon: Icon(
                      isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                      color: const Color(0xFF16856D),
                    ),
                  ),
                ],
              ),

              Text(
                article.title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF183B56),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                article.description,
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  const Icon(Icons.access_time, size: 16, color: Colors.grey),
                  const SizedBox(width: 5),
                  Text(
                    '${article.readingTimeMinutes} min read',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const Spacer(),
                  const Text(
                    'Read more',
                    style: TextStyle(
                      color: Color(0xFF16856D),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 13,
                    color: Color(0xFF16856D),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
