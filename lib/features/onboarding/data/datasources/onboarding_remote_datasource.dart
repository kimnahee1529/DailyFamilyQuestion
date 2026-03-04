import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_exception.dart';

/// 온보딩 원격 데이터소스
class OnboardingRemoteDatasource {
  final Dio _dio;

  OnboardingRemoteDatasource(this._dio);

  /// 그룹 생성 API 호출
  Future<Map<String, dynamic>> createGroup({
    required String groupName,
    required String nickname,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.createGroup,
        data: {'groupName': groupName, 'nickname': nickname},
      );

      return {
        'groupId': response.data['groupId'],
        'name': response.data['name'],
        'groupCode': response.data['groupCode'],
      };
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }

    // 임시: Mock 데이터 반환 (테스트용)
    // await Future.delayed(const Duration(milliseconds: 500)); // API 호출 시뮬레이션

    // final groupId = 'group_${DateTime.now().millisecondsSinceEpoch}';
    // final groupCode = _generateGroupCode();

    // return {
    //   'groupId': groupId,
    //   'groupCode': groupCode,
    //   'groupName': groupName,
    // };
  }

  /// 그룹 코드 확인 API 호출 (참여 전 유효성 검증)
  /// GET /groups/check?groupCode=ABCD1234
  Future<Map<String, dynamic>> checkGroupCode({
    required String groupCode,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.checkGroupCode,
        queryParameters: {'groupCode': groupCode},
      );

      return {
        'groupId': response.data['groupId'],
        'name': response.data['name'] as String,
        'groupCode': response.data['groupCode'] as String,
      };
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// 그룹 참여 API 호출
  /// POST /groups/join  { groupCode, nickname }
  Future<Map<String, dynamic>> joinGroup({
    required String groupCode,
    required String nickname,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.joinGroup,
        data: {'groupCode': groupCode, 'nickname': nickname},
      );

      return {
        'groupId': response.data['groupId'],
        'name': response.data['name'] as String,
        'groupCode': response.data['groupCode'] as String,
      };
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

/// 온보딩 데이터소스 Provider
final onboardingRemoteDatasourceProvider = Provider<OnboardingRemoteDatasource>(
  (ref) {
    final dio = ref.watch(dioClientProvider);
    return OnboardingRemoteDatasource(dio);
  },
);
