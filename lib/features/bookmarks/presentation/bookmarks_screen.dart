import 'package:flutter/material.dart';
import 'package:news_reader/core/widgets/state_view.dart';
import 'package:news_reader/features/bookmarks/presentation/bookmark_view_model.dart';
import 'package:news_reader/features/news/presentation/widgets/article_grid.dart';
import 'package:provider/provider.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<BookmarkViewModel>().items;
    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks')),
      body: items.isEmpty
          ? const StateView(
              icon: Icons.bookmark_border,
              title: 'No bookmarks yet',
              message:
                  'Tap the bookmark icon on any article to save it for offline reading.',
            )
          : ArticleGrid(articles: items),
    );
  }
}
