import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';

/// 인증 원격 데이터소스
class AuthRemoteDatasource {
  final Dio _dio;

  AuthRemoteDatasource(this._dio);

  /// 사용자 등록 API 호출
  /// fcmToken이 동일하면 기존 사용자를 반환
  Future<Map<String, dynamic>> registerUser({
    required String fcmToken,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.registerUser,
        data: {
          'fcmToken': fcmToken,
        },
        options: Options(
          headers: {
            'Authorization': 'Basic ${ApiConstants.basicAuthToken}',
          },
        ),
      );

      return {
        'userId': response.data['userId'],
        'accessToken': response.data['accessToken'],
      };
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

/// 인증 데이터소스 Provider
final authRemoteDatasourceProvider = Provider<AuthRemoteDatasource>((ref) {
  final dio = ref.watch(dioClientProvider);
  return AuthRemoteDatasource(dio);
});
