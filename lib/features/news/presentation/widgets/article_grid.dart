import 'package:flutter/material.dart';
import 'package:news_reader/features/news/domain/article.dart';
import 'package:news_reader/features/news/presentation/widgets/article_card.dart';

/// Responsive list: 1 column on phones, more columns on wider screens.
class ArticleGrid extends StatelessWidget {
  const ArticleGrid({
    super.key,
    required this.articles,
    this.controller,
    this.footer,
  });

  final List<Article> articles;
  final ScrollController? controller;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 640,
              mainAxisExtent: 156,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => ArticleCard(
                key: ValueKey(articles[index].id),
                article: articles[index],
              ),
              childCount: articles.length,
            ),
          ),
        ),
        if (footer != null) SliverToBoxAdapter(child: footer),
      ],
    );
  }
}
