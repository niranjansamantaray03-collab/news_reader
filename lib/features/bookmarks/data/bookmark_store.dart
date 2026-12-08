import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:news_reader/features/news/domain/article.dart';

abstract class BookmarkStore {
  /// All bookmarks, most recently saved first.
  List<Article> loadAll();
  Future<void> add(Article article);
  Future<void> remove(int id);
}

class HiveBookmarkStore implements BookmarkStore {
  HiveBookmarkStore(this._box);

  final Box<String> _box;

  @override
  List<Article> loadAll() {
    final entries = <MapEntry<int, Article>>[];
    for (final raw in _box.values) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        entries.add(
          MapEntry(
            map['savedAt'] as int,
            Article.fromJson(map['article'] as Map<String, dynamic>),
          ),
        );
      } catch (_) {
        // Skip corrupted entries rather than crash.
      }
    }
    entries.sort((a, b) => b.key.compareTo(a.key));
    return entries.map((e) => e.value).toList();
  }

  @override
  Future<void> add(Article article) {
    final raw = jsonEncode({
      'savedAt': DateTime.now().millisecondsSinceEpoch,
      'article': article.toJson(),
    });
    return _box.put(article.id.toString(), raw);
  }

  @override
  Future<void> remove(int id) => _box.delete(id.toString());
}
