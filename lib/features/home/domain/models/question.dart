import 'package:freezed_annotation/freezed_annotation.dart';

part 'question.freezed.dart';

/// 질문 도메인 모델
@freezed
class Question with _$Question {
  const Question._();

  const factory Question({
    required String id,
    required String content,
    required DateTime date,
    required bool isAnswered, // 내가 답변했는지
    required int totalAnswers, // 현재 답변 수
    required int requiredAnswers, // 필요한 답변 수 (가족 구성원 수)
    @Default(false) bool isUnlocked, // 한번 전원 답변 완료 후 영구 공개 여부
  }) = _Question;

  /// 모두 답변했는지 여부 (한번 공개되면 새 멤버 합류해도 유지)
  bool get isAllAnswered => isUnlocked || totalAnswers >= requiredAnswers;

  /// 답변 진행률 (0.0 ~ 1.0)
  double get progressRate => requiredAnswers > 0
      ? (totalAnswers / requiredAnswers).clamp(0.0, 1.0)
      : 0.0;
}
