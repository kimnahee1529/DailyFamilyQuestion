import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 백그라운드 메시지 핸들러 (top-level 함수여야 함)
/// ⚠️ notification 필드가 있는 메시지는 시스템이 자동 처리하여 이 핸들러가 호출되지 않음
/// 커스텀 알림이 필요하면 서버에서 data-only 메시지를 전송해야 함
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('[FCM] 백그라운드 메시지 수신: ${message.messageId}');
  debugPrint('[FCM] data: ${message.data}');

  // data-only 메시지인 경우 커스텀 알림 표시 (Android)
  if (Platform.isAndroid && message.data.isNotEmpty) {
    final title = message.data['title'] as String?;
    final body = message.data['body'] as String?;

    if (title != null && body != null) {
      final notification = FlutterLocalNotificationsPlugin();

      // 알림 채널 생성
      await notification
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);

      // 플러그인 초기화 (백그라운드 isolate에서는 재초기화 필요)
      await notification.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
      );

      // 커스텀 알림 표시
      await notification.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.max,  // HIGH → MAX (더 강력)
            priority: Priority.max,      // HIGH → MAX
            category: AndroidNotificationCategory.message,  // 메시지 카테고리
            icon: '@mipmap/ic_launcher',
            // BigTextStyle로 긴 텍스트 완전 표시
            styleInformation: BigTextStyleInformation(
              body,
              contentTitle: title,
              htmlFormatBigText: true,
              htmlFormatContentTitle: true,
            ),
          ),
        ),
      );
    }
  }
}

/// Android 알림 채널
const AndroidNotificationChannel _channel = AndroidNotificationChannel(
  'high_importance_channel',
  '중요 알림',
  description: '가족 질문 알림',
  importance: Importance.max,  // HIGH → MAX (포그라운드 헤드업 알림)
);

final FlutterLocalNotificationsPlugin _localNotifications =
    FlutterLocalNotificationsPlugin();

