/// 캘린더 날짜 모델
class CalendarDay {
  final DateTime date;
  final bool hasQuestion; // 질문이 있는 날인지
  final bool isAnswered; // 내가 답변했는지
  final bool isAllAnswered; // 모두 답변했는지
  final String? questionId; // 해당 날짜의 질문 ID
  final String? questionContent; // 해당 날짜의 질문 내용

  const CalendarDay({
    required this.date,
    required this.hasQuestion,
    required this.isAnswered,
    required this.isAllAnswered,
    this.questionId,
    this.questionContent,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CalendarDay &&
          runtimeType == other.runtimeType &&
          date == other.date &&
          hasQuestion == other.hasQuestion &&
          isAnswered == other.isAnswered &&
          isAllAnswered == other.isAllAnswered &&
          questionId == other.questionId &&
          questionContent == other.questionContent;

  @override
  int get hashCode =>
      date.hashCode ^
      hasQuestion.hashCode ^
      isAnswered.hashCode ^
      isAllAnswered.hashCode ^
      questionId.hashCode ^
      questionContent.hashCode;

  @override
  String toString() {
    return 'CalendarDay(date: $date, hasQuestion: $hasQuestion, '
        'isAnswered: $isAnswered, isAllAnswered: $isAllAnswered, '
        'questionId: $questionId, questionContent: $questionContent)';
  }
}
