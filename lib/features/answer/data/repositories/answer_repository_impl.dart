import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/answer_repository.dart';
import '../../domain/models/answer.dart';
import '../datasources/answer_remote_datasource.dart';
import '../../../../shared/models/result.dart';

/// 답변 Repository 구현체
class AnswerRepositoryImpl implements AnswerRepository {
  final AnswerRemoteDatasource _remoteDatasource;

  AnswerRepositoryImpl(this._remoteDatasource);

  @override
  Future<Result<List<Answer>>> getAnswers(String groupId, String date) async {
    try {
      final dtos = await _remoteDatasource.getAnswers(groupId, date);
      final answers = dtos.map((dto) => dto.toDomain()).toList();
      return Success(answers);
    } catch (e) {
      return Failure('답변을 가져오는데 실패했습니다: $e');
    }
  }

  @override
  Future<Result<void>> submitAnswer({
    required String groupId,
    required String questionDate,
    required String questionId,
    required String content,
  }) async {
    try {
      await _remoteDatasource.submitAnswer(
        groupId: groupId,
        questionDate: questionDate,
        questionId: questionId,
        content: content,
      );
      return const Success(null);
    } catch (e) {
      return Failure('답변 제출에 실패했습니다: $e');
    }
  }
}

/// 답변 Repository Provider
final answerRepositoryProvider = Provider<AnswerRepository>((ref) {
  final datasource = ref.watch(answerRemoteDatasourceProvider);
  return AnswerRepositoryImpl(datasource);
});
