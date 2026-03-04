import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/analytics_service.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../settings/presentation/providers/settings_provider.dart';
import 'providers/onboarding_provider.dart';

class NicknameScreen extends ConsumerStatefulWidget {
  final String groupName;
  final bool isCreate;
  final String? groupCode; // 참여 시에만 사용

  const NicknameScreen({
    super.key,
    required this.groupName,
    this.isCreate = false,
    this.groupCode,
  });

  @override
  ConsumerState<NicknameScreen> createState() => _NicknameScreenState();
}

class _NicknameScreenState extends ConsumerState<NicknameScreen> {
  final _nicknameController = TextEditingController();
  bool _isLoading = false;
  final _analytics = AnalyticsService();

  // 한글, 영문, 숫자, 중간 공백 허용 (앞뒤 공백은 trim으로 제거)
  final _validCharRegex = RegExp(
    r'^[가-힣ㄱ-ㅎㅏ-ㅣa-zA-Z0-9][가-힣ㄱ-ㅎㅏ-ㅣa-zA-Z0-9 ]*$',
  );

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  String? _validate(String value) {
    if (value.isEmpty) return null; // 빈 값은 버튼 비활성화로 처리
    // if (value.length < 1) return '2자 이상 입력해주세요';
    if (!_validCharRegex.hasMatch(value)) {
      return '한글, 영문, 숫자만 가능해요 (공백 포함 가능)';
    }
    return null;
  }

  bool get _isValid {
    final text = _nicknameController.text.trim();
    return
    // text.length >= 2 &&
    text.length <= 10 && _validCharRegex.hasMatch(text);
  }

  Future<void> _submit() async {
    if (!_isValid) return;

    setState(() => _isLoading = true);

    try {
      final nickname = _nicknameController.text.trim();

      // 닉네임 저장
      await ref.read(settingsProvider.notifier).updateNickname(nickname);

      if (!mounted) return;

      if (widget.isCreate) {
        // 그룹 생성 플로우: createGroup API 호출
        final groupData = await ref
            .read(onboardingProvider.notifier)
            .createGroup(groupName: widget.groupName, nickname: nickname);

        if (!mounted) return;

        // groupId와 groupName 저장
        final groupId = groupData['groupId']?.toString();
        final groupName = groupData['name'] as String?;
        final groupCode = groupData['groupCode'] as String?;

        if (groupId != null) {
          await ref.read(authProvider.notifier).setGroupId(groupId);
          // GA4: 그룹 생성
          _analytics.logGroupCreate(groupId: groupId);
        }
        if (groupName != null && groupName.isNotEmpty) {
          await ref.read(authProvider.notifier).setGroupName(groupName);
        }
        if (groupCode != null && groupCode.isNotEmpty) {
          await ref.read(authProvider.notifier).setGroupCode(groupCode);
        }

        // GA4: 온보딩 완료 (그룹 생성)
        _analytics.logOnboardingComplete(
          isGroupCreated: true,
          groupSize: '1',
        );

        if (!mounted) return;

        // 그룹 코드 표시 다이얼로그
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('그룹 생성 완료!'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('가족들에게 아래 코드를 공유하세요.'),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        groupData['groupCode'] ?? '',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy),
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: groupData['groupCode'] ?? ''),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('코드가 복사되었습니다')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.go('/home');
                },
                child: const Text('확인'),
              ),
            ],
          ),
        );
      } else {
        // 그룹 참여 플로우: joinGroup API 호출 (groupCode + nickname)
        final groupData = await ref
            .read(onboardingProvider.notifier)
            .joinGroup(groupCode: widget.groupCode ?? '', nickname: nickname);

        if (!mounted) return;

        final groupId = groupData['groupId']?.toString();
        final groupName = groupData['name'] as String?;
        final groupCode = groupData['groupCode'] as String?;

        if (groupId != null && groupId.isNotEmpty) {
          await ref.read(authProvider.notifier).setGroupId(groupId);
          // GA4: 그룹 참여
          _analytics.logGroupJoin(groupId: groupId);
        }
        if (groupName != null && groupName.isNotEmpty) {
          await ref.read(authProvider.notifier).setGroupName(groupName);
        } else if (widget.groupName.isNotEmpty) {
          await ref.read(authProvider.notifier).setGroupName(widget.groupName);
        }
        if (groupCode != null && groupCode.isNotEmpty) {
          await ref.read(authProvider.notifier).setGroupCode(groupCode);
        }

        // GA4: 온보딩 완료 (그룹 참여)
        _analytics.logOnboardingComplete(
          isGroupCreated: false,
        );

        if (!mounted) return;

        context.go('/home');
      }
    } catch (e) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('오류'),
          content: Text('${widget.isCreate ? "그룹 생성" : "닉네임 설정"} 실패: $e'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('확인'),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.text),
          onPressed: () => context.go('/onboarding'),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // 제목
              const Text(
                '가족이 부를 이름을 정해요',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 8),

              // 부제
              Text(
                '언제든지 설정을 통해 바꿀 수 있어요.',
                style: TextStyle(fontSize: 14, color: AppColors.subText),
              ),
              const SizedBox(height: 40),

              // 닉네임 라벨
              const Text(
                '닉네임',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 8),

              // 닉네임 입력 필드
              TextField(
                controller: _nicknameController,
                maxLength: 10,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: '이름 또는 별명을 입력하세요',
                  hintStyle: TextStyle(
                    color: AppColors.subText.withValues(alpha: 0.5),
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                  counterText: '',
                  suffixText: '${_nicknameController.text.length}/10',
                  suffixStyle: TextStyle(
                    color: AppColors.subText,
                    fontSize: 14,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  errorText: _nicknameController.text.isNotEmpty
                      ? _validate(_nicknameController.text.trim())
                      : null,
                ),
              ),
              const SizedBox(height: 8),

              // 안내 텍스트
              Row(
                children: [
                  Icon(Icons.info_outline, size: 14, color: AppColors.subText),
                  const SizedBox(width: 4),
                  Text(
                    '1~10자 이내의 한글, 영문, 숫자 (공백 포함 가능)',
                    style: TextStyle(fontSize: 12, color: AppColors.subText),
                  ),
                ],
              ),

              const Spacer(),

              // 다음 버튼
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  text: '다음',
                  onPressed: _isValid ? _submit : null,
                  isLoading: _isLoading,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
