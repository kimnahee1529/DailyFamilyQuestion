import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/analytics_service.dart';
import '../../../shared/providers/auth_provider.dart';
import '../domain/models/group_info.dart';
import '../data/datasources/group_remote_datasource.dart';
import 'providers/group_management_provider.dart';
import 'providers/settings_provider.dart';
import 'widgets/group_select_bottom_sheet.dart';
import 'widgets/time_picker_bottom_sheet.dart';

/// 설정 화면
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isLoadingGroupSettings = false;
  String _appVersion = '';
  final _analytics = AnalyticsService();

  @override
  void initState() {
    super.initState();

    // GA4: 화면 조회
    _analytics.logScreenView(screenName: 'settings');

    // 설정 화면 진입 시마다 그룹 설정 조회 (최신 값 반영)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchGroupSettings();
    });
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() => _appVersion = info.version);
    }
  }

  Future<void> _fetchGroupSettings() async {
    if (_isLoadingGroupSettings) return;

    setState(() => _isLoadingGroupSettings = true);

    try {
      await ref.read(settingsProvider.notifier).fetchAndSaveGroupSettings();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('그룹 설정 조회 실패: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingGroupSettings = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final settings = ref.watch(settingsProvider);
    final groupId = authState.groupId ?? '없음';
    final groupName = authState.groupName ?? '우리 가족';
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
        title: const Text('설정'),
        backgroundColor: AppColors.background,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 4),

          // 프로필 섹션
          _buildSectionHeader('프로필'),
          _buildSettingTile(
            iconAsset: 'assets/icon/ic_profile.png',
            title: '닉네임',
            subtitle: settings.nickname,
            iconSize: 21,
            trailing: Image.asset(
              'assets/icon/ic_pencil.png',
              width: 20,
              height: 20,
              color: AppColors.disabled,
              colorBlendMode: BlendMode.srcIn,
            ),
            onTap: () => _showNicknameDialog(context, ref, settings.nickname),
          ),

          const SizedBox(height: 16),

          // 알림 섹션
          _buildSectionHeader('알림'),
          _buildSettingTile(
            iconAsset: 'assets/icon/ic_alarm.png',
            title: '알림 받기',
            subtitle: settings.notificationEnabled ? '켜짐' : '꺼짐',
            trailing: Switch(
              value: settings.notificationEnabled,
              activeThumbColor: AppColors.primary,
              onChanged: (value) {
                ref.read(settingsProvider.notifier).toggleNotification(value);
                // GA4: 알림 설정 변경
                _analytics.logToggleNotification(enabled: value);
              },
            ),
          ),

          // 답변 마감 시간 (모두 확인 가능, 그룹장만 변경 가능)
          _buildSettingTile(
            iconAsset: 'assets/icon/ic_clock.png',
            title: '답변 마감 시간',
            subtitle: settings.deadlineTime.format(context),
            iconSize: 22,
            onTap: isAdmin
                ? () => _showDeadlineTimePicker(
                    context,
                    ref,
                    settings.deadlineTime,
                  )
                : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Text(
              isAdmin
                  ? '마감 시간이 되기 전 미답변 구성원에게 알림이 전송됩니다.'
                  : '마감 시간은 관리자만 변경할 수 있습니다.',
              style: TextStyle(fontSize: 12, color: AppColors.subText),
            ),
          ),

          const SizedBox(height: 16),

          // 그룹 정보 섹션
          _buildSectionHeader('그룹 정보'),
          _buildSettingTile(
            iconAsset: 'assets/icon/ic_home.png',
            title: '그룹 이름',
            subtitle: groupName,
            trailing: Image.asset(
              'assets/icon/ic_pencil.png',
              width: 20,
              height: 20,
              color: AppColors.disabled,
              colorBlendMode: BlendMode.srcIn,
            ),
            onTap: () => _showGroupNameDialog(context, ref, groupName),
          ),
          _buildSettingTile(
            iconAsset: 'assets/icon/ic_share.png',
            title: '그룹 코드',
            iconSize: 22,
            subtitle: groupCode,
            trailing: Icon(Icons.copy, size: 20, color: AppColors.disabled),
            onTap: () =>
                _copyToClipboard(context, groupCode, message: '그룹 코드가 복사되었습니다'),
          ),
          _buildSettingTile(
            iconAsset: 'assets/icon/ic_manage.png',
            title: '그룹 관리',
            subtitle: isAdmin ? '구성원 관리, 그룹 코드 재생성' : '구성원 확인',
            onTap: () async {
              await context.push('/settings/group-management');
              // 그룹 관리에서 돌아올 때 최신 그룹 설정 다시 조회
              if (mounted) _fetchGroupSettings();
            },
          ),

          // const SizedBox(height: 16),

          // // 그룹 선택 섹션
          // _buildSectionHeader('그룹 선택'),
          _buildSettingTile(
            iconAsset: 'assets/icon/ic_change.png',
            title: '다른 그룹 선택하기',
            iconSize: 21,
            subtitle: groupName,
            onTap: () => _showGroupSelectBottomSheet(context, ref, groupId),
          ),

          const SizedBox(height: 16),

          // 기타 섹션
          _buildSectionHeader('기타'),
          _buildSettingTile(
            iconAsset: 'assets/icon/ic_info2.png',
            title: '개인정보처리방침',
            iconSize: 20,
            onTap: () => context.push('/settings/privacy-policy'),
          ),
          _buildSettingTile(
            iconAsset: 'assets/icon/ic_info2.png',
            title: '버전 정보',
            iconSize: 20,
            trailing: Text(
              _appVersion,
              style: TextStyle(color: AppColors.subText, fontSize: 14),
            ),
          ),
          _buildSettingTile(
            iconAsset: 'assets/icon/ic_out2.png',
            title: '그룹 나가기',
            iconSize: 24,
            titleColor: AppColors.error,
            iconColor: AppColors.primary,
            onTap: () => _showWithdrawDialog(context, ref),
          ),
          _buildSettingTile(
            iconAsset: 'assets/icon/ic_trashcan.png',
            title: '탈퇴하기',
            iconSize: 22,
            titleColor: AppColors.error,
            iconColor: AppColors.primary,
            onTap: () => _showDeleteAccountDialog(context, ref),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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

  Widget _buildSettingTile({
    required String iconAsset,
    required String title,
    String? subtitle,
    Color? titleColor,
    Color? iconColor,
    Widget? trailing,
    VoidCallback? onTap,
    double iconSize = 24,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Image.asset(
          iconAsset,
          width: iconSize,
          height: iconSize,
          color: iconColor ?? titleColor ?? AppColors.primary,
          colorBlendMode: BlendMode.srcIn,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: titleColor ?? AppColors.text,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: TextStyle(fontSize: 14, color: AppColors.subText),
              )
            : null,
        trailing:
            trailing ??
            (onTap != null
                ? Icon(Icons.chevron_right, color: AppColors.disabled)
                : null),
        onTap: onTap,
      ),
    );
  }

  void _copyToClipboard(
    BuildContext context,
    String text, {
    String message = '복사되었습니다',
  }) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showGroupNameDialog(
    BuildContext context,
    WidgetRef ref,
    String currentName,
  ) {
    final controller = TextEditingController(text: currentName);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('그룹 이름 변경'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: '새 그룹 이름을 입력하세요',
            border: OutlineInputBorder(),
          ),
          maxLength: 20,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isEmpty) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('그룹 이름을 입력해주세요')));
                return;
              }

              try {
                final groupId = ref.read(authProvider).groupId;
                if (groupId == null) throw Exception('그룹 ID가 없습니다');
                final datasource = ref.read(groupRemoteDatasourceProvider);
                await datasource.updateGroupName(groupId, newName);
                await ref.read(authProvider.notifier).setGroupName(newName);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('그룹 이름이 변경되었습니다'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('그룹 이름 변경 실패: $e')));
                }
              }
            },
            child: const Text('변경'),
          ),
        ],
      ),
    );
  }

  void _showNicknameDialog(
    BuildContext context,
    WidgetRef ref,
    String currentNickname,
  ) {
    final controller = TextEditingController(text: currentNickname);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('닉네임 변경'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: '새 닉네임을 입력하세요',
            border: OutlineInputBorder(),
          ),
          maxLength: 10,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              final newNickname = controller.text.trim();
              if (newNickname.isEmpty) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('닉네임을 입력해주세요')));
                return;
              }

              try {
                await ref
                    .read(settingsProvider.notifier)
                    .updateNickname(newNickname);

                // GA4: 닉네임 변경
                _analytics.logUpdateNickname();

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('닉네임이 변경되었습니다'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('닉네임 변경 실패: $e')));
                }
              }
            },
            child: const Text('변경'),
          ),
        ],
      ),
    );
  }

  void _showDeadlineTimePicker(
    BuildContext context,
    WidgetRef ref,
    TimeOfDay currentTime,
  ) async {
    final TimeOfDay? picked = await showModalBottomSheet<TimeOfDay>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TimePickerBottomSheet(initialTime: currentTime),
    );

    if (picked != null && context.mounted) {
      // 오늘 질문의 마감 해제 여부 확인
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      final currentDeadline = DateTime(
        today.year,
        today.month,
        today.day,
        currentTime.hour,
        currentTime.minute,
      );

      final newDeadline = DateTime(
        today.year,
        today.month,
        today.day,
        picked.hour,
        picked.minute,
      );

      // 현재 시간이 현재 마감을 넘었고, 새 마감은 안 넘은 경우 (마감 해제)
      final bool willUnlockToday =
          now.isAfter(currentDeadline) && now.isBefore(newDeadline);

      if (willUnlockToday && context.mounted) {
        // 확인 다이얼로그 표시
        final bool? confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('답변 마감 시간 변경'),
            content: Text(
              '오늘 질문은 이미 마감되었습니다.\n'
              '(${currentTime.format(context)} → ${picked.format(context)})\n\n'
              '마감 시간을 변경하면 오늘 질문도\n'
              '다시 답변할 수 있게 됩니다.\n\n'
              '계속하시겠습니까?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('취소'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('변경하기'),
              ),
            ],
          ),
        );

        if (confirmed != true) {
          return; // 사용자가 취소함
        }
      }

      // 시간 변경 진행
      if (context.mounted) {
        try {
          await ref.read(settingsProvider.notifier).updateDeadlineTime(picked);

          // GA4: 마감 시간 변경
          _analytics.logUpdateDeadlineTime(
            newTime: picked.format(context),
          );

          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('답변 마감 시간이 ${picked.format(context)}로 설정되었습니다.'),
                duration: const Duration(seconds: 2),
              ),
            );
          }
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('마감 시간 설정 실패: $e')));
          }
        }
      }
    }
  }

  void _showGroupSelectBottomSheet(
    BuildContext context,
    WidgetRef ref,
    String currentGroupId,
  ) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          GroupSelectBottomSheet(currentGroupId: currentGroupId),
    );

    if (result == null || !context.mounted) return;

    if (result == 'add_group') {
      // 새로운 그룹 참여/그룹 만들기 → 온보딩으로 이동
      if (context.mounted) {
        context.push('/onboarding?addGroup=true');
      }
    } else if (result is GroupInfo) {
      // 다른 그룹으로 전환
      await ref.read(authProvider.notifier).setGroupId(result.groupId);
      await ref.read(authProvider.notifier).setGroupName(result.groupName);

      // GA4: 그룹 전환
      _analytics.logGroupSwitch(groupId: result.groupId);

      if (context.mounted) {
        context.go('/home');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('\'${result.groupName}\' 그룹으로 전환했습니다')),
        );
      }
    }
  }

  void _showDeleteAccountDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('탈퇴하기'),
        content: const Text('탈퇴하면 모든 그룹에서 나가게 됩니다.\n정말 탈퇴하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (context.mounted) {
                context.go('/onboarding');
              }
            },
            child: Text('탈퇴', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  void _showWithdrawDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('그룹 나가기'),
        content: const Text('그룹을 나가면 작성한 답변은 유지되며,\n다른 그룹이 있으면 자동으로 전환됩니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              try {
                final groupId = ref.read(authProvider).groupId;
                if (groupId != null) {
                  final datasource = ref.read(groupRemoteDatasourceProvider);
                  await datasource.leaveGroup(groupId);

                  final remainingGroups = await datasource.getMyGroups();

                  if (context.mounted) {
                    Navigator.pop(context);
                  }

                  if (remainingGroups.isNotEmpty) {
                    final nextGroup = remainingGroups.first;
                    await ref
                        .read(authProvider.notifier)
                        .setGroupId(nextGroup.groupId);
                    await ref
                        .read(authProvider.notifier)
                        .setGroupName(nextGroup.groupName);
                    if (context.mounted) {
                      context.go('/home');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("'${nextGroup.groupName}' 그룹으로 이동했습니다"),
                        ),
                      );
                    }
                  } else {
                    await ref.read(authProvider.notifier).clearGroup();
                  }
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('그룹 나가기 실패: $e')));
                }
              }
            },
            child: Text('나가기', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
