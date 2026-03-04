import '../../../../shared/models/result.dart';

/// 온보딩 Repository 인터페이스
abstract class OnboardingRepository {
  /// 그룹 생성
  Future<Result<Map<String, dynamic>>> createGroup({
    required String groupName,
    required String nickname,
  });

  /// 그룹 코드 확인 (참여 전 유효성 검증)
  Future<Result<Map<String, dynamic>>> checkGroupCode({
    required String groupCode,
  });

  /// 그룹 참여
  Future<Result<Map<String, dynamic>>> joinGroup({
    required String groupCode,
    required String nickname,
  });
}
