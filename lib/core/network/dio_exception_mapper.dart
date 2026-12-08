import 'dart:io';

import 'package:dio/dio.dart';
import 'package:news_reader/core/errors/failures.dart';

Failure mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const TimeoutFailure();
    case DioExceptionType.connectionError:
      return const NoInternetFailure();
    case DioExceptionType.badResponse:
      return ServerFailure(e.response?.statusCode);
    case DioExceptionType.unknown:
      if (e.error is SocketException) return const NoInternetFailure();
      return const UnknownFailure();
    default:
      return const UnknownFailure();
  }
}
