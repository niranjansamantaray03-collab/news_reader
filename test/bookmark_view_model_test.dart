import 'package:flutter_test/flutter_test.dart';
import 'package:news_reader/features/bookmarks/presentation/bookmark_view_model.dart';

import 'helpers.dart';

void main() {
  test('toggle adds then removes a bookmark and persists to the store', () async {
    final store = FakeBookmarkStore();
    final vm = BookmarkViewModel(store);
    final article = fakeArticle(7);

    await vm.toggle(article);
    expect(vm.isBookmarked(7), isTrue);
    expect(store.data.containsKey(7), isTrue);

    await vm.toggle(article);
    expect(vm.isBookmarked(7), isFalse);
    expect(store.data.isEmpty, isTrue);
  });

  test('loads existing bookmarks on creation', () {
    final store = FakeBookmarkStore()..data[1] = fakeArticle(1);
    final vm = BookmarkViewModel(store);
    expect(vm.items.length, 1);
    expect(vm.isBookmarked(1), isTrue);
  });
}
