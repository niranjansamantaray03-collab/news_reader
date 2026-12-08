import 'package:flutter_test/flutter_test.dart';
import 'package:news_reader/core/errors/failures.dart';
import 'package:news_reader/features/news/data/news_repository.dart';
import 'package:news_reader/features/news/domain/article_page.dart';

import 'helpers.dart';

void main() {
  test('caches the first page after a successful fetch', () async {
    final cache = FakeCache();
    final repo = NewsRepository(
      api: FakeApi(
        (_, __) async => ArticlePage(
          articles: [fakeArticle(1), fakeArticle(2)],
          hasMore: true,
        ),
      ),
      cache: cache,
    );

    final page = await repo.getArticles(offset: 0);
    expect(page.fromCache, isFalse);
    expect(cache.stored.length, 2);
  });

  test('falls back to cache when offline', () async {
    final cache = FakeCache()..stored = [fakeArticle(1), fakeArticle(2)];
    final repo = NewsRepository(
      api: FakeApi((_, __) async => throw const NoInternetFailure()),
      cache: cache,
    );

    final page = await repo.getArticles(offset: 0);
    expect(page.fromCache, isTrue);
    expect(page.articles.length, 2);
    expect(page.hasMore, isFalse);
  });

  test('filters the cache locally when searching offline', () async {
    final cache = FakeCache()
      ..stored = [fakeArticle(1, title: 'Mars'), fakeArticle(2, title: 'Moon')];
    final repo = NewsRepository(
      api: FakeApi((_, __) async => throw const TimeoutFailure()),
      cache: cache,
    );

    final page = await repo.getArticles(offset: 0, query: 'moon');
    expect(page.articles.map((a) => a.id), [2]);
  });

  test('rethrows when offline with an empty cache', () async {
    final repo = NewsRepository(
      api: FakeApi((_, __) async => throw const NoInternetFailure()),
      cache: FakeCache(),
    );
    expect(repo.getArticles(offset: 0), throwsA(isA<NoInternetFailure>()));
  });

  test('does not use the cache for pagination failures', () async {
    final cache = FakeCache()..stored = [fakeArticle(1)];
    final repo = NewsRepository(
      api: FakeApi((_, __) async => throw const NoInternetFailure()),
      cache: cache,
    );
    expect(repo.getArticles(offset: 20), throwsA(isA<NoInternetFailure>()));
  });
}
