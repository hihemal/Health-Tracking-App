class HealthArticle {
  final String id;
  final String title;
  final String description;
  final String category;
  final String content;
  final int readingTimeMinutes;

  const HealthArticle({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.content,
    required this.readingTimeMinutes,
  });
}
