import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/fcm_service.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../shared/providers/auth_provider.dart';
import '../../data/datasources/group_remote_datasource.dart';

/// 사용자 설정 상태
class UserSettings {
  final String nickname;
  final bool notificationEnabled;
  final TimeOfDay notificationTime;
  final TimeOfDay deadlineTime;

  const UserSettings({
    required this.nickname,
    required this.notificationEnabled,
    required this.notificationTime,
    required this.deadlineTime,
  });

  UserSettings copyWith({
    String? nickname,
    bool? notificationEnabled,
    TimeOfDay? notificationTime,
    TimeOfDay? deadlineTime,
  }) {
    return UserSettings(
      nickname: nickname ?? this.nickname,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      notificationTime: notificationTime ?? this.notificationTime,
      deadlineTime: deadlineTime ?? this.deadlineTime,
    );
  }
}

/// Settings Notifier
class SettingsNotifier extends StateNotifier<UserSettings> {
  final LocalStorage _localStorage;
  final Ref _ref;

  SettingsNotifier(this._localStorage, this._ref)
    : super(
        UserSettings(
          nickname: _localStorage.getNickname() ?? '가족',
          notificationEnabled: _localStorage.getNotificationEnabled(),
          notificationTime: _getTimeFromStorage(
            _localStorage.getNotificationTime(),
            const TimeOfDay(hour: 20, minute: 0),
          ),
          deadlineTime: _getTimeFromStorage(
            _localStorage.getDeadlineTime(),
            const TimeOfDay(hour: 22, minute: 0),
          ),
        ),
      );

  static TimeOfDay _getTimeFromStorage(
    (int, int)? time,
    TimeOfDay defaultTime,
  ) {
    if (time != null) {
      return TimeOfDay(hour: time.$1, minute: time.$2);
    }
    return defaultTime;
  }

  /// 닉네임 변경
  Future<void> updateNickname(String nickname) async {
    if (nickname.trim().isEmpty) {
      throw Exception('닉네임을 입력해주세요');
    }

    // 서버에 닉네임 변경 API 호출 (실패해도 로컬 저장은 계속 진행)
    final authState = _ref.read(authProvider);
    final groupId = authState.groupId;

    if (groupId != null) {
      try {
        final datasource = _ref.read(groupRemoteDatasourceProvider);
        await datasource.updateMemberNickname(groupId, nickname);
      } catch (e) {
        // 강퇴된 경우 등 서버 호출 실패 시 무시하고 로컬 저장 진행
        debugPrint('⚠️ [updateNickname] 서버 저장 실패 (무시됨): $e');
      }
    }

    // 로컬 저장 및 상태 업데이트
    await _localStorage.saveNickname(nickname);
    state = state.copyWith(nickname: nickname);
  }

  /// 알림 on/off 변경 (개인 설정 — 로컬 및 포그라운드 FCM만 제어)
  Future<void> toggleNotification(bool enabled) async {
    await _localStorage.saveNotificationEnabled(enabled);
    state = state.copyWith(notificationEnabled: enabled);
    // 포그라운드 FCM 알림 설정 즉시 업데이트
    FcmService.setNotificationEnabled(enabled);
  }

  /// 알림 시간 변경
  Future<void> updateNotificationTime(TimeOfDay time) async {
    await _localStorage.saveNotificationTime(time.hour, time.minute);
    state = state.copyWith(notificationTime: time);
  }

  /// 답변 마감 시간 변경 (그룹장 전용)
  Future<void> updateDeadlineTime(TimeOfDay time) async {
    await _localStorage.saveDeadlineTime(time.hour, time.minute);
    state = state.copyWith(deadlineTime: time);

    // 서버에 answerDeadlineTime 변경 API 호출 (HH:mm:ss 형식)
    final groupId = _ref.read(authProvider).groupId;
    if (groupId != null) {
      final timeStr =
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:00';
      final datasource = _ref.read(groupRemoteDatasourceProvider);
      await datasource.updateGroupSettings(groupId, answerDeadlineTime: timeStr);
    }
  }

  /// 그룹 설정 조회 및 로컬 저장
  Future<void> fetchAndSaveGroupSettings() async {
    final authState = _ref.read(authProvider);
    final groupId = authState.groupId;

    if (groupId == null) {
      throw Exception('그룹 ID가 없습니다');
    }

    // 데이터소스에서 그룹 설정 조회
    final datasource = _ref.read(groupRemoteDatasourceProvider);
    final groupSettings = await datasource.getGroupSettings(groupId);

    // 그룹 코드 저장
    final groupCode = groupSettings['inviteCode'] as String?;
    if (groupCode != null && groupCode.isNotEmpty) {
      await _ref.read(authProvider.notifier).setGroupCode(groupCode);
    }

    // 그룹 이름 저장
    final groupName = groupSettings['name'] as String?;
    if (groupName != null && groupName.isNotEmpty) {
      await _localStorage.saveGroupName(groupName);
      await _ref.read(authProvider.notifier).setGroupName(groupName);
    }

    // answerDeadlineTime 파싱 및 저장 (HH:mm:ss 형식)
    final deadlineTimeStr = groupSettings['answerDeadlineTime'] as String?;
    if (deadlineTimeStr != null) {
      final parts = deadlineTimeStr.split(':');
      if (parts.length >= 2) {
        final hour = int.tryParse(parts[0]);
        final minute = int.tryParse(parts[1]);
        if (hour != null && minute != null) {
          await _localStorage.saveDeadlineTime(hour, minute);
          state = state.copyWith(deadlineTime: TimeOfDay(hour: hour, minute: minute));
        }
      }
    }

    // pushEnabled 저장 (서버 알림 설정을 로컬에 반영)
    final pushEnabled = groupSettings['pushEnabled'] as bool?;
    if (pushEnabled != null) {
      await _localStorage.saveNotificationEnabled(pushEnabled);
      state = state.copyWith(notificationEnabled: pushEnabled);
    }
  }
}

/// Settings Provider
final settingsProvider = StateNotifierProvider<SettingsNotifier, UserSettings>((
  ref,
) {
  final localStorage = ref.watch(localStorageProvider).value;

  if (localStorage == null) {
    throw Exception('LocalStorage not initialized');
  }

  return SettingsNotifier(localStorage, ref);
});
