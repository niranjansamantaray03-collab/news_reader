import 'package:flutter_test/flutter_test.dart';
import 'package:news_reader/core/errors/failures.dart';
import 'package:news_reader/features/news/data/news_repository.dart';
import 'package:news_reader/features/news/domain/article_page.dart';
import 'package:news_reader/features/news/presentation/news_view_model.dart';

import 'helpers.dart';

NewsViewModel buildVm(Future<ArticlePage> Function(int, String) handler) =>
    NewsViewModel(
      NewsRepository(api: FakeApi(handler), cache: FakeCache()),
      autoLoad: false,
    );

void main() {
  test('loads articles into the loaded state', () async {
    final vm = buildVm(
      (_, __) async =>
          ArticlePage(articles: [fakeArticle(1), fakeArticle(2)], hasMore: true),
    );
    await vm.loadInitial();
    expect(vm.state, LoadState.loaded);
    expect(vm.articles.length, 2);
  });

  test('empty results produce the empty state', () async {
    final vm = buildVm(
      (_, __) async => const ArticlePage(articles: [], hasMore: false),
    );
    await vm.loadInitial();
    expect(vm.state, LoadState.empty);
  });

  test('failure produces the error state with a typed failure', () async {
    final vm = buildVm((_, __) async => throw const NoInternetFailure());
    await vm.loadInitial();
    expect(vm.state, LoadState.error);
    expect(vm.failure, isA<NoInternetFailure>());
  });

  test('loadMore appends and de-duplicates by id', () async {
    final vm = buildVm((offset, _) async {
      if (offset == 0) {
        return ArticlePage(
          articles: [fakeArticle(1), fakeArticle(2)],
          hasMore: true,
        );
      }
      return ArticlePage(
        articles: [fakeArticle(2), fakeArticle(3)],
        hasMore: false,
      );
    });
    await vm.loadInitial();
    await vm.loadMore();
    expect(vm.articles.map((a) => a.id), [1, 2, 3]);
    expect(vm.hasMore, isFalse);
  });

  test('loadMore failure keeps items and exposes a retryable error', () async {
    final vm = buildVm((offset, _) async {
      if (offset == 0) {
        return ArticlePage(articles: [fakeArticle(1)], hasMore: true);
      }
      throw const TimeoutFailure();
    });
    await vm.loadInitial();
    await vm.loadMore();
    expect(vm.articles.length, 1);
    expect(vm.loadMoreError, isNotNull);
    expect(vm.state, LoadState.loaded);
  });

  test('submitQuery passes the trimmed query to the repository', () async {
    String? seen;
    final vm = buildVm((_, q) async {
      seen = q;
      return ArticlePage(articles: [fakeArticle(1)], hasMore: false);
    });
    vm.submitQuery('  rocket ');
    await Future<void>.delayed(Duration.zero);
    expect(seen, 'rocket');
  });
}
