import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/question.dart';
import '../../domain/models/calendar_day.dart';
import '../../data/repositories/question_repository_impl.dart';
import '../../../../shared/providers/auth_provider.dart';

/// 오늘의 질문 Provider
final todayQuestionProvider = FutureProvider<Question>((ref) async {
  final groupId = ref.watch(authProvider).groupId;
  if (groupId == null) throw Exception('그룹 ID가 없습니다');

  final repository = ref.watch(questionRepositoryProvider);
  final result = await repository.getTodayQuestion(groupId);

  return result.when(
    success: (question) => question,
    failure: (message) => throw Exception(message),
  );
});

/// 월별 캘린더 Provider
final monthlyCalendarProvider =
    FutureProvider.family<List<CalendarDay>, DateTime>((ref, date) async {
      final groupId = ref.watch(authProvider.select((s) => s.groupId));
      if (groupId == null) throw Exception('그룹 ID가 없습니다');

      final repository = ref.watch(questionRepositoryProvider);
      final result = await repository.getMonthlyCalendar(
        groupId: groupId,
        year: date.year,
        month: date.month,
      );

      return result.when(
        success: (days) => days,
        failure: (message) => throw Exception(message),
      );
    });

/// 현재 선택된 월 Provider
final selectedMonthProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

/// 특정 질문 상세 Provider (questionId 기반)
final questionDetailProvider = FutureProvider.family<Question, String>((
  ref,
  questionId,
) async {
  final repository = ref.watch(questionRepositoryProvider);
  final result = await repository.getQuestionById(questionId);

  return result.when(
    success: (question) => question,
    failure: (message) => throw Exception(message),
  );
});

/// 날짜(YYYY-MM-DD)로 질문 가져오기 Provider
final questionByDateProvider = FutureProvider.family<Question, String>((
  ref,
  date,
) async {
  final groupId = ref.watch(authProvider.select((s) => s.groupId));
  if (groupId == null) throw Exception('그룹 ID가 없습니다');

  final repository = ref.watch(questionRepositoryProvider);
  final result = await repository.getQuestionByDate(groupId, date);

  return result.when(
    success: (question) => question,
    failure: (message) => throw Exception(message),
  );
});

/// 캘린더에서 선택된 날짜 Provider (null이면 선택 없음)
final selectedDateProvider = StateProvider<DateTime?>((ref) {
  return null;
});
