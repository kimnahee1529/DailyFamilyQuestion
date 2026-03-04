import '../../../../shared/models/result.dart';
import '../models/question.dart';
import '../models/calendar_day.dart';

/// 질문 Repository 인터페이스
abstract class QuestionRepository {
  /// 오늘의 질문 가져오기
  Future<Result<Question>> getTodayQuestion(String groupId);

  /// 월별 캘린더 가져오기
  Future<Result<List<CalendarDay>>> getMonthlyCalendar({
    required String groupId,
    required int year,
    required int month,
  });

  /// 특정 질문 가져오기
  Future<Result<Question>> getQuestionById(String questionId);

  /// 날짜로 질문 가져오기 (YYYY-MM-DD)
  Future<Result<Question>> getQuestionByDate(String groupId, String date);
}
