import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/models/answer.dart';

part 'answer_dto.freezed.dart';

/// 답변 DTO (Data Transfer Object)
@freezed
class AnswerDto with _$AnswerDto {
  const AnswerDto._();

  const factory AnswerDto({
    required String id,
    required String userId,
    required String userName,
    required String content,
    required String createdAt,
  }) = _AnswerDto;

  /// JSON → DTO 변환 (API: answerId(int), userId(int), nickname, content, answeredAt)
  factory AnswerDto.fromJson(Map<String, dynamic> json) {
    return AnswerDto(
      id: json['answerId'].toString(), // int → String 변환
      userId: json['userId'].toString(), // int → String 변환
      userName: json['nickname'] as String,
      content: json['content'] as String,
      createdAt: json['answeredAt'] as String,
    );
  }

  /// DTO → Domain 변환
  Answer toDomain() {
    return Answer(
      id: id,
      userId: userId,
      userName: userName,
      content: content,
      createdAt: DateTime.parse(createdAt),
    );
  }
}
