import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/answer.dart';
import '../../data/repositories/answer_repository_impl.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../../../../shared/providers/auth_provider.dart';

/// 특정 날짜의 답변 목록 Provider (date: YYYY-MM-DD)
final answersProvider = FutureProvider.family<List<Answer>, String>((
  ref,
  questionDate,
) async {
  final groupId = ref.watch(authProvider).groupId;
  if (groupId == null) throw Exception('그룹 ID가 없습니다');

  final repository = ref.watch(answerRepositoryProvider);
  final result = await repository.getAnswers(groupId, questionDate);

  return result.when(
    success: (answers) {
      final sorted = [...answers]
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return sorted;
    },
    failure: (message) => throw Exception(message),
  );
});

/// 답변 제출 상태를 관리하는 Provider
class AnswerSubmissionNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  /// 답변 제출하기
  Future<void> submitAnswer({
    required String questionId,
    required String questionDate,
    required String content,
  }) async {
    state = const AsyncLoading();

    final groupId = ref.read(authProvider).groupId ?? '';
    final repository = ref.read(answerRepositoryProvider);
    final result = await repository.submitAnswer(
      groupId: groupId,
      questionDate: questionDate,
      questionId: questionId,
      content: content,
    );

    state = result.when(
      success: (_) {
        ref.invalidate(answersProvider(questionDate));
        ref.invalidate(todayQuestionProvider);
        return const AsyncData(null);
      },
      failure: (message) => AsyncError(Exception(message), StackTrace.current),
    );
  }
}

/// 답변 제출 Provider
final answerSubmissionProvider =
    AsyncNotifierProvider<AnswerSubmissionNotifier, void>(
      () => AnswerSubmissionNotifier(),
    );
