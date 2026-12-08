import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:news_reader/core/constants.dart';
import 'package:news_reader/core/errors/failures.dart';
import 'package:news_reader/features/news/data/news_repository.dart';
import 'package:news_reader/features/news/domain/article.dart';

enum LoadState { loading, loaded, empty, error }

class NewsViewModel extends ChangeNotifier {
  NewsViewModel(this._repository, {bool autoLoad = true}) {
    if (autoLoad) unawaited(_load());
  }

  final NewsRepository _repository;

  List<Article> _articles = [];
  LoadState _state = LoadState.loading;
  Failure? _failure;
  String _query = '';
  bool _hasMore = true;
  bool _loadingMore = false;
  bool _fromCache = false;
  String? _loadMoreError;

  Timer? _debounce;
  int _requestId = 0;
  bool _disposed = false;

  List<Article> get articles => List.unmodifiable(_articles);
  LoadState get state => _state;
  Failure? get failure => _failure;
  String get query => _query;
  bool get hasMore => _hasMore;
  bool get loadingMore => _loadingMore;
  bool get fromCache => _fromCache;
  String? get loadMoreError => _loadMoreError;

  Future<void> loadInitial() async {
    await _load();
  }

  /// Pull-to-refresh. Returns an error message if it failed, else null.
  Future<String?> refresh() => _load(showLoader: false);

  /// Called on every keystroke; applies the query after a short pause.
  void onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(AppConstants.searchDebounce, () => _applyQuery(value));
  }

  /// Applies the query immediately (keyboard "search" action).
  void submitQuery(String value) {
    _debounce?.cancel();
    _applyQuery(value);
  }

  void clearSearch() {
    _debounce?.cancel();
    _applyQuery('');
  }

  void _applyQuery(String value) {
    final trimmed = value.trim();
    if (trimmed == _query) return;
    _query = trimmed;
    unawaited(_load());
  }

  Future<String?> _load({bool showLoader = true}) async {
    final requestId = ++_requestId;
    _loadMoreError = null;
    _loadingMore = false;
    if (showLoader) {
      _state = LoadState.loading;
      notifyListeners();
    }
    try {
      final page = await _repository.getArticles(offset: 0, query: _query);
      if (requestId != _requestId) return null; // a newer request superseded us
      _articles = page.articles;
      _hasMore = page.hasMore;
      _fromCache = page.fromCache;
      _failure = null;
      _state = _articles.isEmpty ? LoadState.empty : LoadState.loaded;
      notifyListeners();
      return null;
    } on Failure catch (e) {
      if (requestId != _requestId) return null;
      if (!showLoader && _articles.isNotEmpty) {
        // Keep showing what we have; the caller shows a snackbar.
        _state = LoadState.loaded;
        notifyListeners();
        return e.message;
      }
      _failure = e;
      _state = LoadState.error;
      notifyListeners();
      return e.message;
    }
  }

  Future<void> loadMore() async {
    if (_loadingMore || !_hasMore || _state != LoadState.loaded) return;
    final requestId = _requestId;
    _loadingMore = true;
    _loadMoreError = null;
    notifyListeners();
    try {
      final page = await _repository.getArticles(
        offset: _articles.length,
        query: _query,
      );
      if (requestId != _requestId) return;
      final existing = _articles.map((a) => a.id).toSet();
      _articles = [
        ..._articles,
        ...page.articles.where((a) => !existing.contains(a.id)),
      ];
      _hasMore = page.hasMore && page.articles.isNotEmpty;
      _loadingMore = false;
      notifyListeners();
    } on Failure catch (e) {
      if (requestId != _requestId) return;
      _loadMoreError = e.message;
      _loadingMore = false;
      notifyListeners();
    }
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}
