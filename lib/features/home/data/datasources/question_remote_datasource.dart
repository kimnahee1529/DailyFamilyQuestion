import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/question_dto.dart';
import '../models/calendar_dto.dart';

/// 질문 원격 데이터소스
class QuestionRemoteDatasource {
  final Dio _dio;

  QuestionRemoteDatasource(this._dio);

  /// 오늘의 질문 가져오기
  Future<QuestionDto> getTodayQuestion(String groupId) async {
    try {
      final response = await _dio.get(ApiConstants.todayQuestion(groupId));
      return QuestionDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// 특정 날짜의 질문 가져오기 (GET /groups/{groupId}/questions/{date})
  Future<QuestionDto> getQuestionByDate(String groupId, String date) async {
    try {
      debugPrint('[API] getQuestionByDate - groupId: $groupId, date: $date');
      debugPrint('[API] URL: ${ApiConstants.questionDetail(groupId, date)}');
      final response = await _dio.get(
        ApiConstants.questionDetail(groupId, date),
      );
      debugPrint('[API] Response status: ${response.statusCode}');
      debugPrint('[API] Response data: ${response.data}');
      final data = response.data as Map<String, dynamic>;
      return QuestionDto(
        id: data['questionId'].toString(),
        content: data['content'] as String,
        date: DateTime.parse(date),
        isAnswered: (data['hasAnswered'] as bool?) ?? false,
        totalAnswers: (data['answerCount'] as int?) ?? 0,
        requiredAnswers: (data['memberCount'] as int?) ?? 1,
        isUnlocked: (data['isUnlocked'] as bool?) ?? false,
      );
    } on DioException catch (e) {
      debugPrint('[API] DioException - statusCode: ${e.response?.statusCode}');
      debugPrint('[API] Error response: ${e.response?.data}');
      throw ApiException.fromDioException(e);
    }
  }

  /// 월별 캘린더 가져오기 (GET /groups/{groupId}/questions?year=YYYY&month=M)
  Future<List<CalendarDayDto>> getMonthlyCalendar({
    required String groupId,
    required int year,
    required int month,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.monthlyQuestions(groupId),
        queryParameters: {'year': year, 'month': month},
      );

      final List<dynamic> questions =
          (response.data['questions'] as List?) ?? [];

      return questions.map((json) {
        final map = json as Map<String, dynamic>;
        final date = DateTime.parse(map['questionDate'] as String);
        final answerCount = (map['answerCount'] as num?)?.toInt() ?? 0;
        final memberCount = (map['memberCount'] as num?)?.toInt() ?? 1;

        // 디버그: 과거 질문의 memberCount 확인
        debugPrint('[Calendar] 📅 ${map['questionDate']}: answerCount=$answerCount, memberCount=$memberCount, isAllAnswered=${answerCount >= memberCount}');

        return CalendarDayDto(
          date: date,
          hasQuestion: true,
          isAnswered: answerCount > 0,
          isAllAnswered: answerCount >= memberCount,
          questionId: map['questionId']?.toString(),
          questionContent: map['content'] as String?,
        );
      }).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

/// 질문 데이터소스 Provider
final questionRemoteDatasourceProvider = Provider<QuestionRemoteDatasource>((
  ref,
) {
  final dio = ref.watch(dioClientProvider);
  return QuestionRemoteDatasource(dio);
});
