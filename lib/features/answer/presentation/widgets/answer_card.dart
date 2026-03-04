import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/answer.dart';

/// 답변 카드 위젯 (채팅 스타일)
class AnswerCard extends StatelessWidget {
  final Answer answer;
  final bool isMyAnswer;
  final bool showBlur;
  final VoidCallback? onEdit;

  const AnswerCard({
    required this.answer,
    required this.isMyAnswer,
    this.showBlur = false,
    this.onEdit,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isMyAnswer
            ? AppColors.primary
            : AppColors.subText.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        answer.content,
        style: TextStyle(
          fontSize: 15,
          height: 1.5,
          color: isMyAnswer ? Colors.white : AppColors.text,
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment:
            isMyAnswer ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 닉네임
          Text(
            answer.userName,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.subText,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          // 아바타 + 버블
          Row(
            mainAxisAlignment:
                isMyAnswer ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: isMyAnswer
                ? [
                    // 수정 아이콘
                    if (onEdit != null) ...[
                      GestureDetector(
                        onTap: onEdit,
                        child: Icon(
                          Icons.edit,
                          size: 16,
                          color: AppColors.disabled,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    // 버블
                    Flexible(child: bubble),
                    const SizedBox(width: 8),
                    // 아바타
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.primary.withValues(
                        alpha: 0.3,
                      ),
                      child: Text(
                        answer.userName.isNotEmpty ? answer.userName[0] : '?',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ]
                : [
                    // 아바타
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.subText.withValues(
                        alpha: 0.2,
                      ),
                      child: Text(
                        answer.userName.isNotEmpty ? answer.userName[0] : '?',
                        style: TextStyle(
                          color: AppColors.subText,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 버블
                    Flexible(child: bubble),
                  ],
          ),
        ],
      ),
    );
  }
}
