import 'package:news_reader/core/constants.dart';
import 'package:news_reader/features/bookmarks/data/bookmark_store.dart';
import 'package:news_reader/features/news/data/article_cache.dart';
import 'package:news_reader/features/news/data/news_api.dart';
import 'package:news_reader/features/news/domain/article.dart';
import 'package:news_reader/features/news/domain/article_page.dart';

Article fakeArticle(int id, {String title = 'Title'}) => Article(
      id: id,
      title: '$title $id',
      url: 'https://example.com/$id',
      newsSite: 'Example',
      summary: 'Summary $id',
      publishedAt: DateTime(2026, 12, 1),
    );

class FakeApi implements NewsApi {
  FakeApi(this.handler);
  final Future<ArticlePage> Function(int offset, String query) handler;

  @override
  Future<ArticlePage> fetchArticles({
    required int offset,
    int limit = AppConstants.pageSize,
    String query = '',
  }) =>
      handler(offset, query);
}

class FakeCache implements ArticleCache {
  List<Article> stored = [];

  @override
  Future<void> save(List<Article> articles) async => stored = articles;

  @override
  List<Article> load() => stored;
}

class FakeBookmarkStore implements BookmarkStore {
  final Map<int, Article> data = {};

  @override
  List<Article> loadAll() => data.values.toList();

  @override
  Future<void> add(Article article) async => data[article.id] = article;

  @override
  Future<void> remove(int id) async => data.remove(id);
}
