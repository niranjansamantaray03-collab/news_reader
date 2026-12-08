import 'package:news_reader/core/errors/failures.dart';
import 'package:news_reader/features/news/data/article_cache.dart';
import 'package:news_reader/features/news/data/news_api.dart';
import 'package:news_reader/features/news/domain/article_page.dart';

class NewsRepository {
  NewsRepository({required NewsApi api, required ArticleCache cache})
      : _api = api,
        _cache = cache;

  final NewsApi _api;
  final ArticleCache _cache;

  /// Fetches a page of articles. When the network is unavailable the first
  /// page falls back to the offline cache (filtered locally if searching).
  Future<ArticlePage> getArticles({
    required int offset,
    String query = '',
  }) async {
    final trimmed = query.trim();
    try {
      final page = await _api.fetchArticles(offset: offset, query: trimmed);
      if (offset == 0 && trimmed.isEmpty && page.articles.isNotEmpty) {
        try {
          await _cache.save(page.articles);
        } catch (_) {
          // Caching is best-effort and must never break the feed.
        }
      }
      return page;
    } on Failure catch (e) {
      final offline = e is NoInternetFailure || e is TimeoutFailure;
      if (offline && offset == 0) {
        final cached = _cache.load();
        if (cached.isNotEmpty) {
          if (trimmed.isEmpty) {
            return ArticlePage(
              articles: cached,
              hasMore: false,
              fromCache: true,
            );
          }
          final q = trimmed.toLowerCase();
          final matches = cached
              .where(
                (a) =>
                    a.title.toLowerCase().contains(q) ||
                    a.summary.toLowerCase().contains(q),
              )
              .toList();
          return ArticlePage(
            articles: matches,
            hasMore: false,
            fromCache: true,
          );
        }
      }
      rethrow;
    }
  }
}
