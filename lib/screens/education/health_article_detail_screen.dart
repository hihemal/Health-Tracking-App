import 'package:flutter/material.dart';

import '../../models/health_article.dart';

class HealthArticleDetailScreen extends StatefulWidget {
  final HealthArticle article;
  final bool isBookmarked;

  const HealthArticleDetailScreen({
    super.key,
    required this.article,
    required this.isBookmarked,
  });

  @override
  State<HealthArticleDetailScreen> createState() =>
      _HealthArticleDetailScreenState();
}

class _HealthArticleDetailScreenState extends State<HealthArticleDetailScreen> {
  late bool _isBookmarked;

  @override
  void initState() {
    super.initState();
    _isBookmarked = widget.isBookmarked;
  }

  void _toggleBookmark() {
    setState(() {
      _isBookmarked = !_isBookmarked;
    });
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context, _isBookmarked);
          },
        ),
        title: const Text('Article Details'),
        actions: [
          IconButton(
            onPressed: _toggleBookmark,
            icon: Icon(_isBookmarked ? Icons.bookmark : Icons.bookmark_border),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Chip(label: Text(article.category)),
            const SizedBox(height: 16),

            Text(
              article.title,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Text(
              article.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                const Icon(Icons.access_time, size: 18),
                const SizedBox(width: 6),
                Text('${article.readingTimeMinutes} min read'),
              ],
            ),
            const Divider(height: 32),

            Text(
              article.content,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(height: 1.7),
            ),
            const SizedBox(height: 30),

            const Text(
              'Disclaimer',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            const Text(
              'This article is for educational purposes only. '
              'It is not a substitute for professional medical advice.',
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, _isBookmarked);
                },
                child: const Text('Back to Articles'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
