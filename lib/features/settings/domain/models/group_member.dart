/// 그룹 멤버 모델
class GroupMember {
  final int? memberId;
  final String userId;
  final String nickname;
  final bool isAdmin;
  final DateTime? joinedAt;

  const GroupMember({
    this.memberId,
    required this.userId,
    required this.nickname,
    required this.isAdmin,
    this.joinedAt,
  });

  /// API 응답으로부터 GroupMember 생성
  factory GroupMember.fromJson(Map<String, dynamic> json) {
    return GroupMember(
      memberId: json['memberId'] as int?,
      userId: json['userId'].toString(),
      nickname: json['nickname'] as String,
      isAdmin: json['owner'] as bool? ?? false,
      joinedAt: null,
    );
  }
}
