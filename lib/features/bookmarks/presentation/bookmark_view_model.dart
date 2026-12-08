import 'package:flutter/foundation.dart';
import 'package:news_reader/features/bookmarks/data/bookmark_store.dart';
import 'package:news_reader/features/news/domain/article.dart';

class BookmarkViewModel extends ChangeNotifier {
  BookmarkViewModel(this._store) {
    _items = _store.loadAll();
    _ids = _items.map((a) => a.id).toSet();
  }

  final BookmarkStore _store;
  List<Article> _items = [];
  Set<int> _ids = {};

  List<Article> get items => List.unmodifiable(_items);
  bool isBookmarked(int id) => _ids.contains(id);

  Future<void> toggle(Article article) async {
    if (isBookmarked(article.id)) {
      _items = _items.where((a) => a.id != article.id).toList();
      _ids = {..._ids}..remove(article.id);
      notifyListeners();
      await _store.remove(article.id);
    } else {
      _items = [article, ..._items];
      _ids = {..._ids, article.id};
      notifyListeners();
      await _store.add(article);
    }
  }
}
