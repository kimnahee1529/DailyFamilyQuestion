import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/storage/local_storage.dart';
import '../data/datasources/auth_remote_datasource.dart';

/// 인증 상태 모델
class AuthState {
  final String? uid;
  final String? groupId;
  final String? groupName;
  final String? groupCode;
  final bool isOwner;
  final bool isLoading;
  final String? error;
  final bool wasKicked; // 강퇴 여부 (온보딩 화면에서 안내 후 초기화)

  const AuthState({
    this.uid,
    this.groupId,
    this.groupName,
    this.groupCode,
    this.isOwner = false,
    this.isLoading = false,
    this.error,
    this.wasKicked = false,
  });

  AuthState copyWith({
    String? uid,
    String? groupId,
    String? groupName,
    String? groupCode,
    bool? isOwner,
    bool? isLoading,
    String? error,
    bool? wasKicked,
  }) {
    return AuthState(
      uid: uid ?? this.uid,
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      groupCode: groupCode ?? this.groupCode,
      isOwner: isOwner ?? this.isOwner,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      wasKicked: wasKicked ?? this.wasKicked,
    );
  }

  bool get isAuthenticated => uid != null;
  bool get hasGroup => groupId != null;
}

/// Auth 상태 관리 Notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final LocalStorage _localStorage;
  final AuthRemoteDatasource _datasource;

  AuthNotifier(this._localStorage, this._datasource)
    : super(
        AuthState(
          uid: _localStorage.getUid(),
          groupId: _localStorage.getActiveGroupId(),
          groupName: _localStorage.getGroupName(),
          groupCode: _localStorage.getGroupCode(),
          isOwner: _localStorage.getIsOwner(),
        ),
      );

  /// 사용자 등록 (서버에서 userId + accessToken 발급)
  Future<void> signIn() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final fcmToken = _localStorage.getFcmToken() ?? '';
      final result = await _datasource.registerUser(fcmToken: fcmToken);
      final userId = result['userId'].toString();
      final accessToken = result['accessToken'] as String;

      await _localStorage.saveUid(userId);
      await _localStorage.saveAccessToken(accessToken);
      // log('[signIn]: $userId' as num);
      // log('[signIn]: $accessToken' as num);

      state = state.copyWith(uid: userId, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: '로그인 실패: $e');
      rethrow;
    }
  }

  /// 그룹 ID 저장
  Future<void> setGroupId(String groupId) async {
    await _localStorage.saveActiveGroupId(groupId);
    state = state.copyWith(groupId: groupId);
  }

  /// 그룹 이름 저장
  Future<void> setGroupName(String groupName) async {
    await _localStorage.saveGroupName(groupName);
    state = state.copyWith(groupName: groupName);
  }

  /// 그룹 코드 저장
  Future<void> setGroupCode(String groupCode) async {
    await _localStorage.saveGroupCode(groupCode);
    state = state.copyWith(groupCode: groupCode);
  }

  /// 관리자(오너) 여부 저장
  Future<void> setIsOwner(bool isOwner) async {
    await _localStorage.saveIsOwner(isOwner);
    state = state.copyWith(isOwner: isOwner);
  }

  /// 그룹 정보만 초기화 (강퇴 당하거나 새 그룹 생성 시)
  Future<void> clearGroup({bool kicked = false}) async {
    await _localStorage.clearActiveGroupId();
    await _localStorage.clearGroupName();
    await _localStorage.clearGroupCode();
    await _localStorage.saveIsOwner(false);
    state = AuthState(uid: state.uid, isLoading: false, wasKicked: kicked);
  }

  /// 강퇴 플래그 초기화 (안내 다이얼로그 표시 후 호출)
  void clearKickedFlag() {
    state = state.copyWith(wasKicked: false);
  }

  /// 로그아웃 (uid 및 그룹 정보 삭제)
  Future<void> signOut() async {
    await _localStorage.clearAll();
    state = const AuthState();
  }

  /// uid 재발급
  Future<void> refreshUid() async {
    await signIn();
  }
}

/// Auth Provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final localStorage = ref.watch(localStorageProvider).value;

  if (localStorage == null) {
    throw Exception('LocalStorage not initialized');
  }

  final datasource = ref.watch(authRemoteDatasourceProvider);
  return AuthNotifier(localStorage, datasource);
});
