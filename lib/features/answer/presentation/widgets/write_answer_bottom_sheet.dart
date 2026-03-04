import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../providers/answer_provider.dart';

/// 답변 작성 BottomSheet
class WriteAnswerBottomSheet extends ConsumerStatefulWidget {
  final String questionId;
  final String questionDate;
  final String questionContent;

  const WriteAnswerBottomSheet({
    required this.questionId,
    required this.questionDate,
    required this.questionContent,
    super.key,
  });

  @override
  ConsumerState<WriteAnswerBottomSheet> createState() =>
      _WriteAnswerBottomSheetState();
}

class _WriteAnswerBottomSheetState
    extends ConsumerState<WriteAnswerBottomSheet> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // BottomSheet가 열리면 자동으로 키보드 포커스
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _submitAnswer() async {
    final content = _controller.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('답변을 입력해주세요')));
      return;
    }

    await ref
        .read(answerSubmissionProvider.notifier)
        .submitAnswer(
          questionId: widget.questionId,
          questionDate: widget.questionDate,
          content: content,
        );

    final state = ref.read(answerSubmissionProvider);
    if (state.hasError) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(state.error.toString())));
      }
    } else {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('답변이 등록되었습니다')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final submissionState = ref.watch(answerSubmissionProvider);
    final isLoading = submissionState.isLoading;

    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 헤더
          Row(
            children: [
              Expanded(
                child: Text(
                  '답변 작성',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: isLoading ? null : () => Navigator.pop(context),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // 질문 내용
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              widget.questionContent,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.subText,
                height: 1.4,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 답변 입력 필드
          TextField(
            controller: _controller,
            focusNode: _focusNode,
            maxLines: 5,
            maxLength: 500,
            enabled: !isLoading,
            decoration: InputDecoration(
              hintText: '오늘의 생각을 자유롭게 작성해주세요',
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
                borderSide: BorderSide(color: AppColors.primary, width: 2),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            style: TextStyle(fontSize: 15, color: AppColors.text, height: 1.5),
          ),

          const SizedBox(height: 16),

          // 제출 버튼
          SizedBox(
            width: double.infinity,
            child: AppButton(
              text: '답변 등록',
              onPressed: _submitAnswer,
              isLoading: isLoading,
            ),
          ),
        ],
      ),
    );
  }
}

/// BottomSheet를 보여주는 헬퍼 함수
void showWriteAnswerBottomSheet({
  required BuildContext context,
  required String questionId,
  required String questionDate,
  required String questionContent,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => WriteAnswerBottomSheet(
      questionId: questionId,
      questionDate: questionDate,
      questionContent: questionContent,
    ),
  );
}
