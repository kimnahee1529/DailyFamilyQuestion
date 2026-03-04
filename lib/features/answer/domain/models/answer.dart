import 'package:freezed_annotation/freezed_annotation.dart';

part 'answer.freezed.dart';

/// 답변 도메인 모델
@freezed
class Answer with _$Answer {
  const Answer._();

  const factory Answer({
    required String id,
    required String userId,
    required String userName,
    required String content,
    required DateTime createdAt,
  }) = _Answer;

  /// 현재 사용자의 답변인지 확인
  bool isMyAnswer(String currentUserId) {
    return userId == currentUserId;
  }
}
