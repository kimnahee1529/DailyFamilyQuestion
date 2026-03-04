import 'app_secrets.dart';

class ApiConstants {
  ApiConstants._();

  static const String baseUrl = AppSecrets.baseUrl;

  // Auth
  static const String basicAuthToken = AppSecrets.basicAuthToken;

  // Endpoints
  static const String registerUser = '/users/register';
  static const String createGroup = '/groups';
  static const String checkGroupCode = '/groups/check';
  static const String joinGroup = '/groups/join';
  static String todayQuestion(String groupId) => '/groups/$groupId/questions/today';
  static const String calendar = '/questions/calendar';
  static String questionAnswers(String questionId) => '/answers/$questionId';
  static String submitAnswer(String groupId, String questionDate) =>
      '/groups/$groupId/questions/$questionDate/answers';
  static const String updateNickname = '/users/nickname';
  static const String updateNotificationTime = '/users/notification-time';
  static String monthlyQuestions(String groupId) => '/groups/$groupId/questions';
  static String groupSettings(String groupId) => '/groups/$groupId/settings';
  static String updateGroupName(String groupId) => '/groups/$groupId/name';
  static String updateMemberNickname(String groupId) =>
      '/groups/$groupId/members/me/nickname';
  static String groupMembers(String groupId) => '/groups/$groupId/members';
  static String regenerateGroupCode(String groupId) => '/groups/$groupId/group-code/regenerate';
  static const String myGroups = '/groups/me';
  static String questionDetail(String groupId, String date) => '/groups/$groupId/questions/$date';

  // Headers
  static const String headerUserId = 'X-User-Id';
  static const String headerGroupId = 'X-Group-Id';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
