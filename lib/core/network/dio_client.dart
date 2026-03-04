import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/api_constants.dart';
import '../storage/local_storage.dart';
import '../../shared/providers/auth_provider.dart';

final dioClientProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // API 인터셉터 추가
  dio.interceptors.add(_ApiInterceptor(ref));

  // 로그 인터셉터 추가 (개발 모드에서만)
  dio.interceptors.add(
    LogInterceptor(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      logPrint: (obj) {
        // print 대신 debugPrint 사용
        debugPrint('[DIO] $obj');
      },
    ),
  );

  return dio;
});

class _ApiInterceptor extends Interceptor {
  final Ref ref;

  _ApiInterceptor(this.ref);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final localStorage = await ref.read(localStorageProvider.future);

      // accessToken이 있으면 Bearer 토큰으로 추가
      final accessToken = localStorage.getAccessToken();
      final uid = localStorage.getUid();
      final groupId = localStorage.getActiveGroupId();

      debugPrint(
        '🔑 [API 인터셉터] uid: $uid, groupId: $groupId, hasToken: ${accessToken != null}',
      );

      if (accessToken != null) {
        options.headers['Authorization'] = 'Bearer $accessToken';
      }

      // X-User-Id 헤더
      if (uid != null) {
        options.headers[ApiConstants.headerUserId] = uid;
      }

      // X-Group-Id 헤더
      if (groupId != null) {
        options.headers[ApiConstants.headerGroupId] = groupId;
      }

      handler.next(options);
    } catch (e) {
      debugPrint('❌ [API 인터셉터 에러] $e');
      handler.next(options);
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // 401 Unauthorized - uid 재발급 필요
    if (err.response?.statusCode == 401) {
      // AuthProvider를 invalidate하여 재인증 트리거
      // ref.invalidate(authProvider); // 나중에 구현
    }

    // 그룹 멤버가 아닌 경우 (강퇴됨) - 그룹 상태 초기화 후 라우터가 온보딩으로 리다이렉트
    final data = err.response?.data;
    final errorCode = (data is Map) ? data['errorCode']?.toString() : null;
    final serverMessage = (data is Map)
        ? (data['errorMessage'] ?? data['message'] ?? data['error'])?.toString()
        : null;

    // errorCode 우선 체크, 없으면 메시지로 fallback (하위 호환성)
    final isNotMemberError =
        errorCode == 'NOT_A_MEMBER' ||
        serverMessage?.contains('멤버가 아닙니다') == true ||
        serverMessage?.contains('NOT_GROUP_MEMBER') == true;

    if (isNotMemberError) {
      debugPrint('⚠️ [API] 그룹 멤버 아님 감지 → 그룹 상태 초기화');
      try {
        await ref.read(authProvider.notifier).clearGroup(kicked: true);
      } catch (e) {
        debugPrint('❌ [API] clearGroup 실패: $e');
      }
    }

    handler.next(err);
  }
}
