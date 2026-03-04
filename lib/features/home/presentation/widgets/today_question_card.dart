import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/question.dart';

class TodayQuestionCard extends StatelessWidget {
  final Question question;

  const TodayQuestionCard({required this.question, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TODAY'S QUESTION 라벨
          Row(
            children: [
              // Container(
              //   width: 8,
              //   height: 8,
              //   decoration: const BoxDecoration(
              //     color: AppColors.primary,
              //     shape: BoxShape.circle,
              //   ),
              // ),
              // const SizedBox(width: 8),
              const Text(
                "오늘의 질문은?",
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  fontFamily: 'Surround',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 질문 내용 (따옴표 포함)
          Text(
            'Q. ${question.content}',
            style: const TextStyle(
              fontSize: 20,
              // fontWeight: FontWeight.bold,
              color: AppColors.text,
              height: 1.5,
              fontFamily: 'Surround',
            ),
          ),
          const SizedBox(height: 24),

          // 답변하기 버튼
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final now = DateTime.now();
                final date =
                    '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
                context.push('/answer/$date');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(width: 26),
                  Text(
                    '답변하기',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.edit, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
