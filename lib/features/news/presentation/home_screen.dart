import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:news_reader/core/errors/failures.dart';
import 'package:news_reader/core/widgets/state_view.dart';
import 'package:news_reader/features/auth/presentation/auth_view_model.dart';
import 'package:news_reader/features/news/presentation/news_view_model.dart';
import 'package:news_reader/features/news/presentation/widgets/article_grid.dart';
import 'package:news_reader/features/settings/presentation/theme_view_model.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 400) {
      context.read<NewsViewModel>().loadMore();
    }
  }

  Future<void> _onRefresh() async {
    final error = await context.read<NewsViewModel>().refresh();
    if (error != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<NewsViewModel>().clearSearch();
    setState(() {});
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.read<AuthViewModel>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NewsViewModel>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('News Reader'),
        actions: [
          IconButton(
            tooltip: 'Bookmarks',
            icon: const Icon(Icons.bookmarks_outlined),
            onPressed: () => context.push('/bookmarks'),
          ),
          IconButton(
            tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () =>
                context.read<ThemeViewModel>().toggle(theme.brightness),
          ),
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: _confirmLogout,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: (v) {
                setState(() {});
                vm.onQueryChanged(v);
              },
              onSubmitted: vm.submitQuery,
              decoration: InputDecoration(
                hintText: 'Search by title or keyword',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      ),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
            ),
          ),
          if (vm.fromCache && vm.state == LoadState.loaded)
            Container(
              width: double.infinity,
              color: theme.colorScheme.secondaryContainer,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  Icon(
                    Icons.cloud_off,
                    size: 16,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Offline \u2013 showing saved articles',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: _buildBody(vm),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(NewsViewModel vm) {
    switch (vm.state) {
      case LoadState.loading:
        return const StateView(loading: true, title: 'Loading articles\u2026');
      case LoadState.error:
        final noNet = vm.failure is NoInternetFailure;
        return StateView(
          icon: noNet ? Icons.wifi_off : Icons.error_outline,
          title: noNet ? 'You\'re offline' : 'Couldn\'t load articles',
          message: vm.failure?.message,
          onAction: vm.loadInitial,
        );
      case LoadState.empty:
        final searching = vm.query.isNotEmpty;
        return StateView(
          icon: searching ? Icons.search_off : Icons.article_outlined,
          title: searching ? 'No results' : 'No articles yet',
          message: searching
              ? 'Nothing matched "${vm.query}". Try a different keyword.'
              : 'Pull down to refresh.',
          actionLabel: searching ? 'Clear search' : 'Refresh',
          onAction: searching ? _clearSearch : vm.loadInitial,
        );
      case LoadState.loaded:
        return ArticleGrid(
          articles: vm.articles,
          controller: _scrollController,
          footer: _ListFooter(vm: vm),
        );
    }
  }
}

class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.vm});

  final NewsViewModel vm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (vm.loadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (vm.loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(vm.loadMoreError!, textAlign: TextAlign.center),
            TextButton(onPressed: vm.loadMore, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (!vm.hasMore) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            'You\'re all caught up',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ),
      );
    }
    return const SizedBox(height: 24);
  }
}
