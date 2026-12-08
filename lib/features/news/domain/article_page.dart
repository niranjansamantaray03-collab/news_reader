import 'package:news_reader/features/news/domain/article.dart';

class ArticlePage {
  const ArticlePage({
    required this.articles,
    required this.hasMore,
    this.fromCache = false,
  });

  final List<Article> articles;
  final bool hasMore;

  /// True when served from the offline cache instead of the network.
  final bool fromCache;
}
