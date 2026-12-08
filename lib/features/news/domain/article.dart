import 'package:freezed_annotation/freezed_annotation.dart';

part 'article.freezed.dart';
part 'article.g.dart';

@freezed
abstract class Article with _$Article {
  const factory Article({
    required int id,
    required String title,
    required String url,
    @JsonKey(name: 'image_url') @Default('') String imageUrl,
    @JsonKey(name: 'news_site') @Default('') String newsSite,
    @Default('') String summary,
    @JsonKey(name: 'published_at') required DateTime publishedAt,
  }) = _Article;

  factory Article.fromJson(Map<String, dynamic> json) =>
      _$ArticleFromJson(json);
}
