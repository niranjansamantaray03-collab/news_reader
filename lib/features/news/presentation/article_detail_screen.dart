import 'package:flutter/material.dart';
import 'package:news_reader/core/utils/date_formatter.dart';
import 'package:news_reader/features/bookmarks/presentation/bookmark_view_model.dart';
import 'package:news_reader/features/news/domain/article.dart';
import 'package:news_reader/features/news/presentation/widgets/article_card.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class ArticleDetailScreen extends StatelessWidget {
  const ArticleDetailScreen({super.key, required this.article});

  final Article article;

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.tryParse(article.url);
    var opened = false;
    if (uri != null) {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        opened = false;
      }
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open the article link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bookmarked = context.select<BookmarkViewModel, bool>(
      (vm) => vm.isBookmarked(article.id),
    );

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: bookmarked ? 'Remove bookmark' : 'Add bookmark',
            icon: Icon(bookmarked ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () =>
                context.read<BookmarkViewModel>().toggle(article),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: ArticleThumbnail(url: article.imageUrl),
                  ),
                ),
                const SizedBox(height: 16),
                Text(article.title, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  '${article.newsSite} \u2022 '
                  '${formatPublished(article.publishedAt)}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(article.summary, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => _open(context),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Read full article'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
