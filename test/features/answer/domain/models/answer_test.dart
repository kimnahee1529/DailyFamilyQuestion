import 'package:flutter_test/flutter_test.dart';
import 'package:daily_family_question/features/answer/domain/models/answer.dart';

void main() {
  group('Answer 도메인 모델 테스트', () {
    group('isMyAnswer', () {
      test('userId가 currentUserId와 같으면 true를 반환', () {
        // Given
        final answer = Answer(
          id: '1',
          userId: '123',
          userName: '나',
          content: '내 답변입니다',
          createdAt: DateTime(2024, 2, 21, 10, 0),
        );

        // When
        final result = answer.isMyAnswer('123');

        // Then
        expect(result, true);
      });

      test('userId가 currentUserId와 다르면 false를 반환', () {
        // Given
        final answer = Answer(
          id: '1',
          userId: '123',
          userName: '다른 사람',
          content: '다른 사람의 답변입니다',
          createdAt: DateTime(2024, 2, 21, 10, 0),
        );

        // When
        final result = answer.isMyAnswer('456');

        // Then
        expect(result, false);
      });

      test('빈 문자열 userId도 정확히 비교', () {
        // Given
        final answer = Answer(
          id: '1',
          userId: '',
          userName: '게스트',
          content: '게스트 답변',
          createdAt: DateTime(2024, 2, 21, 10, 0),
        );

        // When
        final isMyAnswerTrue = answer.isMyAnswer('');
        final isMyAnswerFalse = answer.isMyAnswer('123');

        // Then
        expect(isMyAnswerTrue, true);
        expect(isMyAnswerFalse, false);
      });
    });

    group('Freezed 기능 테스트', () {
      test('copyWith으로 특정 필드만 변경 가능', () {
        // Given
        final answer = Answer(
          id: '1',
          userId: '123',
          userName: '원본 이름',
          content: '원본 내용',
          createdAt: DateTime(2024, 2, 21, 10, 0),
        );

        // When
        final updated = answer.copyWith(content: '수정된 내용');

        // Then
        expect(updated.id, '1');
        expect(updated.userId, '123');
        expect(updated.userName, '원본 이름');
        expect(updated.content, '수정된 내용'); // 변경됨
        expect(updated.createdAt, DateTime(2024, 2, 21, 10, 0));
      });

      test('equality 비교가 올바르게 동작', () {
        // Given
        final answer1 = Answer(
          id: '1',
          userId: '123',
          userName: '테스트',
          content: '내용',
          createdAt: DateTime(2024, 2, 21, 10, 0),
        );

        final answer2 = Answer(
          id: '1',
          userId: '123',
          userName: '테스트',
          content: '내용',
          createdAt: DateTime(2024, 2, 21, 10, 0),
        );

        final answer3 = Answer(
          id: '2', // 다른 ID
          userId: '123',
          userName: '테스트',
          content: '내용',
          createdAt: DateTime(2024, 2, 21, 10, 0),
        );

        // When & Then
        expect(answer1, answer2); // 같은 값이면 같음
        expect(answer1 == answer3, false); // 다른 값이면 다름
      });
    });
  });
}
