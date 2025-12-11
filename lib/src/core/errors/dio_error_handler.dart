import 'package:dio/dio.dart';
import 'package:streaming_app/src/core/errors/failure.dart';

class DioErrorHandler {
  static Failure handle(DioException error) {
    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final data = error.response!.data;
      
      String message = 'An error occurred';
      if (data is Map && data.containsKey('message')) {
        message = data['message'];
      } else if (data is String) {
        message = data;
      }
      
      switch (statusCode) {
        case 400:
          return ValidationFailure(message);
        case 401:
          return AuthenticationFailure(message);
        case 403:
          return AuthorizationFailure(message);
        case 404:
          return ServerFailure(message, code: 404);
        case 409:
          return ServerFailure(message, code: 409);
        case 422:
          return ValidationFailure(message);
        case 429:
          return ServerFailure('Too many requests. Please try again later.', code: 429);
        case 500:
          return ServerFailure('Internal server error. Please try again later.', code: 500);
        case 503:
          return ServerFailure('Service unavailable. Please try again later.', code: 503);
        default:
          return ServerFailure(message, code: statusCode);
      }
    } else {
      // Network or connection errors
      if (error.type == DioExceptionType.connectionTimeout) {
        return NetworkFailure('Connection timeout. Please check your internet connection.');
      } else if (error.type == DioExceptionType.receiveTimeout) {
        return NetworkFailure('Server response timeout. Please try again.');
      } else if (error.type == DioExceptionType.sendTimeout) {
        return NetworkFailure('Request timeout. Please try again.');
      } else if (error.type == DioExceptionType.connectionError) {
        return NetworkFailure('No internet connection. Please check your network.');
      } else if (error.type == DioExceptionType.cancel) {
        return NetworkFailure('Request was cancelled.');
      } else {
        return NetworkFailure('Network error occurred. Please try again.');
      }
    }
  }
}