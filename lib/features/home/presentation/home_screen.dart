import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/fcm_service.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/providers/auth_provider.dart';
import 'widgets/today_question_card.dart';
import 'widgets/answer_calendar.dart';
import 'providers/home_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _analytics = AnalyticsService();

  @override
  void initState() {
    super.initState();

    // GA4: 화면 조회
    _analytics.logScreenView(screenName: 'home');

    // FCM 알림 탭 콜백 등록 (앱 실행 중 탭 + 콜드 스타트 pending 처리)
    FcmService.setOnNotificationTap(_handleFcmNotificationTap);

    // GA4: 오늘의 질문 조회 (화면 로드 후)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final question = ref.read(todayQuestionProvider).valueOrNull;
      if (question != null) {
        _analytics.logViewTodayQuestion(questionId: question.id);
      }
    });
  }

  void _handleFcmNotificationTap(Map<String, dynamic> data) {
    final questionDate = (data['questionDate'] ?? data['date']) as String?;
    debugPrint('[FCM] 탭 네비게이션 → questionDate: $questionDate, data: $data');

    if (questionDate != null && mounted) {
      context.push('/answer/$questionDate');
    }
  }

  @override
  Widget build(BuildContext context) {
    final questionAsync = ref.watch(todayQuestionProvider);
    final authState = ref.watch(authProvider);
    final groupName = authState.groupName ?? '우리 가족';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(todayQuestionProvider);
            final selectedMonth = ref.read(selectedMonthProvider);
            ref.invalidate(monthlyCalendarProvider(selectedMonth));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 헤더
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: groupName,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.text,
                                ),
                              ),
                              const TextSpan(
                                text: '\n의 생각은?',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.text,
                                ),
                              ),
                            ],
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: Image.asset(
                          'assets/icon/ic_setting.png',
                          width: 22,
                          height: 22,
                          color: AppColors.subText,
                          colorBlendMode: BlendMode.srcIn,
                        ),
                        onPressed: () => context.push('/settings'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 오늘의 질문 카드
                questionAsync.when(
                  skipLoadingOnRefresh: false,
                  data: (question) => TodayQuestionCard(question: question),
                  loading: () => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    height: 200,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  error: (error, stack) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 48,
                            color: AppColors.error,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '질문을 불러오는데 실패했습니다',
                            style: TextStyle(color: AppColors.error),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () =>
                                ref.invalidate(todayQuestionProvider),
                            child: const Text('다시 시도'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // 캘린더
                const AnswerCalendar(),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
