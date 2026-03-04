import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../../data/repositories/onboarding_repository_impl.dart';

/// 온보딩 상태
class OnboardingState {
  final bool isLoading;
  final String? error;

  const OnboardingState({this.isLoading = false, this.error});

  OnboardingState copyWith({bool? isLoading, String? error}) {
    return OnboardingState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// 온보딩 Notifier
class OnboardingNotifier extends StateNotifier<OnboardingState> {
  final OnboardingRepository _repository;

  OnboardingNotifier(this._repository) : super(const OnboardingState());

  /// 그룹 생성
  Future<Map<String, dynamic>> createGroup({
    required String groupName,
    required String nickname,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _repository.createGroup(
        groupName: groupName,
        nickname: nickname,
      );

      return result.when(
        success: (data) {
          state = state.copyWith(isLoading: false);
          return data;
        },
        failure: (message) {
          state = state.copyWith(isLoading: false, error: message);
          throw Exception(message);
        },
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  /// 그룹 코드 확인 (참여 전 유효성 검증)
  Future<Map<String, dynamic>> checkGroupCode({
    required String groupCode,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _repository.checkGroupCode(groupCode: groupCode);

      return result.when(
        success: (data) {
          state = state.copyWith(isLoading: false);
          return data;
        },
        failure: (message) {
          state = state.copyWith(isLoading: false, error: message);
          throw Exception(message);
        },
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  /// 그룹 참여
  Future<Map<String, dynamic>> joinGroup({
    required String groupCode,
    required String nickname,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _repository.joinGroup(
        groupCode: groupCode,
        nickname: nickname,
      );

      return result.when(
        success: (data) {
          state = state.copyWith(isLoading: false);
          return data;
        },
        failure: (message) {
          state = state.copyWith(isLoading: false, error: message);
          throw Exception(message);
        },
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }
}

/// 온보딩 Provider
final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingState>((ref) {
      final repository = ref.watch(onboardingRepositoryProvider);
      return OnboardingNotifier(repository);
    });
