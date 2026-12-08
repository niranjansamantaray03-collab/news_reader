import 'package:go_router/go_router.dart';
import 'package:news_reader/features/auth/presentation/auth_view_model.dart';
import 'package:news_reader/features/auth/presentation/login_screen.dart';
import 'package:news_reader/features/bookmarks/presentation/bookmarks_screen.dart';
import 'package:news_reader/features/news/domain/article.dart';
import 'package:news_reader/features/news/presentation/article_detail_screen.dart';
import 'package:news_reader/features/news/presentation/home_screen.dart';

GoRouter createRouter(AuthViewModel auth) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: auth,
    redirect: (context, state) {
      final loggedIn = auth.isLoggedIn;
      final atLogin = state.matchedLocation == '/login';
      if (!loggedIn && !atLogin) return '/login';
      if (loggedIn && atLogin) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
      GoRoute(
        path: '/bookmarks',
        builder: (_, __) => const BookmarksScreen(),
      ),
      GoRoute(
        path: '/article',
        redirect: (_, state) => state.extra is Article ? null : '/',
        builder: (_, state) =>
            ArticleDetailScreen(article: state.extra! as Article),
      ),
    ],
  );
}
