import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/models/question.dart';

part 'question_dto.freezed.dart';

/// 질문 DTO (Data Transfer Object)
@freezed
class QuestionDto with _$QuestionDto {
  const QuestionDto._();

  const factory QuestionDto({
    @JsonKey(name: 'questionId') required String id,
    required String content,
    required DateTime date,
    @JsonKey(name: 'hasAnswered') @Default(false) bool isAnswered,
    @JsonKey(name: 'answerCount') @Default(0) int totalAnswers,
    @JsonKey(name: 'memberCount') @Default(1) int requiredAnswers,
    @Default(false) bool isUnlocked,
  }) = _QuestionDto;

  /// JSON에서 변환 (API: questionId, content, hasAnswered, answerCount, memberCount, isUnlocked)
  factory QuestionDto.fromJson(Map<String, dynamic> json) {
    return QuestionDto(
      id: json['questionId'].toString(),
      content: json['content'] as String,
      date: DateTime.now(), // date는 항상 현재 시간
      isAnswered: (json['hasAnswered'] as bool?) ?? false,
      totalAnswers: (json['answerCount'] as int?) ?? 0,
      requiredAnswers: (json['memberCount'] as int?) ?? 1,
      isUnlocked: (json['isUnlocked'] as bool?) ?? false,
    );
  }

  /// 도메인 모델로 변환
  Question toDomain() {
    return Question(
      id: id,
      content: content,
      date: date,
      isAnswered: isAnswered,
      totalAnswers: totalAnswers,
      requiredAnswers: requiredAnswers,
      isUnlocked: isUnlocked,
    );
  }
}
