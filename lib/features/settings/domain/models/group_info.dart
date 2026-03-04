/// 그룹 정보 모델 (그룹 선택용)
class GroupInfo {
  final String groupId;
  final String groupName;
  final int memberCount;

  const GroupInfo({
    required this.groupId,
    required this.groupName,
    required this.memberCount,
  });

  /// API 응답으로부터 GroupInfo 생성
  factory GroupInfo.fromJson(Map<String, dynamic> json) {
    return GroupInfo(
      groupId: json['groupId'].toString(),
      groupName: (json['name'] ?? json['groupName']) as String,
      memberCount: (json['memberCount'] as int?) ?? 0,
    );
  }
}
