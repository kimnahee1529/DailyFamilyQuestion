import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
// import 'core/services/crashlytics_service.dart';  // 나중에 추가 예정
import 'core/services/fcm_service.dart';
import 'firebase_options.dart';

void main() async {
  debugPrint('━━━━━━ MAIN 시작 ━━━━━━');

  WidgetsFlutterBinding.ensureInitialized();

  try {
    debugPrint('[main] Firebase 초기화 시작');
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('[main] Firebase 초기화 완료');

    // FCM 초기화
    debugPrint('[main] FCM 초기화 시작');
    final fcmService = FcmService();
    await fcmService.initialize();
    debugPrint('[main] FCM 초기화 완료');
  } catch (e, stackTrace) {
    debugPrint('[main] 초기화 에러: $e');
    debugPrint('[main] 스택 트레이스: $stackTrace');
  }

  debugPrint('━━━━━━ 앱 실행 ━━━━━━');
  runApp(const ProviderScope(child: DailyFamilyQuestionApp()));
}
