import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:news_reader/features/news/domain/article.dart';

/// Stores the latest first page of the feed so the app is usable offline.
abstract class ArticleCache {
  Future<void> save(List<Article> articles);
  List<Article> load();
}

class HiveArticleCache implements ArticleCache {
  HiveArticleCache(this._box);

  static const _key = 'feed';
  final Box<String> _box;

  @override
  Future<void> save(List<Article> articles) {
    final raw = jsonEncode(articles.map((a) => a.toJson()).toList());
    return _box.put(_key, raw);
  }

  @override
  List<Article> load() {
    final raw = _box.get(_key);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Article.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
