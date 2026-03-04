import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/analytics_service.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/providers/auth_provider.dart';
import 'providers/onboarding_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  final bool addGroup;

  const OnboardingScreen({this.addGroup = false, super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _joinCodeController = TextEditingController();
  final _groupNameController = TextEditingController();
  bool _isJoining = false;
  final _analytics = AnalyticsService();

  @override
  void initState() {
    super.initState();

    // GA4: 온보딩 시작
    _analytics.logOnboardingStart();
    _analytics.logScreenView(screenName: 'onboarding');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(authProvider).wasKicked) {
        ref.read(authProvider.notifier).clearKickedFlag();
        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('그룹 연결이 해제되었습니다'),
            content: const Text('현재 그룹에 접근할 수 없습니다.\n새 그룹을 만들거나 다른 그룹에 참여하세요.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('확인'),
              ),
            ],
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _joinCodeController.dispose();
    _groupNameController.dispose();
    super.dispose();
  }

  Future<void> _showErrorDialog(String message) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('오류'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  // 그룹 코드 유효성 확인 후 닉네임 화면으로 이동
  Future<void> _joinGroup() async {
    final code = _joinCodeController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('초대 코드를 입력해주세요')));
      return;
    }

    setState(() => _isJoining = true);

    try {
      // 1단계: 그룹 코드 유효성 확인 API 호출
      final data = await ref
          .read(onboardingProvider.notifier)
          .checkGroupCode(groupCode: code);

      if (!mounted) return;

      final groupName = data['name'] as String? ?? '';
      final groupCode = data['groupCode'] as String? ?? code;

      // 2단계: 닉네임 입력 화면으로 이동 (groupCode 전달)
      context.go(
        '/onboarding/nickname?groupCode=${Uri.encodeComponent(groupCode)}&groupName=${Uri.encodeComponent(groupName)}',
      );
    } catch (e) {
      if (mounted) {
        final msg = e.toString().replaceFirst('Exception: ', '');
        await _showErrorDialog(msg);
      }
    } finally {
      if (mounted) {
        setState(() => _isJoining = false);
      }
    }
  }

  // 그룹 이름을 닉네임 화면으로 전달 (API 호출 X)
  void _navigateToNicknameSetupForCreateGroup() {
    final groupName = _groupNameController.text.trim();
    if (groupName.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('그룹 이름을 입력해주세요')));
      return;
    }

    context.go(
      '/onboarding/nickname?isCreate=true&groupName=${Uri.encodeComponent(groupName)}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.addGroup
          ? AppBar(
              title: const Text('새로운 그룹 참여/그룹 만들기'),
              backgroundColor: AppColors.background,
            )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // const SizedBox(height: 12),

              // 타이틀
              if (widget.addGroup) ...[
                Text(
                  '다른 그룹에 참여하거나\n새로운 그룹을 만들어보세요',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
              ] else ...[
                Text(
                  '가족 그룹에 들어가요',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 8),

                // 설명
                Text(
                  '매일 생각을 공유할 가족 그룹을 참여해보세요',
                  style: TextStyle(fontSize: 16, color: AppColors.subText),
                ),
              ],

              const SizedBox(height: 32),

              // 초대코드로 참여 섹션
              Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.vpn_key,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '그룹코드로 참여',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.text,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '그룹코드 입력',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.subText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _joinCodeController,
                        enabled: !_isJoining,
                        decoration: InputDecoration(
                          hintText: '예: FAMILY-1234',
                          hintStyle: TextStyle(color: AppColors.disabled),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppColors.primary,
                              width: 2,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: AppButton(
                          text: '참여하기',
                          onPressed: _joinGroup,
                          isLoading: _isJoining,
                        ),
                      ),
                    ],
                  ),
                ),

              // 구분선
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: Divider(color: AppColors.border)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      '또는',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.subText,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: AppColors.border)),
                ],
              ),
              const SizedBox(height: 24),

              // 새 그룹 만들기 섹션
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.text.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.group_add,
                            color: AppColors.text,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '새 그룹 만들기',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '우리 가족 이름',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.subText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _groupNameController,
                      decoration: InputDecoration(
                        hintText: '예: 행복한 우리집',
                        hintStyle: TextStyle(color: AppColors.disabled),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors.text,
                            width: 2,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _navigateToNicknameSetupForCreateGroup,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.text,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          '새로운 그룹 생성',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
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
