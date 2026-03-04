import 'package:flutter_test/flutter_test.dart';
import 'package:daily_family_question/features/answer/data/models/answer_dto.dart';

void main() {
  group('AnswerDto 테스트', () {
    group('fromJson', () {
      test('int 타입의 answerId를 String으로 변환', () {
        // Given
        final json = {
          'answerId': 123, // int
          'userId': 456,
          'nickname': '테스트유저',
          'content': '테스트 답변입니다',
          'answeredAt': '2024-02-21T10:00:00',
        };

        // When
        final dto = AnswerDto.fromJson(json);

        // Then
        expect(dto.id, '123');
        expect(dto.id, isA<String>());
      });

      test('int 타입의 userId를 String으로 변환', () {
        // Given
        final json = {
          'answerId': 123,
          'userId': 456, // int
          'nickname': '테스트유저',
          'content': '테스트 답변입니다',
          'answeredAt': '2024-02-21T10:00:00',
        };

        // When
        final dto = AnswerDto.fromJson(json);

        // Then
        expect(dto.userId, '456');
        expect(dto.userId, isA<String>());
      });

      test('모든 필드가 올바르게 매핑됨', () {
        // Given
        final json = {
          'answerId': 123,
          'userId': 456,
          'nickname': '테스트유저',
          'content': '테스트 답변입니다',
          'answeredAt': '2024-02-21T10:00:00',
        };

        // When
        final dto = AnswerDto.fromJson(json);

        // Then
        expect(dto.id, '123');
        expect(dto.userId, '456');
        expect(dto.userName, '테스트유저');
        expect(dto.content, '테스트 답변입니다');
        expect(dto.createdAt, '2024-02-21T10:00:00');
      });
    });

    group('toDomain', () {
      test('DateTime을 올바르게 파싱', () {
        // Given
        final dto = AnswerDto(
          id: '1',
          userId: '1',
          userName: '테스트유저',
          content: '테스트 답변',
          createdAt: '2024-02-21T10:30:45',
        );

        // When
        final answer = dto.toDomain();

        // Then
        expect(answer.createdAt, isA<DateTime>());
        expect(answer.createdAt.year, 2024);
        expect(answer.createdAt.month, 2);
        expect(answer.createdAt.day, 21);
        expect(answer.createdAt.hour, 10);
        expect(answer.createdAt.minute, 30);
      });

      test('모든 필드가 Domain 모델로 올바르게 변환됨', () {
        // Given
        final dto = AnswerDto(
          id: '123',
          userId: '456',
          userName: '테스트유저',
          content: '테스트 답변입니다',
          createdAt: '2024-02-21T10:00:00',
        );

        // When
        final answer = dto.toDomain();

        // Then
        expect(answer.id, '123');
        expect(answer.userId, '456');
        expect(answer.userName, '테스트유저');
        expect(answer.content, '테스트 답변입니다');
        expect(answer.createdAt, isA<DateTime>());
      });
    });
  });
}
