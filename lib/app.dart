import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:news_reader/core/network/dio_client.dart';
import 'package:news_reader/core/router/app_router.dart';
import 'package:news_reader/core/theme/app_theme.dart';
import 'package:news_reader/features/auth/data/auth_repository.dart';
import 'package:news_reader/features/auth/presentation/auth_view_model.dart';
import 'package:news_reader/features/bookmarks/data/bookmark_store.dart';
import 'package:news_reader/features/bookmarks/presentation/bookmark_view_model.dart';
import 'package:news_reader/features/news/data/article_cache.dart';
import 'package:news_reader/features/news/data/news_api.dart';
import 'package:news_reader/features/news/data/news_repository.dart';
import 'package:news_reader/features/news/presentation/news_view_model.dart';
import 'package:news_reader/features/settings/presentation/theme_view_model.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Composition root: wires data sources -> repositories -> view-models.
class NewsReaderApp extends StatelessWidget {
  const NewsReaderApp({
    super.key,
    required this.prefs,
    required this.bookmarksBox,
    required this.cacheBox,
  });

  final SharedPreferences prefs;
  final Box<String> bookmarksBox;
  final Box<String> cacheBox;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<NewsRepository>(
          create: (_) => NewsRepository(
            api: DioNewsApi(createDio()),
            cache: HiveArticleCache(cacheBox),
          ),
        ),
        ChangeNotifierProvider<AuthViewModel>(
          create: (_) => AuthViewModel(AuthRepository(prefs)),
        ),
        ChangeNotifierProvider<ThemeViewModel>(
          create: (_) => ThemeViewModel(prefs),
        ),
        ChangeNotifierProvider<BookmarkViewModel>(
          create: (_) => BookmarkViewModel(HiveBookmarkStore(bookmarksBox)),
        ),
        ChangeNotifierProvider<NewsViewModel>(
          create: (ctx) => NewsViewModel(ctx.read<NewsRepository>()),
        ),
      ],
      child: const _AppView(),
    );
  }
}

class _AppView extends StatefulWidget {
  const _AppView();

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createRouter(context.read<AuthViewModel>());
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeViewModel>().mode;
    return MaterialApp.router(
      title: 'News Reader',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: _router,
    );
  }
}
