import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/providers/auth_provider.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/onboarding/presentation/nickname_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/answer/presentation/answer_detail_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/settings/presentation/group_management_screen.dart';
import '../../features/settings/presentation/privacy_policy_screen.dart';
import '../services/analytics_service.dart';

/// GoRouter Provider
final routerProvider = Provider<GoRouter>((ref) {
  // 라우팅에 필요한 값(uid, groupId)만 감시 — groupName 변경 시 GoRouter 재생성 방지
  final isAuthenticated = ref.watch(
    authProvider.select((s) => s.isAuthenticated),
  );
  final hasGroup = ref.watch(authProvider.select((s) => s.hasGroup));

  return GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    observers: [
      AnalyticsService().getAnalyticsObserver(),
    ],
    redirect: (context, state) {
      final location = state.matchedLocation;

      // Splash 화면은 항상 허용
      if (location == '/splash') {
        return null;
      }

      // uid가 없으면 splash로 리다이렉트
      if (!isAuthenticated) {
        return '/splash';
      }

      // uid는 있지만 그룹이 없고, onboarding이 아니면 onboarding으로 리다이렉트
      if (!hasGroup && !location.startsWith('/onboarding')) {
        return '/onboarding';
      }

      // uid와 그룹이 모두 있는데 splash나 onboarding에 있으면 home으로 리다이렉트
      // 단, 닉네임 설정 화면과 그룹 추가 플로우는 예외
      if (isAuthenticated && hasGroup) {
        if (location == '/onboarding/nickname') {
          return null;
        }
        final isAddGroup = state.uri.queryParameters['addGroup'] == 'true';

        // 디버그 로그
        print('[Router] location: $location');
        print('[Router] uri: ${state.uri}');
        print('[Router] queryParameters: ${state.uri.queryParameters}');
        print('[Router] isAddGroup: $isAddGroup');

        if (isAddGroup && location.startsWith('/onboarding')) {
          return null;
        }
        if (location == '/splash' || location.startsWith('/onboarding')) {
          return '/home';
        }
      }

      // 그 외는 원래 경로 유지
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) {
          final addGroup = state.uri.queryParameters['addGroup'] == 'true';
          return OnboardingScreen(addGroup: addGroup);
        },
        routes: [
          GoRoute(
            path: 'nickname',
            name: 'nickname',
            builder: (context, state) {
              final groupCode = state.uri.queryParameters['groupCode'];
              final groupName = state.uri.queryParameters['groupName'] ?? '';
              final isCreate = state.uri.queryParameters['isCreate'] == 'true';
              return NicknameScreen(
                groupCode: groupCode,
                groupName: groupName,
                isCreate: isCreate,
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/answer/:date',
        name: 'answer',
        builder: (context, state) {
          final questionDate = state.pathParameters['date']!;
          return AnswerDetailScreen(questionDate: questionDate);
        },
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'group-management',
            name: 'group-management',
            builder: (context, state) => const GroupManagementScreen(),
          ),
          GoRoute(
            path: 'privacy-policy',
            name: 'privacy-policy',
            builder: (context, state) => const PrivacyPolicyScreen(),
          ),
        ],
      ),
    ],
  );
});
