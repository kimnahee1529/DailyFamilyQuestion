import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/models/group_info.dart';
import '../../domain/models/group_member.dart';

/// 그룹 관리 원격 데이터소스
class GroupRemoteDatasource {
  final Dio _dio;

  GroupRemoteDatasource(this._dio);

  /// 그룹 멤버 목록 가져오기 API 호출
  Future<List<GroupMember>> getMembers(String groupId) async {
    try {
      final response = await _dio.get(ApiConstants.groupMembers(groupId));

      final List<dynamic> memberList = response.data as List<dynamic>;
      return memberList
          .map((json) => GroupMember.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// 멤버 내보내기 (강퇴) API 호출
  Future<void> removeMember(String groupId, String userId) async {
    try {
      await _dio.delete('/groups/$groupId/members/$userId');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// 내가 속한 그룹 목록 가져오기 API 호출
  Future<List<GroupInfo>> getMyGroups() async {
    try {
      final response = await _dio.get(ApiConstants.myGroups);

      final List<dynamic> groupList = response.data as List<dynamic>;
      return groupList
          .map((json) => GroupInfo.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// 그룹 코드 재생성 API 호출
  Future<String> regenerateGroupCode(String groupId) async {
    try {
      final response = await _dio.post(ApiConstants.regenerateGroupCode(groupId));
      return response.data['groupCode'] as String;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// 그룹 설정 조회 API 호출
  Future<Map<String, dynamic>> getGroupSettings(String groupId) async {
    try {
      final response = await _dio.get(ApiConstants.groupSettings(groupId));

      return {
        'groupId': response.data['groupId'],
        'name': response.data['name'],
        'inviteCode': response.data['groupCode'], // API: groupCode
        'answerDeadlineTime': response.data['answerDeadlineTime'],
        'pushEnabled': response.data['pushEnabled'],
      };
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// 그룹 설정 변경 API 호출 (PATCH /groups/{groupId}/settings)
  Future<void> updateGroupSettings(
    String groupId, {
    bool? pushEnabled,
    String? answerDeadlineTime, // HH:mm:ss
  }) async {
    try {
      final data = <String, dynamic>{};
      if (pushEnabled != null) data['pushEnabled'] = pushEnabled;
      if (answerDeadlineTime != null) data['answerDeadlineTime'] = answerDeadlineTime;

      await _dio.patch(ApiConstants.groupSettings(groupId), data: data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// 그룹 나가기 API 호출 (DELETE /groups/{groupId}/members/me)
  Future<void> leaveGroup(String groupId) async {
    try {
      await _dio.delete('/groups/$groupId/members/me');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// 그룹 이름 변경 API 호출 (PATCH /groups/{groupId}/name)
  Future<void> updateGroupName(String groupId, String groupName) async {
    try {
      await _dio.patch(
        ApiConstants.updateGroupName(groupId),
        data: {'groupName': groupName},
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// 내 닉네임 변경 API 호출
  Future<void> updateMemberNickname(String groupId, String nickname) async {
    try {
      await _dio.patch(
        ApiConstants.updateMemberNickname(groupId),
        data: {'nickname': nickname},
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

/// 그룹 데이터소스 Provider
final groupRemoteDatasourceProvider = Provider<GroupRemoteDatasource>((ref) {
  final dio = ref.watch(dioClientProvider);
  return GroupRemoteDatasource(dio);
});
