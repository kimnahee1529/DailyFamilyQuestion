import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// 시간 선택 바텀시트
class TimePickerBottomSheet extends StatefulWidget {
  final TimeOfDay initialTime;

  const TimePickerBottomSheet({
    required this.initialTime,
    super.key,
  });

  @override
  State<TimePickerBottomSheet> createState() => _TimePickerBottomSheetState();
}

class _TimePickerBottomSheetState extends State<TimePickerBottomSheet> {
  late FixedExtentScrollController _periodController;
  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;

  late bool _isPM;
  late int _hour;
  late int _minute;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    // 초기 시간 설정
    _isPM = widget.initialTime.hour >= 12;
    _hour = widget.initialTime.hourOfPeriod == 0 ? 12 : widget.initialTime.hourOfPeriod;
    _minute = widget.initialTime.minute;

    // 스크롤 컨트롤러 초기화
    _periodController = FixedExtentScrollController(initialItem: _isPM ? 1 : 0);
    _hourController = FixedExtentScrollController(initialItem: _hour - 1);
    _minuteController = FixedExtentScrollController(initialItem: _minute);
  }

  @override
  void dispose() {
    _periodController.dispose();
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  void _onConfirm() {
    // 24시간 형식으로 변환
    int hour24 = _hour;
    if (_isPM && _hour != 12) {
      hour24 = _hour + 12;
    } else if (!_isPM && _hour == 12) {
      hour24 = 0;
    }

    // 현재 시간 + 30분 이후인지 검증
    final now = DateTime.now();
    final minAllowed = now.add(const Duration(minutes: 30));
    final selectedDateTime = DateTime(now.year, now.month, now.day, hour24, _minute);

    if (selectedDateTime.isBefore(minAllowed)) {
      setState(() {
        _errorMessage = '현재 시간으로부터 30분 이후 시간만 설정할 수 있습니다';
      });
      return;
    }

    setState(() => _errorMessage = null);

    final selectedTime = TimeOfDay(hour: hour24, minute: _minute);
    Navigator.pop(context, selectedTime);
  }

  @override
  Widget build(BuildContext context) {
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
            Text(
              '답변 마감 시간 설정',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),

            const SizedBox(height: 8),

            // 설명
            Text(
              '설정한 시간에 답변이 마감되고 알림이 발송돼요.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.subText,
              ),
            ),

            const SizedBox(height: 32),

            // 시간 선택 휠
            SizedBox(
              height: 200,
              child: Row(
                children: [
                  // 오전/오후 선택
                  Expanded(
                    child: _buildScrollWheel(
                      controller: _periodController,
                      itemCount: 2,
                      itemBuilder: (index) => index == 0 ? '오전' : '오후',
                      onSelectedItemChanged: (index) {
                        setState(() {
                          _isPM = index == 1;
                        });
                      },
                    ),
                  ),

                  // 시 선택
                  Expanded(
                    child: _buildScrollWheel(
                      controller: _hourController,
                      itemCount: 12,
                      itemBuilder: (index) => '${index + 1}',
                      onSelectedItemChanged: (index) {
                        setState(() {
                          _hour = index + 1;
                        });
                      },
                    ),
                  ),

                  // 구분자
                  Text(
                    ':',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),

                  // 분 선택
                  Expanded(
                    child: _buildScrollWheel(
                      controller: _minuteController,
                      itemCount: 60,
                      itemBuilder: (index) => index.toString().padLeft(2, '0'),
                      onSelectedItemChanged: (index) {
                        setState(() {
                          _minute = index;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // 에러 메시지
            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(fontSize: 13, color: AppColors.error),
                  textAlign: TextAlign.center,
                ),
              ),

            const SizedBox(height: 16),

            // 설정 완료 버튼
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _onConfirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    '설정 완료',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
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

  Widget _buildScrollWheel({
    required FixedExtentScrollController controller,
    required int itemCount,
    required String Function(int) itemBuilder,
    required ValueChanged<int> onSelectedItemChanged,
  }) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // 선택된 항목 배경
        Container(
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
        ),

        // 스크롤 휠
        ListWheelScrollView.useDelegate(
          controller: controller,
          itemExtent: 50,
          perspective: 0.005,
          diameterRatio: 1.2,
          physics: const FixedExtentScrollPhysics(),
          onSelectedItemChanged: onSelectedItemChanged,
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: itemCount,
            builder: (context, index) {
              return Center(
                child: Text(
                  itemBuilder(index),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
