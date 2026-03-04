import 'package:flutter_test/flutter_test.dart';
import 'package:daily_family_question/features/home/domain/models/question.dart';

void main() {
  group('Question 도메인 모델 테스트', () {
    test('isAllAnswered는 totalAnswers가 requiredAnswers 이상이면 true를 반환', () {
      // Given
      final question = Question(
        id: '1',
        content: '테스트 질문',
        date: DateTime(2024, 2, 21),
        isAnswered: true,
        totalAnswers: 3,
        requiredAnswers: 3,
      );

      // When & Then
      expect(question.isAllAnswered, true);
    });

    test('isAllAnswered는 totalAnswers가 requiredAnswers 미만이면 false를 반환', () {
      // Given
      final question = Question(
        id: '1',
        content: '테스트 질문',
        date: DateTime(2024, 2, 21),
        isAnswered: true,
        totalAnswers: 2,
        requiredAnswers: 3,
      );

      // When & Then
      expect(question.isAllAnswered, false);
    });

    test('isAllAnswered는 isUnlocked가 true면 totalAnswers와 무관하게 true를 반환', () {
      // Given
      final question = Question(
        id: '1',
        content: '테스트 질문',
        date: DateTime(2024, 2, 21),
        isAnswered: true,
        totalAnswers: 1,
        requiredAnswers: 5,
        isUnlocked: true,
      );

      // When & Then
      expect(question.isAllAnswered, true);
    });

    group('경계값 테스트', () {
      test('totalAnswers와 requiredAnswers가 모두 0일 때 true를 반환', () {
        // Given
        final question = Question(
          id: '1',
          content: '테스트 질문',
          date: DateTime(2024, 2, 21),
          isAnswered: true,
          totalAnswers: 0,
          requiredAnswers: 0,
        );

        // When & Then
        expect(question.isAllAnswered, true);
      });

      test('totalAnswers가 0이고 requiredAnswers가 1일 때 false를 반환', () {
        // Given
        final question = Question(
          id: '1',
          content: '테스트 질문',
          date: DateTime(2024, 2, 21),
          isAnswered: false,
          totalAnswers: 0,
          requiredAnswers: 1,
        );

        // When & Then
        expect(question.isAllAnswered, false);
      });

      test('totalAnswers가 requiredAnswers보다 정확히 1 작을 때 false를 반환', () {
        // Given
        final question = Question(
          id: '1',
          content: '테스트 질문',
          date: DateTime(2024, 2, 21),
          isAnswered: true,
          totalAnswers: 4,
          requiredAnswers: 5,
        );

        // When & Then
        expect(question.isAllAnswered, false);
      });

      test('totalAnswers가 requiredAnswers보다 정확히 1 많을 때 true를 반환', () {
        // Given
        final question = Question(
          id: '1',
          content: '테스트 질문',
          date: DateTime(2024, 2, 21),
          isAnswered: true,
          totalAnswers: 6,
          requiredAnswers: 5,
        );

        // When & Then
        expect(question.isAllAnswered, true);
      });

      test('매우 큰 숫자에서도 정상 동작 (totalAnswers >= requiredAnswers)', () {
        // Given
        final question = Question(
          id: '1',
          content: '테스트 질문',
          date: DateTime(2024, 2, 21),
          isAnswered: true,
          totalAnswers: 999999,
          requiredAnswers: 999999,
        );

        // When & Then
        expect(question.isAllAnswered, true);
      });
    });

    group('예외 상황 테스트', () {
      test('totalAnswers가 0이고 isUnlocked가 false일 때 requiredAnswers에 따라 결정', () {
        // Given - requiredAnswers도 0인 경우
        final question1 = Question(
          id: '1',
          content: '테스트 질문',
          date: DateTime(2024, 2, 21),
          isAnswered: false,
          totalAnswers: 0,
          requiredAnswers: 0,
          isUnlocked: false,
        );

        // Given - requiredAnswers가 0보다 큰 경우
        final question2 = Question(
          id: '2',
          content: '테스트 질문',
          date: DateTime(2024, 2, 21),
          isAnswered: false,
          totalAnswers: 0,
          requiredAnswers: 3,
          isUnlocked: false,
        );

        // When & Then
        expect(question1.isAllAnswered, true); // 0 >= 0
        expect(question2.isAllAnswered, false); // 0 < 3
      });

      test('isUnlocked가 true면 totalAnswers가 0이어도 true를 반환', () {
        // Given
        final question = Question(
          id: '1',
          content: '테스트 질문',
          date: DateTime(2024, 2, 21),
          isAnswered: true,
          totalAnswers: 0,
          requiredAnswers: 100,
          isUnlocked: true,
        );

        // When & Then
        expect(question.isAllAnswered, true);
      });
    });

    // progressRate는 현재 UI에서 사용하지 않아 주석 처리
    // test('progressRate는 정확한 진행률을 반환 (50%)', () {
    //   // Given
    //   final question = Question(
    //     id: '1',
    //     content: '테스트 질문',
    //     date: DateTime(2024, 2, 21),
    //     isAnswered: true,
    //     totalAnswers: 2,
    //     requiredAnswers: 4,
    //   );
    //
    //   // When & Then
    //   expect(question.progressRate, 0.5);
    // });
    //
    // test('progressRate는 정확한 진행률을 반환 (100%)', () {
    //   // Given
    //   final question = Question(
    //     id: '1',
    //     content: '테스트 질문',
    //     date: DateTime(2024, 2, 21),
    //     isAnswered: true,
    //     totalAnswers: 3,
    //     requiredAnswers: 3,
    //   );
    //
    //   // When & Then
    //   expect(question.progressRate, 1.0);
    // });
    //
    // test('progressRate는 0.0 ~ 1.0 사이로 제한됨 (clamp)', () {
    //   // Given - totalAnswers가 requiredAnswers보다 많은 경우
    //   final question = Question(
    //     id: '1',
    //     content: '테스트 질문',
    //     date: DateTime(2024, 2, 21),
    //     isAnswered: true,
    //     totalAnswers: 5,
    //     requiredAnswers: 3,
    //   );
    //
    //   // When & Then
    //   expect(question.progressRate, 1.0);
    //   expect(question.progressRate <= 1.0, true);
    // });
    //
    // test('progressRate는 requiredAnswers가 0이면 0.0을 반환', () {
    //   // Given
    //   final question = Question(
    //     id: '1',
    //     content: '테스트 질문',
    //     date: DateTime(2024, 2, 21),
    //     isAnswered: true,
    //     totalAnswers: 0,
    //     requiredAnswers: 0,
    //   );
    //
    //   // When & Then
    //   expect(question.progressRate, 0.0);
    // });
  });
}
