import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/group_info.dart';
import '../providers/group_management_provider.dart';

/// 그룹 선택 바텀시트
class GroupSelectBottomSheet extends ConsumerStatefulWidget {
  final String currentGroupId;

  const GroupSelectBottomSheet({required this.currentGroupId, super.key});

  @override
  ConsumerState<GroupSelectBottomSheet> createState() =>
      _GroupSelectBottomSheetState();
}

class _GroupSelectBottomSheetState
    extends ConsumerState<GroupSelectBottomSheet> {
  String get currentGroupId => widget.currentGroupId;

  @override
  void initState() {
    super.initState();
    // 열릴 때마다 최신 데이터 fetch
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(myGroupsProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final groupsAsync = ref.watch(myGroupsProvider);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 드래그 핸들
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 20),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.disabled,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // 제목
            const Text(
              '그룹 선택',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              '활동할 그룹을 선택하세요',
              style: TextStyle(fontSize: 14, color: AppColors.subText),
            ),

            const SizedBox(height: 20),

            // 그룹 목록
            groupsAsync.when(
              data: (groups) => _buildGroupList(context, groups),
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '그룹 목록을 불러오지 못했습니다',
                      style: TextStyle(color: AppColors.error),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$error',
                      style: TextStyle(fontSize: 12, color: AppColors.subText),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => ref.invalidate(myGroupsProvider),
                      child: const Text('다시 시도'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 새로운 그룹 참여/그룹 만들기
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context, 'add_group');
                },
                icon: const Icon(Icons.add, size: 20),
                label: const Text('새로운 그룹 참여/그룹 만들기'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.3),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  minimumSize: const Size(double.infinity, 0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupList(BuildContext context, List<GroupInfo> groups) {
    final sorted = [...groups]
      ..sort(
        (a, b) => a.groupId == currentGroupId
            ? -1
            : b.groupId == currentGroupId
            ? 1
            : 0,
      );
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: sorted.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final group = sorted[index];
        final isCurrentGroup = group.groupId == currentGroupId;

        return GestureDetector(
          onTap: () {
            if (!isCurrentGroup) {
              Navigator.pop(context, group);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isCurrentGroup
                  ? AppColors.primary.withValues(alpha: 0.08)
                  : AppColors.background,
              borderRadius: BorderRadius.circular(14),
              border: isCurrentGroup
                  ? Border.all(color: AppColors.primary.withValues(alpha: 0.3))
                  : null,
            ),
            child: Row(
              children: [
                // 그룹 아이콘
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isCurrentGroup
                        ? AppColors.primary.withValues(alpha: 0.15)
                        : AppColors.disabled.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Image.asset(
                    'assets/icon/ic_home.png',
                    width: 20,
                    height: 20,
                    fit: BoxFit.contain,
                    color: isCurrentGroup
                        ? AppColors.primary
                        : AppColors.subText,
                    colorBlendMode: BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 14),

                // 그룹 정보
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.groupName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: isCurrentGroup
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isCurrentGroup
                              ? AppColors.primary
                              : AppColors.text,
                        ),
                      ),
                      // const SizedBox(height: 2),
                      // Text(
                      //   '멤버 ${group.memberCount}명',
                      //   style: TextStyle(
                      //     fontSize: 13,
                      //     color: AppColors.subText,
                      //   ),
                      // ),
                    ],
                  ),
                ),

                // 현재 그룹 표시
                if (isCurrentGroup)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '선택됨',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
