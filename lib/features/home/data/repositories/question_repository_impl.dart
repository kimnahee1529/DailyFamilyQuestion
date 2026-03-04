import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/question_repository.dart';
import '../../domain/models/question.dart';
import '../../domain/models/calendar_day.dart';
import '../datasources/question_remote_datasource.dart';
import '../../../../shared/models/result.dart';

/// 질문 Repository 구현체
class QuestionRepositoryImpl implements QuestionRepository {
  final QuestionRemoteDatasource _remoteDatasource;

  QuestionRepositoryImpl(this._remoteDatasource);

  @override
  Future<Result<Question>> getTodayQuestion(String groupId) async {
    try {
      final dto = await _remoteDatasource.getTodayQuestion(groupId);
      return Success(dto.toDomain());
    } catch (e) {
      return Failure('오늘의 질문을 가져오는데 실패했습니다: $e');
    }
  }

  @override
  Future<Result<List<CalendarDay>>> getMonthlyCalendar({
    required String groupId,
    required int year,
    required int month,
  }) async {
    try {
      final dtos = await _remoteDatasource.getMonthlyCalendar(
        groupId: groupId,
        year: year,
        month: month,
      );
      final days = dtos.map((dto) => dto.toDomain()).toList();
      return Success(days);
    } catch (e) {
      return Failure('캘린더 데이터를 가져오는데 실패했습니다: $e');
    }
  }
  @override
  Future<Result<Question>> getQuestionById(String questionId) async {
    try {
      final dto = await _remoteDatasource.getQuestionByDate('', questionId);
      return Success(dto.toDomain());
    } catch (e) {
      return Failure('질문을 가져오는데 실패했습니다: $e');
    }
  }

  @override
  Future<Result<Question>> getQuestionByDate(String groupId, String date) async {
    try {
      final dto = await _remoteDatasource.getQuestionByDate(groupId, date);
      return Success(dto.toDomain());
    } catch (e) {
      return Failure('질문을 가져오는데 실패했습니다: $e');
    }
  }
}

/// 질문 Repository Provider
final questionRepositoryProvider = Provider<QuestionRepository>((ref) {
  final datasource = ref.watch(questionRemoteDatasourceProvider);
  return QuestionRepositoryImpl(datasource);
});
