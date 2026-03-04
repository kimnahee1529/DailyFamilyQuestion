import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/answer_dto.dart';

/// 답변 원격 데이터 소스
class AnswerRemoteDatasource {
  final Dio _dio;

  AnswerRemoteDatasource(this._dio);

  /// 특정 날짜의 답변 목록 가져오기
  Future<List<AnswerDto>> getAnswers(String groupId, String date) async {
    try {
      final response = await _dio.get(ApiConstants.questionDetail(groupId, date));
      final List<dynamic> answerList = response.data['answers'] as List<dynamic>;
      return answerList
          .map((json) => AnswerDto.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// 답변 제출하기
  Future<void> submitAnswer({
    required String groupId,
    required String questionDate,
    required String questionId,
    required String content,
  }) async {
    try {
      await _dio.post(
        ApiConstants.submitAnswer(groupId, questionDate),
        data: {'questionId': int.parse(questionId), 'content': content},
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

/// 답변 원격 데이터 소스 Provider
final answerRemoteDatasourceProvider = Provider<AnswerRemoteDatasource>((ref) {
  final dio = ref.watch(dioClientProvider);
  return AnswerRemoteDatasource(dio);
});
