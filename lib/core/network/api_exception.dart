import 'package:dio/dio.dart';

enum ApiExceptionType {
  network,
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  server,
  unknown,
}

class ApiException implements Exception {
  final String message;
  final ApiExceptionType type;
  final int? statusCode;

  const ApiException({
    required this.message,
    required this.type,
    this.statusCode,
  });

  factory ApiException.fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          message: '네트워크 연결이 불안정합니다',
          type: ApiExceptionType.network,
        );

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode ?? 0;
        if (statusCode >= 400 && statusCode < 500) {
          return ApiException(
            message: _extractErrorMessage(error.response?.data) ?? '잘못된 요청입니다',
            type: _mapStatusCodeToType(statusCode),
            statusCode: statusCode,
          );
        }
        return ApiException(
          message: '서버 오류가 발생했습니다',
          type: ApiExceptionType.server,
          statusCode: statusCode,
        );

      case DioExceptionType.cancel:
        return const ApiException(
          message: '요청이 취소되었습니다',
          type: ApiExceptionType.unknown,
        );

      case DioExceptionType.connectionError:
        return const ApiException(
          message: '네트워크 연결을 확인해주세요',
          type: ApiExceptionType.network,
        );

      default:
        return const ApiException(
          message: '알 수 없는 오류가 발생했습니다',
          type: ApiExceptionType.unknown,
        );
    }
  }

  static ApiExceptionType _mapStatusCodeToType(int statusCode) {
    switch (statusCode) {
      case 400:
        return ApiExceptionType.badRequest;
      case 401:
        return ApiExceptionType.unauthorized;
      case 403:
        return ApiExceptionType.forbidden;
      case 404:
        return ApiExceptionType.notFound;
      default:
        return ApiExceptionType.unknown;
    }
  }

  static String? _extractErrorMessage(dynamic data) {
    if (data == null) return null;
    if (data is Map) {
      return data['errorMessage'] as String? ??
          data['message'] as String? ??
          data['error'] as String?;
    }
    return null;
  }

  @override
  String toString() => message;
}
