import 'package:dio/dio.dart';
import 'package:news_reader/core/constants.dart';
import 'package:news_reader/core/errors/failures.dart';
import 'package:news_reader/core/network/dio_exception_mapper.dart';
import 'package:news_reader/features/news/domain/article.dart';
import 'package:news_reader/features/news/domain/article_page.dart';

abstract class NewsApi {
  Future<ArticlePage> fetchArticles({
    required int offset,
    int limit = AppConstants.pageSize,
    String query = '',
  });
}

class DioNewsApi implements NewsApi {
  DioNewsApi(this._dio);
  final Dio _dio;

  @override
  Future<ArticlePage> fetchArticles({
    required int offset,
    int limit = AppConstants.pageSize,
    String query = '',
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        '/articles/',
        queryParameters: {
          'limit': limit,
          'offset': offset,
          if (query.trim().isNotEmpty) 'search': query.trim(),
        },
      );
      final data = response.data;
      if (data is! Map<String, dynamic>) throw const InvalidResponseFailure();
      final results = data['results'];
      if (results is! List) throw const InvalidResponseFailure();

      final articles = results
          .map((e) => Article.fromJson(e as Map<String, dynamic>))
          .toList();
      return ArticlePage(articles: articles, hasMore: data['next'] != null);
    } on DioException catch (e) {
      throw mapDioException(e);
    } on Failure {
      rethrow;
    } catch (_) {
      // Malformed JSON / unexpected types while parsing.
      throw const InvalidResponseFailure();
    }
  }
}
