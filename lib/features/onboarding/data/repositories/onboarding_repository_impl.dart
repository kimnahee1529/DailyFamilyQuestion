import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../datasources/onboarding_remote_datasource.dart';
import '../../../../shared/models/result.dart';
import '../../../../core/network/api_exception.dart';

/// 온보딩 Repository 구현체
class OnboardingRepositoryImpl implements OnboardingRepository {
  final OnboardingRemoteDatasource _remoteDatasource;

  OnboardingRepositoryImpl(this._remoteDatasource);

  @override
  Future<Result<Map<String, dynamic>>> createGroup({
    required String groupName,
    required String nickname,
  }) async {
    try {
      final data = await _remoteDatasource.createGroup(
        groupName: groupName,
        nickname: nickname,
      );
      return Success(data);
    } on ApiException catch (e) {
      return Failure(e.message);
    } catch (e) {
      return Failure('그룹 생성 중 오류가 발생했습니다: $e');
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> checkGroupCode({
    required String groupCode,
  }) async {
    try {
      final data = await _remoteDatasource.checkGroupCode(groupCode: groupCode);
      return Success(data);
    } on ApiException catch (e) {
      return Failure(e.message);
    } catch (e) {
      return Failure('그룹 코드 확인 중 오류가 발생했습니다: $e');
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> joinGroup({
    required String groupCode,
    required String nickname,
  }) async {
    try {
      final data = await _remoteDatasource.joinGroup(
        groupCode: groupCode,
        nickname: nickname,
      );
      return Success(data);
    } on ApiException catch (e) {
      return Failure(e.message);
    } catch (e) {
      return Failure('그룹 참여 중 오류가 발생했습니다: $e');
    }
  }
}

/// 온보딩 Repository Provider
final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  final datasource = ref.watch(onboardingRemoteDatasourceProvider);
  return OnboardingRepositoryImpl(datasource);
});
