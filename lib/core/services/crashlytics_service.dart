import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Firebase Crashlytics 서비스
class CrashlyticsService {
  static final CrashlyticsService _instance = CrashlyticsService._internal();
  factory CrashlyticsService() => _instance;
  CrashlyticsService._internal();

  final FirebaseCrashlytics _crashlytics = FirebaseCrashlytics.instance;

  /// Crashlytics 초기화
  /// (에러 핸들러는 main.dart에서 직접 설정)
  Future<void> initialize() async {
    try {
      // Debug 모드에서는 Crashlytics 비활성화
      await _crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);

      debugPrint('[Crashlytics] 초기화 완료 (Debug 모드: 비활성화)');
    } catch (e) {
      debugPrint('[Crashlytics] 초기화 실패: $e');
    }
  }

  /// Flutter Fatal Error를 Crashlytics에 기록
  void recordFlutterFatalError(FlutterErrorDetails details) {
    _crashlytics.recordFlutterFatalError(details);
  }

  /// 사용자 ID 설정
  Future<void> setUserId(String userId) async {
    try {
      await _crashlytics.setUserIdentifier(userId);
      debugPrint('[Crashlytics] 사용자 ID 설정: $userId');
    } catch (e) {
      debugPrint('[Crashlytics] 사용자 ID 설정 실패: $e');
    }
  }

  /// 커스텀 키-값 설정
  Future<void> setCustomKey(String key, dynamic value) async {
    try {
      await _crashlytics.setCustomKey(key, value);
      debugPrint('[Crashlytics] 커스텀 키 설정: $key = $value');
    } catch (e) {
      debugPrint('[Crashlytics] 커스텀 키 설정 실패: $e');
    }
  }

  /// 에러 기록 (비치명적)
  Future<void> recordError(
    dynamic error,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
  }) async {
    try {
      await _crashlytics.recordError(
        error,
        stackTrace,
        reason: reason,
        fatal: fatal,
      );
      debugPrint('[Crashlytics] 에러 기록: $error');
    } catch (e) {
      debugPrint('[Crashlytics] 에러 기록 실패: $e');
    }
  }

  /// 로그 메시지 기록
  Future<void> log(String message) async {
    try {
      await _crashlytics.log(message);
      debugPrint('[Crashlytics] 로그: $message');
    } catch (e) {
      debugPrint('[Crashlytics] 로그 기록 실패: $e');
    }
  }

  /// 테스트 크래시 (테스트용)
  void testCrash() {
    _crashlytics.crash();
  }
}
