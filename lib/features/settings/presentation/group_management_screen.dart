import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/providers/auth_provider.dart';
import '../domain/models/group_member.dart';
import 'providers/group_management_provider.dart';
import 'providers/settings_provider.dart';

/// 그룹 관리 화면
class GroupManagementScreen extends ConsumerStatefulWidget {
  const GroupManagementScreen({super.key});

  @override
  ConsumerState<GroupManagementScreen> createState() =>
      _GroupManagementScreenState();
}

class _GroupManagementScreenState extends ConsumerState<GroupManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // 최신 멤버 목록 조회
      ref.invalidate(groupMembersProvider);
      // 그룹 코드가 없을 때만 서버에서 조회
      if (ref.read(authProvider).groupCode == null) {
        ref.read(settingsProvider.notifier).fetchAndSaveGroupSettings();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(groupMembersProvider);
    final authState = ref.watch(authProvider);
    final currentUserId = authState.uid ?? '';
    final groupCode = authState.groupCode ?? '없음';

    // 관리자 여부 확인 (localStorage 캐시값 우선, 멤버 목록 로드 후 정확한 값으로 업데이트)
    final isAdmin = ref.watch(isCurrentUserAdminProvider);

    // 멤버 목록 로드 완료 시 isOwner를 localStorage에 저장
    ref.listen(groupMembersProvider, (_, next) {
      next.whenData((members) {
        final isOwner = members.any(
          (m) => m.userId == currentUserId && m.isAdmin,
        );
        ref.read(authProvider.notifier).setIsOwner(isOwner);
      });
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('그룹 관리'),
        backgroundColor: AppColors.background,
      ),
      body: membersAsync.when(
        data: (members) {
          return ListView(
            children: [
              const SizedBox(height: 16),

              // 구성원 섹션 (관리자 먼저)
              _buildSectionHeader('구성원 (${members.length}명)'),
              const SizedBox(height: 8),
              ...([...members]..sort((a, b) {
                    // 1순위: 관리자
                    if (a.isAdmin && !b.isAdmin) return -1;
                    if (!a.isAdmin && b.isAdmin) return 1;
                    // 2순위: 나
                    final aIsMe = a.userId == currentUserId;
                    final bIsMe = b.userId == currentUserId;
                    if (aIsMe && !bIsMe) return -1;
                    if (!aIsMe && bIsMe) return 1;
                    return 0;
                  }))
                  .map(
                    (member) => _buildMemberTile(
                      member,
                      isMe: member.userId == currentUserId,
                      isAdmin: isAdmin,
                    ),
                  ),

              const SizedBox(height: 32),

              // 그룹 코드 (관리자만 표시)
              if (isAdmin) ...[
                _buildSectionHeader('그룹 코드'),
                const SizedBox(height: 8),
                _buildGroupCodeSection(groupCode, isAdmin: isAdmin),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('불러오기 실패: $e'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(groupMembersProvider),
                child: const Text('다시 시도'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: AppColors.subText,
        ),
      ),
    );
  }

  Widget _buildMemberTile(
    GroupMember member, {
    required bool isMe,
    required bool isAdmin,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isMe
              ? AppColors.primary.withValues(alpha: 0.15)
              : AppColors.subText.withValues(alpha: 0.1),
          child: Text(
            member.nickname.isNotEmpty ? member.nickname[0] : '?',
            style: TextStyle(
              color: isMe ? AppColors.primary : AppColors.subText,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Row(
          children: [
            Text(
              member.nickname,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.text,
              ),
            ),
            if (isMe) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '나',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
            if (member.isAdmin) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '관리자',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        trailing: (isAdmin && !isMe)
            ? IconButton(
                icon: Icon(
                  Icons.remove_circle_outline,
                  color: AppColors.error.withValues(alpha: 0.7),
                  size: 22,
                ),
                onPressed: () => _showRemoveDialog(member),
              )
            : null,
      ),
    );
  }

  Widget _buildGroupCodeSection(String currentCode, {required bool isAdmin}) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '현재 그룹 코드',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.subText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        currentCode,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.text,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.copy, size: 20, color: AppColors.disabled),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: currentCode));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('그룹 코드가 복사되었습니다'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ],
            ),
            if (isAdmin) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showRegenerateDialog(),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('그룹 코드 재생성'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: BorderSide(
                      color: AppColors.primary.withValues(alpha: 0.3),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '코드를 재생성하면 기존 코드로는 참여할 수 없습니다.',
                style: TextStyle(fontSize: 12, color: AppColors.subText),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showRemoveDialog(GroupMember member) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('멤버 내보내기'),
        content: Text("'${member.nickname}'님을 그룹에서 내보내시겠습니까?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await ref
                  .read(groupManagementProvider.notifier)
                  .removeMember(member.userId);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? "'${member.nickname}'님이 내보내졌습니다"
                          : '내보내기에 실패했습니다',
                    ),
                  ),
                );
              }
            },
            child: Text('내보내기', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  void _showRegenerateDialog() {
    // dialog builder 안에서 context가 덮어씌워지므로 미리 캡처
    final screenContext = context;
    showDialog(
      context: screenContext,
      builder: (dialogContext) => AlertDialog(
        title: const Text('그룹 코드 재생성'),
        content: const Text('기존 그룹 코드는 더 이상 사용할 수 없게 됩니다.\n새 코드를 생성하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              final newCode = await ref
                  .read(groupManagementProvider.notifier)
                  .regenerateGroupCode();
              if (newCode != null && screenContext.mounted) {
                await ref.read(authProvider.notifier).setGroupCode(newCode);
                if (screenContext.mounted) {
                  ScaffoldMessenger.of(
                    screenContext,
                  ).showSnackBar(SnackBar(content: Text('새 초대 코드: $newCode')));
                }
              }
            },
            child: Text('재생성', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}
