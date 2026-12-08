class AppConstants {
  AppConstants._();

  /// Spaceflight News API - free, no API key required.
  static const baseUrl = 'https://api.spaceflightnewsapi.net/v4';
  static const pageSize = 20;
  static const searchDebounce = Duration(milliseconds: 400);

  static const bookmarksBox = 'bookmarks';
  static const cacheBox = 'articles_cache';
}
