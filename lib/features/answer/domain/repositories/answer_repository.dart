import '../../../../shared/models/result.dart';
import '../models/answer.dart';

/// 답변 Repository 인터페이스
abstract class AnswerRepository {
  /// 특정 날짜의 모든 답변 가져오기 (date: YYYY-MM-DD)
  Future<Result<List<Answer>>> getAnswers(String groupId, String date);

  /// 답변 제출하기
  Future<Result<void>> submitAnswer({
    required String groupId,
    required String questionDate,
    required String questionId,
    required String content,
  });
}
