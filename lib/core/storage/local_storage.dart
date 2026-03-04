import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/storage_keys.dart';

final localStorageProvider = FutureProvider<LocalStorage>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return LocalStorage(prefs);
});

class LocalStorage {
  final SharedPreferences _prefs;

  LocalStorage(this._prefs);

  // UID
  Future<void> saveUid(String uid) async {
    await _prefs.setString(StorageKeys.uid, uid);
  }

  String? getUid() {
    return _prefs.getString(StorageKeys.uid);
  }

  Future<void> clearUid() async {
    await _prefs.remove(StorageKeys.uid);
  }

  // Active Group ID
  Future<void> saveActiveGroupId(String groupId) async {
    await _prefs.setString(StorageKeys.activeGroupId, groupId);
  }

  String? getActiveGroupId() {
    return _prefs.getString(StorageKeys.activeGroupId);
  }

  Future<void> clearActiveGroupId() async {
    await _prefs.remove(StorageKeys.activeGroupId);
  }

  // Today Question Cache
  Future<void> saveTodayQuestionCache(String json, DateTime date) async {
    await _prefs.setString(StorageKeys.todayQuestionCache, json);
    await _prefs.setString(
      StorageKeys.todayQuestionCacheDate,
      date.toIso8601String(),
    );
  }

  String? getTodayQuestionCache() {
    final dateStr = _prefs.getString(StorageKeys.todayQuestionCacheDate);
    if (dateStr == null) return null;

    final cacheDate = DateTime.parse(dateStr);
    final now = DateTime.now();

    // 같은 날짜인지 확인
    if (cacheDate.year == now.year &&
        cacheDate.month == now.month &&
        cacheDate.day == now.day) {
      return _prefs.getString(StorageKeys.todayQuestionCache);
    }

    return null;
  }

  Future<void> clearTodayQuestionCache() async {
    await _prefs.remove(StorageKeys.todayQuestionCache);
    await _prefs.remove(StorageKeys.todayQuestionCacheDate);
  }

  // Nickname
  Future<void> saveNickname(String nickname) async {
    await _prefs.setString(StorageKeys.nickname, nickname);
  }

  String? getNickname() {
    return _prefs.getString(StorageKeys.nickname);
  }

  // Notification Time
  Future<void> saveNotificationTime(int hour, int minute) async {
    await _prefs.setString(StorageKeys.notificationTime, '$hour:$minute');
  }

  (int hour, int minute)? getNotificationTime() {
    final timeStr = _prefs.getString(StorageKeys.notificationTime);
    if (timeStr == null) return null;

    final parts = timeStr.split(':');
    if (parts.length != 2) return null;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    if (hour == null || minute == null) return null;

    return (hour, minute);
  }

  // Notification Enabled
  Future<void> saveNotificationEnabled(bool enabled) async {
    await _prefs.setBool(StorageKeys.notificationEnabled, enabled);
  }

  bool getNotificationEnabled() {
    return _prefs.getBool(StorageKeys.notificationEnabled) ?? true;
  }

  // Deadline Time
  Future<void> saveDeadlineTime(int hour, int minute) async {
    await _prefs.setString(StorageKeys.deadlineTime, '$hour:$minute');
  }

  (int hour, int minute)? getDeadlineTime() {
    final timeStr = _prefs.getString(StorageKeys.deadlineTime);
    if (timeStr == null) return null;

    final parts = timeStr.split(':');
    if (parts.length != 2) return null;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    if (hour == null || minute == null) return null;

    return (hour, minute);
  }

  // FCM Token
  Future<void> saveFcmToken(String token) async {
    await _prefs.setString(StorageKeys.fcmToken, token);
  }

  String? getFcmToken() {
    return _prefs.getString(StorageKeys.fcmToken);
  }

  // Access Token
  Future<void> saveAccessToken(String token) async {
    await _prefs.setString(StorageKeys.accessToken, token);
  }

  String? getAccessToken() {
    return _prefs.getString(StorageKeys.accessToken);
  }

  Future<void> clearAccessToken() async {
    await _prefs.remove(StorageKeys.accessToken);
  }

  // Group Name
  Future<void> saveGroupName(String name) async {
    await _prefs.setString(StorageKeys.groupName, name);
  }

  String? getGroupName() {
    return _prefs.getString(StorageKeys.groupName);
  }

  Future<void> clearGroupName() async {
    await _prefs.remove(StorageKeys.groupName);
  }

  // Invite Code
  Future<void> saveGroupCode(String code) async {
    await _prefs.setString(StorageKeys.groupCode, code);
  }

  String? getGroupCode() {
    return _prefs.getString(StorageKeys.groupCode);
  }

  Future<void> clearGroupCode() async {
    await _prefs.remove(StorageKeys.groupCode);
  }

  // Is Owner
  Future<void> saveIsOwner(bool isOwner) async {
    await _prefs.setBool(StorageKeys.isOwner, isOwner);
  }

  bool getIsOwner() {
    return _prefs.getBool(StorageKeys.isOwner) ?? false;
  }

  // Clear All
  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
