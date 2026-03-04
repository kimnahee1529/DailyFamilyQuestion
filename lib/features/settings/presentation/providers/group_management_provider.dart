import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/providers/auth_provider.dart';
import '../../data/datasources/group_remote_datasource.dart';
import '../../domain/models/group_info.dart';
import '../../domain/models/group_member.dart';

/// 그룹 멤버 목록 Provider
/// select()를 사용해 groupId 변경 시에만 재조회 (isOwner 업데이트로 인한 무한 루프 방지)
final groupMembersProvider = FutureProvider<List<GroupMember>>((ref) async {
  final groupId = ref.watch(authProvider.select((s) => s.groupId));

  if (groupId == null) {
    throw Exception('그룹 ID가 없습니다');
  }

  final datasource = ref.watch(groupRemoteDatasourceProvider);
  return datasource.getMembers(groupId);
});

/// 현재 사용자가 관리자(오너)인지 여부
/// - authState.isOwner: localStorage 캐시값 (앱 시작 시 즉시 사용 가능)
/// - membersAsync.valueOrNull: 멤버 목록 로드 후 정확한 값으로 업데이트
final isCurrentUserAdminProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  final membersAsync = ref.watch(groupMembersProvider);
  final currentUserId = authState.uid ?? '';

  return membersAsync.valueOrNull?.any(
        (m) => m.userId == currentUserId && m.isAdmin,
      ) ??
      authState.isOwner;
});

/// 내가 속한 그룹 목록 Provider
final myGroupsProvider = FutureProvider<List<GroupInfo>>((ref) async {
  final datasource = ref.watch(groupRemoteDatasourceProvider);
  return datasource.getMyGroups();
});

/// 그룹 관리 액션 Provider (내보내기, 코드 재생성)
class GroupManagementNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  GroupRemoteDatasource get _datasource {
    return ref.read(groupRemoteDatasourceProvider);
  }

  /// 멤버 내보내기
  Future<bool> removeMember(String userId) async {
    state = const AsyncLoading();
    try {
      final groupId = ref.read(authProvider).groupId;
      if (groupId == null) {
        throw Exception('그룹 ID가 없습니다');
      }

      await _datasource.removeMember(groupId, userId);
      ref.invalidate(groupMembersProvider);
      state = const AsyncData(null);
      return true;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      return false;
    }
  }

  /// 그룹 코드 재생성
  Future<String?> regenerateGroupCode() async {
    state = const AsyncLoading();
    try {
      final groupId = ref.read(authProvider).groupId;
      if (groupId == null) {
        throw Exception('그룹 ID가 없습니다');
      }

      final newCode = await _datasource.regenerateGroupCode(groupId);
      state = const AsyncData(null);
      return newCode;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      return null;
    }
  }
}

final groupManagementProvider =
    AsyncNotifierProvider<GroupManagementNotifier, void>(
      () => GroupManagementNotifier(),
    );
