import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/analytics_service.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../features/settings/presentation/providers/settings_provider.dart';
import '../domain/models/answer.dart';
import '../../home/domain/models/question.dart';
import '../../home/presentation/providers/home_provider.dart';
import 'providers/answer_provider.dart';
import 'widgets/answer_card.dart';

/// 답변 상세 화면
class AnswerDetailScreen extends ConsumerStatefulWidget {
  final String questionDate; // YYYY-MM-DD 형식

  const AnswerDetailScreen({required this.questionDate, super.key});

  @override
  ConsumerState<AnswerDetailScreen> createState() => _AnswerDetailScreenState();
}

class _AnswerDetailScreenState extends ConsumerState<AnswerDetailScreen>
    with TickerProviderStateMixin {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  bool _isEditing = false; // 수정 모드 여부
  late final AnimationController _floatController;
  late final Animation<double> _floatAnimation;
  late final AnimationController _blinkController;
  late final Animation<double> _blinkAnimation;
  final _analytics = AnalyticsService();

  @override
  void initState() {
    super.initState();

    // GA4: 답변 상세 화면 조회
    _analytics.logViewAnswerDetail(questionDate: widget.questionDate);
    _analytics.logScreenView(screenName: 'answer_detail');
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _floatAnimation = Tween<double>(begin: 0, end: -6).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
    // 깜빡 패턴: 0.5s 깜빡 → 2s 정지 (총 3s 주기)
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();
    _blinkAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.15), weight: 17),
      TweenSequenceItem(tween: Tween(begin: 0.15, end: 1.0), weight: 17),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 66),
    ]).animate(_blinkController);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(answersProvider(widget.questionDate));
      ref.invalidate(questionByDateProvider(widget.questionDate));
    });
  }

  @override
  void dispose() {
    _floatController.dispose();
    _blinkController.dispose();
    _textController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return '${date.month}월 ${date.day}일';
  }

  Future<void> _submitAnswer() async {
    final content = _textController.text.trim();
    if (content.isEmpty) {
      return;
    }

    final wasEditing = _isEditing;

    final questionId =
        ref.read(questionByDateProvider(widget.questionDate)).valueOrNull?.id ??
        '';
    await ref
        .read(answerSubmissionProvider.notifier)
        .submitAnswer(
          questionId: questionId,
          questionDate: widget.questionDate,
          content: content,
        );

    final state = ref.read(answerSubmissionProvider);
    if (state.hasError) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.error.toString()),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } else {
      // GA4: 답변 제출 또는 수정
      if (wasEditing) {
        _analytics.logEditAnswer(questionId: questionId);
      } else {
        _analytics.logSubmitAnswer(
          questionId: questionId,
          answerLength: content.length,
        );
      }

      _textController.clear();
      setState(() => _isEditing = false);
      if (mounted) {
        FocusScope.of(context).unfocus();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(wasEditing ? '답변이 수정되었습니다' : '답변이 등록되었습니다'),
            duration: const Duration(seconds: 2),
          ),
        );
        // 답변 목록 및 질문 정보 자동 갱신
        ref.invalidate(answersProvider(widget.questionDate));
        ref.invalidate(questionByDateProvider(widget.questionDate));
      }
    }
  }

  /// 내 답변 수정 시작
  void _startEditing(String currentContent) {
    setState(() {
      _isEditing = true;
      _textController.text = currentContent;
    });
    _focusNode.requestFocus();
  }

  /// 답변 마감 시간이 지났는지 확인 (날짜 + 시간)
  bool _isDeadlinePassed(String questionDate, TimeOfDay deadlineTime) {
    final now = DateTime.now();
    final qDate = DateTime.parse(questionDate);

    // 질문 날짜의 마감 시간 계산
    final deadline = DateTime(
      qDate.year,
      qDate.month,
      qDate.day,
      deadlineTime.hour,
      deadlineTime.minute,
    );

    return now.isAfter(deadline);
  }

  @override
  Widget build(BuildContext context) {
    final questionAsync = ref.watch(
      questionByDateProvider(widget.questionDate),
    );
    final answersAsync = ref.watch(answersProvider(widget.questionDate));
    final currentUserId = ref.watch(authProvider).uid ?? '';
    final submissionState = ref.watch(answerSubmissionProvider);
    final isSubmitting = submissionState.isLoading;
    final deadlineTime = ref.watch(settingsProvider).deadlineTime;

    // STATE 2 감지: 내가 답변했지만 전원 미완료
    final question = questionAsync.valueOrNull;
    final answers = answersAsync.valueOrNull;
    final bool hasMyAnswer =
        answers != null && answers.any((a) => a.isMyAnswer(currentUserId));
    final bool isPartialState =
        question != null &&
        answers != null &&
        !_isDeadlinePassed(widget.questionDate, deadlineTime) &&
        hasMyAnswer &&
        !question.isAllAnswered;
    final Answer? myAnswer = isPartialState
        ? answers.where((a) => a.isMyAnswer(currentUserId)).firstOrNull
        : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: questionAsync.when(
        data: (question) => AppBar(
          backgroundColor: AppColors.background,
          title: Column(
            children: [
              Text(
                _formatDate(question.date),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                question.isAllAnswered
                    ? "모두 답변 완료!" //${question.totalAnswers}/${question.requiredAnswers}명 완료!"
                    : '${question.totalAnswers}/${question.requiredAnswers}명 완료',
                style: TextStyle(
                  fontSize: 13,
                  color: question.isAllAnswered
                      ? AppColors.primary
                      : AppColors.subText,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
          centerTitle: true,
        ),
        loading: () => AppBar(
          backgroundColor: AppColors.background,
          title: const Text('답변 보기'),
        ),
        error: (_, __) => AppBar(
          backgroundColor: AppColors.background,
          title: const Text('답변 보기'),
        ),
      ),
      body: Column(
        children: [
          // 답변 목록
          Expanded(
            child: questionAsync.when(
              data: (question) {
                final isPastDeadline = _isDeadlinePassed(
                  widget.questionDate,
                  deadlineTime,
                );

                final scrollView = CustomScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // 질문 카드
                    SliverToBoxAdapter(child: _buildQuestionCard(question)),

                    // 답변 목록
                    answersAsync.when(
                      data: (answers) {
                        final isPast = _isDeadlinePassed(
                          widget.questionDate,
                          deadlineTime,
                        );

                        final hasMyAnswer = answers.any(
                          (a) => a.isMyAnswer(currentUserId),
                        );
                        // answerCount >= memberCount 여부로 공개 판단
                        final isAllAnswered =
                            question.totalAnswers >= question.requiredAnswers ||
                            question.isUnlocked;
                        // 들어오기 전: 전원 답변 완료지만 내가 미답변
                        final isJoinedBefore =
                            isAllAnswered && !question.isAnswered;

                        // 모두 답변 완료 → 전체 공개
                        if (isAllAnswered) {
                          if (answers.isEmpty) {
                            return SliverFillRemaining(
                              hasScrollBody: false,
                              child: _buildEmptyState(),
                            );
                          }
                        } else {
                          // 오늘 질문 + 내가 아직 답변 안 함 → 잠금 카드
                          if (!isPast && !hasMyAnswer) {
                            return SliverFillRemaining(
                              hasScrollBody: false,
                              child: _buildBlurredAnswersView(),
                            );
                          }

                          // 오늘 질문 + 내가 답변함 + 전원 미완료 → 대기 카드
                          if (!isPast) {
                            return SliverFillRemaining(
                              hasScrollBody: false,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    child: _buildWaitingCard(question),
                                  ),
                                ],
                              ),
                            );
                          }

                          // 과거 질문 + 전원 미완료 → 마감 안내 카드
                          return SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                ),
                                child: _buildExpiredCard(question),
                              ),
                            ),
                          );
                        }

                        return SliverToBoxAdapter(
                          child: Column(
                            children: [
                              // 들어오기 전 안내 배너
                              if (isJoinedBefore)
                                Container(
                                  margin: const EdgeInsets.fromLTRB(
                                    16,
                                    8,
                                    16,
                                    0,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.subText.withValues(
                                      alpha: 0.07,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.info_outline,
                                        size: 16,
                                        color: AppColors.subText,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '내가 합류하기 전에 작성된 답변이에요',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.subText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                padding: const EdgeInsets.only(bottom: 16),
                                itemCount: answers.length,
                                itemBuilder: (context, index) {
                                  final answer = answers[index];
                                  final isMyAnswer = answer.isMyAnswer(
                                    currentUserId,
                                  );

                                  return AnswerCard(
                                    answer: answer,
                                    isMyAnswer: isMyAnswer,
                                    showBlur: false,
                                    onEdit:
                                        (isMyAnswer &&
                                            !question.isAllAnswered &&
                                            !isPast)
                                        ? () => _startEditing(answer.content)
                                        : null,
                                  );
                                },
                              ),
                              // 답변 완료 표시 (모두 답변 완료 시)
                              if (isAllAnswered)
                                AnimatedBuilder(
                                  animation: Listenable.merge([
                                    _floatController,
                                    _blinkController,
                                  ]),
                                  builder: (context, child) => Opacity(
                                    opacity: _blinkAnimation.value,
                                    child: Transform.translate(
                                      offset: Offset(0, _floatAnimation.value),
                                      child: child,
                                    ),
                                  ),
                                  child: _buildCompletionBadge(isPast),
                                ),
                            ],
                          ),
                        );
                      },
                      loading: () => const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (error, stack) {
                        // 디버그용 에러 출력
                        debugPrint('답변 불러오기 에러: $error');
                        debugPrint('스택: $stack');
                        return SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    size: 48,
                                    color: AppColors.error,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    '답변을 불러오는데 실패했습니다',
                                    style: TextStyle(color: AppColors.error),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    error.toString(),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.error.withOpacity(0.7),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton(
                                    onPressed: () => ref.invalidate(
                                      answersProvider(widget.questionDate),
                                    ),
                                    child: const Text('다시 시도'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                );

                if (isPastDeadline) return scrollView;
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(answersProvider(widget.questionDate));
                    ref.invalidate(questionByDateProvider(widget.questionDate));
                    await Future.wait([
                      ref
                          .read(answersProvider(widget.questionDate).future)
                          .then((_) {}, onError: (_) {}),
                      ref
                          .read(
                            questionByDateProvider(widget.questionDate).future,
                          )
                          .then((_) {}, onError: (_) {}),
                    ]);
                  },
                  child: scrollView,
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) {
                // 디버그용 에러 출력
                debugPrint('질문 불러오기 에러: $error');
                debugPrint('스택: $stack');
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '질문을 불러오는데 실패했습니다',
                          style: TextStyle(color: AppColors.error),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          error.toString(),
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.error.withValues(alpha: 0.7),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => ref.invalidate(
                            questionByDateProvider(widget.questionDate),
                          ),
                          child: const Text('다시 시도'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // STATE 2: 내 답변 카드 (입력 필드 바로 위)
          if (myAnswer != null) _buildMyAnswerPreview(myAnswer),

          // 하단 입력 필드 (모두 답변 완료 시 또는 마감 시간 지났을 때 비활성화)
          IgnorePointer(
            ignoring:
                question != null &&
                (question.isAllAnswered ||
                    _isDeadlinePassed(widget.questionDate, deadlineTime)),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: TextField(
                          controller: _textController,
                          focusNode: _focusNode,
                          enabled: !isSubmitting,
                          maxLines: null,
                          textInputAction: TextInputAction.newline,
                          onTap: () {
                            // STATE 2: 입력 필드 탭하면 내 답변으로 채워서 수정 모드
                            if (myAnswer != null &&
                                !_isEditing &&
                                _textController.text.isEmpty) {
                              _startEditing(myAnswer.content);
                            }
                          },
                          decoration: InputDecoration(
                            hintText: (() {
                              if (question == null) return '답변을 입력해주세요';

                              final isPastDeadline = _isDeadlinePassed(
                                widget.questionDate,
                                deadlineTime,
                              );

                              if (isPastDeadline) return '답변 기간이 마감되었습니다';
                              if (question.isAllAnswered)
                                return '모든 가족이 답변을 완료했습니다';
                              if (isPartialState) return '답변을 수정할 수 있습니다.';
                              return '답변을 입력해주세요';
                            })(),
                            hintStyle: TextStyle(
                              color: AppColors.disabled,
                              fontSize: 15,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 8,
                            ),
                          ),
                          style: TextStyle(fontSize: 15, color: AppColors.text),
                        ),
                      ),
                    ),
                    // const SizedBox(width: 8),
                    Material(
                      color:
                          (question != null &&
                              (question.isAllAnswered ||
                                  _isDeadlinePassed(
                                    widget.questionDate,
                                    deadlineTime,
                                  )))
                          ? AppColors.disabled
                          : AppColors.primary,
                      borderRadius: BorderRadius.circular(24),
                      child: InkWell(
                        onTap: isSubmitting ? null : _submitAnswer,
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          child: isSubmitting
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : const Icon(
                                  Icons.arrow_upward,
                                  color: Colors.white,
                                  size: 22,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(Question question) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final questionDate = DateTime(
      question.date.year,
      question.date.month,
      question.date.day,
    );
    final isToday = questionDate == today;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isToday ? "오늘의 질문은?" : _formatDate(question.date),
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  fontFamily: 'Surround',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Q. ${question.content}',
                style: TextStyle(
                  fontSize: 18,
                  // fontWeight: FontWeight.bold,
                  height: 1.4,
                  color: AppColors.text,
                  fontFamily: 'Surround',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBlurredAnswersView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Container(
          padding: const EdgeInsets.all(24),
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
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Text('🔒', style: TextStyle(fontSize: 28)),
              ),
              const SizedBox(height: 10),
              Text(
                '나의 답변을 입력해주세요.',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '가족 모두 답변을 완료하면 공개됩니다',
                style: TextStyle(fontSize: 14, color: AppColors.subText),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// STATE 2: 입력 필드 바로 위에 표시되는 내 답변 미리보기
  Widget _buildMyAnswerPreview(Answer answer) {
    final deadlineTime = ref.watch(settingsProvider).deadlineTime;
    final isPastDeadline = _isDeadlinePassed(widget.questionDate, deadlineTime);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(
          top: BorderSide(color: AppColors.disabled.withValues(alpha: 0.2)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // 수정 버튼 (마감 시간 지나면 비활성화)
          GestureDetector(
            onTap: isPastDeadline ? null : () => _startEditing(answer.content),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                // color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.edit, size: 16, color: AppColors.disabled),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                answer.content,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.primary.withValues(alpha: 0.3),
            child: Text(
              answer.userName.isNotEmpty ? answer.userName[0] : '나',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 가족 답변 대기 카드
  Widget _buildWaitingCard(Question question) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Text('⏱️', style: TextStyle(fontSize: 28)),
          ),
          const SizedBox(height: 10),
          Text(
            '가족 구성원 모두가 답변해야\n확인할 수 있습니다.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${question.totalAnswers}/${question.requiredAnswers}명 답변 완료',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 과거 질문 + 전원 미완료 → 마감 안내 카드
  Widget _buildExpiredCard(Question question) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.subText.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Text('🔒', style: TextStyle(fontSize: 28)),
          ),
          const SizedBox(height: 10),
          Text(
            '모두의 답변이 모이기 전에\n마감되어, 답변을 확인할 수 없어요.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.subText.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${question.totalAnswers}/${question.requiredAnswers}명 답변 완료',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.subText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionBadge(bool isPastDate) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.12),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.65)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon(Icons.check_circle, color: AppColors.success, size: 20),
          // const SizedBox(width: 8),
          Text(
            isPastDate ? '과거의 답변들을 공유해봐요 💬' : '모두의 답변이 모였어요 🎁',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 64,
              color: AppColors.disabled,
            ),
            const SizedBox(height: 16),
            Text(
              '아직 작성된 답변이 없어요',
              style: TextStyle(fontSize: 16, color: AppColors.subText),
            ),
            const SizedBox(height: 8),
            Text(
              '첫 번째 답변을 작성해보세요!',
              style: TextStyle(fontSize: 14, color: AppColors.disabled),
            ),
          ],
        ),
      ),
    );
  }
}
