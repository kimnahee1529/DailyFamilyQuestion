import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Google Analytics 4 (Firebase Analytics) 서비스
class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  /// FirebaseAnalyticsObserver 반환 (GoRouter에서 사용)
  FirebaseAnalyticsObserver getAnalyticsObserver() =>
      FirebaseAnalyticsObserver(analytics: _analytics);

  // ============================================================
  // 화면 조회 이벤트
  // ============================================================

  /// 화면 조회 로깅
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    try {
      await _analytics.logScreenView(
        screenName: screenName,
        screenClass: screenClass ?? screenName,
      );
      debugPrint('[Analytics] 화면 조회: $screenName');
    } catch (e) {
      debugPrint('[Analytics] 화면 조회 로깅 실패: $e');
    }
  }

  // ============================================================
  // 사용자 속성
  // ============================================================

  /// 사용자 ID 설정
  Future<void> setUserId(String? userId) async {
    try {
      await _analytics.setUserId(id: userId);
      debugPrint('[Analytics] 사용자 ID 설정: $userId');
    } catch (e) {
      debugPrint('[Analytics] 사용자 ID 설정 실패: $e');
    }
  }

  /// 사용자 속성 설정
  Future<void> setUserProperty({
    required String name,
    required String? value,
  }) async {
    try {
      await _analytics.setUserProperty(name: name, value: value);
      debugPrint('[Analytics] 사용자 속성 설정: $name = $value');
    } catch (e) {
      debugPrint('[Analytics] 사용자 속성 설정 실패: $e');
    }
  }

  // ============================================================
  // 온보딩 이벤트
  // ============================================================

  /// 온보딩 시작
  Future<void> logOnboardingStart() async {
    await _logEvent('onboarding_start');
  }

  /// 온보딩 완료
  Future<void> logOnboardingComplete({
    required bool isGroupCreated,
    String? groupSize,
  }) async {
    await _logEvent('onboarding_complete', parameters: {
      'is_group_created': isGroupCreated,
      if (groupSize != null) 'group_size': groupSize,
    });
  }

  // ============================================================
  // 그룹 이벤트
  // ============================================================

  /// 그룹 생성
  Future<void> logGroupCreate({required String groupId}) async {
    await _logEvent('group_create', parameters: {
      'group_id': groupId,
    });
  }

  /// 그룹 참여
  Future<void> logGroupJoin({required String groupId}) async {
    await _logEvent('group_join', parameters: {
      'group_id': groupId,
    });
  }

  /// 그룹 전환
  Future<void> logGroupSwitch({required String groupId}) async {
    await _logEvent('group_switch', parameters: {
      'group_id': groupId,
    });
  }

  // ============================================================
  // 질문 & 답변 이벤트
  // ============================================================

  /// 오늘의 질문 조회
  Future<void> logViewTodayQuestion({
    required String questionId,
  }) async {
    await _logEvent('view_today_question', parameters: {
      'question_id': questionId,
    });
  }

  /// 답변 작성
  Future<void> logSubmitAnswer({
    required String questionId,
    required int answerLength,
  }) async {
    await _logEvent('submit_answer', parameters: {
      'question_id': questionId,
      'answer_length': answerLength,
    });
  }

  /// 답변 수정
  Future<void> logEditAnswer({
    required String questionId,
  }) async {
    await _logEvent('edit_answer', parameters: {
      'question_id': questionId,
    });
  }

  /// 답변 삭제
  Future<void> logDeleteAnswer({
    required String questionId,
  }) async {
    await _logEvent('delete_answer', parameters: {
      'question_id': questionId,
    });
  }

  /// 답변 상세 조회
  Future<void> logViewAnswerDetail({
    required String questionDate,
  }) async {
    await _logEvent('view_answer_detail', parameters: {
      'question_date': questionDate,
    });
  }

  // ============================================================
  // 설정 이벤트
  // ============================================================

  /// 알림 설정 변경
  Future<void> logToggleNotification({required bool enabled}) async {
    await _logEvent('toggle_notification', parameters: {
      'enabled': enabled,
    });
  }

  /// 닉네임 변경
  Future<void> logUpdateNickname() async {
    await _logEvent('update_nickname');
  }

  /// 마감 시간 변경 (관리자)
  Future<void> logUpdateDeadlineTime({
    required String newTime,
  }) async {
    await _logEvent('update_deadline_time', parameters: {
      'new_time': newTime,
    });
  }

  // ============================================================
  // 기타 이벤트
  // ============================================================

  /// 개인정보처리방침 조회
  Future<void> logViewPrivacyPolicy() async {
    await _logEvent('view_privacy_policy');
  }

  /// 공유하기
  Future<void> logShare({
    required String contentType,
    String? itemId,
  }) async {
    await _logEvent('share', parameters: {
      'content_type': contentType,
      if (itemId != null) 'item_id': itemId,
    });
  }

  // ============================================================
  // 헬퍼 메서드
  // ============================================================

  /// 커스텀 이벤트 로깅
  Future<void> _logEvent(
    String eventName, {
    Map<String, Object>? parameters,
  }) async {
    try {
      await _analytics.logEvent(
        name: eventName,
        parameters: parameters,
      );
      debugPrint('[Analytics] 이벤트: $eventName ${parameters ?? ""}');
    } catch (e) {
      debugPrint('[Analytics] 이벤트 로깅 실패 ($eventName): $e');
    }
  }
}
