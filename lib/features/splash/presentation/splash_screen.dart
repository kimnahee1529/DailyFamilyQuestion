import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/fcm_service.dart';
import '../../../core/storage/local_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/providers/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  // 스플래시 화면에 표시할 랜덤 문구 목록
  static const List<String> _splashMessages = [
    '오늘의 질문은?',
    '매일 만나는 우리 가족',
    '함께 나누는 하루',
  ];

  late final String _displayMessage;

  @override
  void initState() {
    super.initState();
    // 랜덤 문구 선택
    final random = Random();
    _displayMessage = _splashMessages[random.nextInt(_splashMessages.length)];

    // 빌드가 완료된 후에 초기화 실행
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initialize();
    });
  }

  Future<void> _initialize() async {
    try {
      // 1. FCM 토큰 받기 (최대 3초, 실패해도 계속 진행)
      final fcmService = FcmService();
      String? token;

      try {
        // iOS 실제 기기에서는 APNS 토큰이 늦게 도착할 수 있으므로 재시도
        for (int i = 0; i < 3; i++) {
          token = await fcmService.getToken();
          if (token != null) break;

          // 토큰을 못 받았으면 500ms 대기 후 재시도
          await Future.delayed(const Duration(milliseconds: 500));
        }

        if (token != null) {
          final localStorage = await ref.read(localStorageProvider.future);
          await localStorage.saveFcmToken(token);
          debugPrint('[Splash] FCM 토큰 저장 완료');
        } else {
          // 토큰을 못 받았지만 계속 진행 (나중에 업데이트)
          debugPrint('[Splash] FCM 토큰을 받지 못했습니다. 나중에 업데이트됩니다.');
        }
      } catch (e) {
        debugPrint('[Splash] FCM 토큰 받기 실패 (계속 진행): $e');
      }

      // 2. uid가 없으면 로그인 시도 (FCM 토큰 포함해서 전송)
      final authNotifier = ref.read(authProvider.notifier);
      final authState = ref.read(authProvider);

      if (!authState.isAuthenticated) {
        debugPrint('[Splash] 로그인 시도...');
        await authNotifier.signIn();
        debugPrint('[Splash] 로그인 완료');
      }

      // 초기화 완료 후 네비게이션은 GoRouter의 redirect가 처리
      // 짧은 딜레이로 스플래시 화면 표시
      await Future.delayed(const Duration(milliseconds: 300));

      if (!mounted) return;

      // GoRouter가 자동으로 리다이렉트하도록 home으로 이동 시도
      // redirect 로직이 실제 목적지를 결정함
      debugPrint('[Splash] 홈으로 이동');
      context.go('/home');
    } catch (e, stackTrace) {
      // 에러 발생 시 스낵바 표시
      debugPrint('[Splash] 초기화 에러: $e');
      debugPrint('[Splash] 스택 트레이스: $stackTrace');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('초기화 실패: $e'),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 5),
        ),
      );

      // 재시도 버튼 표시를 위해 상태 업데이트
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 앱 로고 또는 제목
            Text(
              _displayMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
                height: 1.3,
              ),
            ),

            // 에러 발생 시에만 메시지와 재시도 버튼 표시
            if (authState.error != null) ...[
              const SizedBox(height: 48),
              Text(
                authState.error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.error, fontSize: 14),
              ),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _initialize, child: const Text('재시도')),
            ],
          ],
        ),
      ),
    );
  }
}