/// FCM 서비스
class FcmService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // 알림 활성화 여부 (앱 설정과 동기화)
  static bool _notificationEnabled = true;

  // 알림 탭 콜백 (HomeScreen에서 설정)
  static void Function(Map<String, dynamic> data)? _onNotificationTap;

  // 앱 종료 상태에서 탭한 경우 콜백이 설정되기 전 도착한 데이터 임시 저장
  static Map<String, dynamic>? _pendingNotificationData;

  /// 알림 탭 콜백 등록 (HomeScreen initState에서 호출)
  static void setOnNotificationTap(
    void Function(Map<String, dynamic> data) callback,
  ) {
    _onNotificationTap = callback;
    // 이미 대기 중인 데이터가 있으면 즉시 처리
    if (_pendingNotificationData != null) {
      callback(_pendingNotificationData!);
      _pendingNotificationData = null;
    }
  }

  static void _handleNotificationTap(Map<String, dynamic> data) {
    debugPrint('[FCM] 알림 탭 처리: $data');
    if (_onNotificationTap != null) {
      _onNotificationTap!(data);
    } else {
      _pendingNotificationData = data;
    }
  }

  /// 알림 활성화 여부 업데이트 (settings_provider에서 호출)
  static void setNotificationEnabled(bool enabled) {
    _notificationEnabled = enabled;
    // iOS 포그라운드 알림 표시 설정 업데이트
    FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: enabled,
      badge: enabled,
      sound: enabled,
    );
  }

  /// FCM 초기화
  Future<void> initialize() async {
    // 저장된 알림 설정 읽기 (앱 시작 시 적용)
    final prefs = await SharedPreferences.getInstance();
    _notificationEnabled = prefs.getBool('notification_enabled') ?? true;

    // 백그라운드 핸들러 등록
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // flutter_local_notifications 초기화
    await _initLocalNotifications();

    // 알림 권한 요청
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint('[FCM] 알림 권한 상태: ${settings.authorizationStatus}');

    // FCM 토큰 가져오기 및 로컬 저장
    try {
      final token = await getToken(); // 재시도 로직 포함된 메서드 사용
      if (token != null) {
        // 로컬에 토큰 저장 (서버 전송용)
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcm_token', token);
        debugPrint('[FCM] 토큰 저장 완료: ${token.substring(0, 20)}...');
      }
    } catch (e) {
      debugPrint('[FCM] 토큰 가져오기 실패 (시뮬레이터?): $e');
    }

    // 토큰 갱신 리스너
    _messaging.onTokenRefresh.listen((newToken) {
      debugPrint('[FCM] 토큰 갱신: $newToken');
      // TODO: 서버에 토큰 업데이트
    });

    // 포그라운드 메시지 리스너 → Android만 로컬 알림으로 표시
    // iOS는 setForegroundNotificationPresentationOptions에서 처리
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('[FCM] 포그라운드 메시지 수신');
      debugPrint('[FCM] 제목: ${message.notification?.title}');
      debugPrint('[FCM] 본문: ${message.notification?.body}');
      debugPrint('[FCM] data: ${message.data}');

      if (Platform.isAndroid) {
        _showLocalNotification(message);
      }
    });

    // 알림 탭으로 앱 열었을 때 (백그라운드 → 포그라운드)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('[FCM] 알림 탭으로 앱 열림: ${message.data}');
      _handleNotificationTap(message.data);
    });

    // 앱이 종료된 상태에서 알림 탭으로 열었을 때 (콜드 스타트)
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('[FCM] 초기 메시지 (콜드 스타트): ${initialMessage.data}');
      _handleNotificationTap(initialMessage.data);
    }

    // iOS 포그라운드 알림 표시 설정 (저장된 알림 설정 반영)
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: _notificationEnabled,
      badge: _notificationEnabled,
      sound: _notificationEnabled,
    );
  }

  /// 로컬 알림 플러그인 초기화
  Future<void> _initLocalNotifications() async {
    // Android 알림 채널 생성
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );

    await _localNotifications.initialize(initSettings);
  }

  /// 포그라운드 FCM 메시지를 로컬 알림으로 표시
  void _showLocalNotification(RemoteMessage message) {
    if (!_notificationEnabled) return;

    // notification 필드 또는 data 필드에서 제목/본문 추출
    String? title;
    String? body;

    if (message.notification != null) {
      // notification 필드가 있는 경우 (기존 방식)
      title = message.notification!.title;
      body = message.notification!.body;
    } else if (message.data.isNotEmpty) {
      // data-only 메시지인 경우
      title = message.data['title'] as String?;
      body = message.data['body'] as String?;
    }

    // title이 없으면 알림 표시 안 함 (body는 선택사항)
    if (title == null) return;

    _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body ?? '',  // body가 null이면 빈 문자열 사용
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.max,  // HIGH → MAX (더 강력)
          priority: Priority.max,      // HIGH → MAX
          category: AndroidNotificationCategory.message,  // 메시지 카테고리
          icon: '@mipmap/ic_launcher',
          // 긴 텍스트를 전체 표시하기 위한 BigTextStyle
          styleInformation: BigTextStyleInformation(
            body ?? '',  // body가 null이면 빈 문자열
            contentTitle: title,
            htmlFormatBigText: true,
            htmlFormatContentTitle: true,
          ),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  /// FCM 토큰 가져오기 (시뮬레이터에서는 null 반환)
  Future<String?> getToken() async {
    try {
      // iOS에서는 APNS 토큰을 먼저 확인
      if (Platform.isIOS) {
        // APNS 토큰이 준비될 때까지 최대 3초 대기 (재시도 3번)
        String? apnsToken;
        for (int i = 0; i < 3; i++) {
          apnsToken = await _messaging.getAPNSToken();
          if (apnsToken != null) {
            debugPrint('[FCM] APNS 토큰 확인: ${apnsToken.substring(0, 10)}...');
            break;
          }
          debugPrint('[FCM] APNS 토큰 대기 중... (${i + 1}/3)');
          await Future.delayed(const Duration(seconds: 1));
        }

        if (apnsToken == null) {
          debugPrint('[FCM] APNS 토큰이 준비되지 않았습니다 (시뮬레이터?)');
          return null;
        }
      }

      final token = await _messaging.getToken();
      if (token != null) {
        debugPrint('[FCM] FCM 토큰 받기 성공: ${token.substring(0, 20)}...');
      }
      return token;
    } catch (e) {
      debugPrint('[FCM] 토큰 가져오기 실패 (시뮬레이터?): $e');
      return null;
    }
  }
}
