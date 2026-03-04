import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/calendar_day.dart';
import '../providers/home_provider.dart';

class AnswerCalendar extends ConsumerWidget {
  const AnswerCalendar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(selectedMonthProvider);
    final calendarAsync = ref.watch(monthlyCalendarProvider(selectedMonth));
    final selectedDate = ref.watch(selectedDateProvider);
    final todayQuestionAsync = ref.watch(todayQuestionProvider);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 월 네비게이션 헤더
          _buildHeader(context, ref, selectedMonth),
          const SizedBox(height: 20),

          // 캘린더
          calendarAsync.when(
            data: (days) {
              // 오늘 질문이 현재 월에 해당하지만 월별 목록에 없으면 직접 삽입
              final now = DateTime.now();
              final today = DateTime(now.year, now.month, now.day);
              final isCurrentMonth =
                  today.year == selectedMonth.year &&
                  today.month == selectedMonth.month;

              List<CalendarDay> mergedDays = days;
              if (isCurrentMonth) {
                final todayQuestion = todayQuestionAsync.valueOrNull;
                if (todayQuestion != null) {
                  final alreadyPresent = days.any(
                    (d) =>
                        d.date.year == today.year &&
                        d.date.month == today.month &&
                        d.date.day == today.day,
                  );
                  if (!alreadyPresent) {
                    mergedDays = [
                      ...days,
                      CalendarDay(
                        date: today,
                        hasQuestion: true,
                        isAnswered: todayQuestion.isAnswered,
                        isAllAnswered: todayQuestion.isAllAnswered,
                        questionId: todayQuestion.id,
                        questionContent: todayQuestion.content,
                      ),
                    ];
                  }
                }
              }

              return _buildCalendarWithPreview(
                context,
                ref,
                selectedMonth,
                mergedDays,
                selectedDate,
              );
            },
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
            error: (error, stack) => Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  '캘린더를 불러오는데 실패했습니다',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, DateTime month) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () {
            final prevMonth = DateTime(month.year, month.month - 1);
            ref.read(selectedMonthProvider.notifier).state = prevMonth;
            ref.read(selectedDateProvider.notifier).state = null;
          },
          child: const Padding(
            padding: EdgeInsets.all(8),
            child: Icon(Icons.chevron_left, color: AppColors.subText, size: 24),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${month.year}년 ${month.month}월',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w400,
            color: AppColors.text,
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () {
            final nextMonth = DateTime(month.year, month.month + 1);
            ref.read(selectedMonthProvider.notifier).state = nextMonth;
            ref.read(selectedDateProvider.notifier).state = null;
          },
          child: const Padding(
            padding: EdgeInsets.all(8),
            child: Icon(
              Icons.chevron_right,
              color: AppColors.subText,
              size: 24,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCalendarWithPreview(
    BuildContext context,
    WidgetRef ref,
    DateTime month,
    List<CalendarDay> days,
    DateTime? selectedDate,
  ) {
    // 선택된 날짜의 CalendarDay 데이터 찾기
    CalendarDay? selectedDayData;
    if (selectedDate != null) {
      selectedDayData = days
          .where(
            (d) =>
                d.date.year == selectedDate.year &&
                d.date.month == selectedDate.month &&
                d.date.day == selectedDate.day &&
                d.hasQuestion,
          )
          .firstOrNull;
    }

    return Column(
      children: [
        _buildCalendar(ref, month, days, selectedDate),
        const SizedBox(height: 12),
        _buildLegend(),
        // 프리뷰 카드: 질문 있는 날짜 선택 시 항상 표시
        if (selectedDayData != null)
          _buildPreviewCard(context, ref, selectedDayData),
      ],
    );
  }

  Widget _buildCalendar(
    WidgetRef ref,
    DateTime month,
    List<CalendarDay> days,
    DateTime? selectedDate,
  ) {
    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    final lastDayOfMonth = DateTime(month.year, month.month + 1, 0);
    final startWeekday = firstDayOfMonth.weekday % 7; // 일요일=0으로 조정

    final daysInMonth = lastDayOfMonth.day;
    final totalCells = ((daysInMonth + startWeekday) / 7).ceil() * 7;

    return Column(
      children: [
        // 요일 헤더 (영문)
        _buildWeekdayHeader(),
        const SizedBox(height: 12),

        // 날짜 그리드
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            childAspectRatio: 0.85,
          ),
          itemCount: totalCells,
          itemBuilder: (context, index) {
            final dayNumber = index - startWeekday + 1;

            if (dayNumber < 1 || dayNumber > daysInMonth) {
              return const SizedBox();
            }

            final date = DateTime(month.year, month.month, dayNumber);
            final dayData = days.firstWhere(
              (d) =>
                  d.date.year == date.year &&
                  d.date.month == date.month &&
                  d.date.day == date.day,
              orElse: () => CalendarDay(
                date: date,
                hasQuestion: false,
                isAnswered: false,
                isAllAnswered: false,
              ),
            );

            final isSelected =
                selectedDate != null &&
                selectedDate.year == date.year &&
                selectedDate.month == date.month &&
                selectedDate.day == date.day;

            return _buildDayCell(ref, dayNumber, date, dayData, isSelected);
          },
        ),
      ],
    );
  }

  Widget _buildWeekdayHeader() {
    const weekdays = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
    return Row(
      children: weekdays
          .map(
            (day) => Expanded(
              child: Center(
                child: Text(
                  day,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.subText.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildDayCell(
    WidgetRef ref,
    int day,
    DateTime date,
    CalendarDay data,
    bool isSelected,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final cellDate = DateTime(date.year, date.month, date.day);
    final isToday = cellDate == today;
    final isFuture = cellDate.isAfter(today);

    // 점 색상 우선순위: 빨강(내가 미답변) > 주황(일부 미답변) > 초록(모두 완료)
    Color? dotColor;
    if (!isFuture && data.hasQuestion) {
      if (!data.isAnswered) {
        // 내가 미답변 → 빨간 점 (최우선)
        dotColor = AppColors.error.withValues(alpha: 0.7);
      } else if (!data.isAllAnswered) {
        // 나는 답변했지만 모두 완료 X → 주황 점
        dotColor = AppColors.pending.withValues(alpha: 0.7);
      } else {
        // 모두 완료 → 초록 점
        dotColor = AppColors.success.withValues(alpha: 0.7);
      }
    }

    return GestureDetector(
      onTap: () {
        if (!isFuture && data.hasQuestion) {
          final current = ref.read(selectedDateProvider);
          // 같은 날짜를 다시 누르면 선택 해제
          if (current != null &&
              current.year == date.year &&
              current.month == date.month &&
              current.day == date.day) {
            ref.read(selectedDateProvider.notifier).state = null;
          } else {
            ref.read(selectedDateProvider.notifier).state = date;
          }
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 날짜 숫자
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isToday
                  ? AppColors.primary
                  : isSelected
                  ? AppColors.primary.withValues(alpha: 0.12)
                  : Colors.transparent,
              shape: isToday ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: isToday ? null : BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '$day',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isToday || isSelected
                      ? FontWeight.bold
                      : FontWeight.w500,
                  color: isToday
                      ? Colors.white
                      : isSelected
                      ? AppColors.primary
                      : isFuture
                      ? AppColors.disabled
                      : AppColors.text,
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          // 상태 표시 점
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: dotColor ?? Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendItem(AppColors.success, '모두 완료'),
        const SizedBox(width: 16),
        _buildLegendItem(AppColors.pending, '일부 미답변'),
        const SizedBox(width: 16),
        _buildLegendItem(AppColors.error, '나 미답변'),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.7),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: AppColors.subText.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewCard(
    BuildContext context,
    WidgetRef ref,
    CalendarDay dayData,
  ) {
    final month = dayData.date.month;
    final day = dayData.date.day;

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: GestureDetector(
        onTap: () {
          if (dayData.hasQuestion) {
            final d = dayData.date;
            final date =
                '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
            context.push('/answer/$date');
          }
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$month월 $day일의 질문',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.subText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      dayData.questionContent ?? '답변 보기 →',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, color: AppColors.primary, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}
