import '../../domain/models/calendar_day.dart';

/// 캘린더 날짜 DTO
class CalendarDayDto {
  final DateTime date;
  final bool hasQuestion;
  final bool isAnswered;
  final bool isAllAnswered;
  final String? questionId;
  final String? questionContent;

  CalendarDayDto({
    required this.date,
    required this.hasQuestion,
    required this.isAnswered,
    required this.isAllAnswered,
    this.questionId,
    this.questionContent,
  });

  /// JSON에서 변환
  factory CalendarDayDto.fromJson(Map<String, dynamic> json) {
    return CalendarDayDto(
      date: DateTime.parse((json['date'] as String?) ?? DateTime.now().toIso8601String()),
      hasQuestion: (json['hasQuestion'] as bool?) ?? false,
      isAnswered: (json['isAnswered'] as bool?) ?? false,
      isAllAnswered: (json['isAllAnswered'] as bool?) ?? false,
      questionId: json['questionId']?.toString(),
      questionContent: json['questionContent'] as String?,
    );
  }

  /// 도메인 모델로 변환
  CalendarDay toDomain() {
    return CalendarDay(
      date: date,
      hasQuestion: hasQuestion,
      isAnswered: isAnswered,
      isAllAnswered: isAllAnswered,
      questionId: questionId,
      questionContent: questionContent,
    );
  }
}
