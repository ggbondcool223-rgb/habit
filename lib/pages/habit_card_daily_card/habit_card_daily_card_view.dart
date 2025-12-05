import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:habit_card/components/text_field.dart';
import 'package:intl/intl.dart';
import 'package:screenshot/screenshot.dart';
import 'habit_card_daily_card_logic.dart';

class HabitCardDailyCardView extends GetView<HabitCardDailyCardLogic> {
  const HabitCardDailyCardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("Today's Card"),
        actions: [
          Obx(() {
            if (controller.isUnlocked.value) {
              return IconButton(
                onPressed: controller.downloadCard,
                icon: Icon(Icons.save_alt),
              );
            }
            return SizedBox.shrink();
          }),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (!controller.isUnlocked.value) {
            return _buildLockedState();
          }

          if (controller.dailyCard.value == null) {
            return _buildLoadingState();
          }

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 16.h),
            child: Column(
              children: [
                Screenshot(
                  controller: controller.screenshotController,
                  child: _buildCardContainer(),
                ),
                SizedBox(height: 36.h),
                _buildThoughtsInput(),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildLockedState() {
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock, size: 80.sp, color: const Color(0xFF6B7280)),
            SizedBox(height: 16.h),
            Text(
              'Card Locked',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Complete all habits today to unlock',
              style: TextStyle(color: const Color(0xFF9CA3AF), fontSize: 16.sp),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: () => Get.back(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF13ec37),
                foregroundColor: Colors.black,
                padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                'Go Back',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(color: Color(0xFF13ec37)),
    );
  }

  Widget _buildCardContainer() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: 2,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDateHeader(),
            _buildStats(),
            SizedBox(
              width: double.infinity,
              height: 1,
              child: CustomPaint(painter: _DashedLinePainter()),
            ),
            SizedBox(height: 12.h),
            _buildQuote(),
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              height: 1,
              child: CustomPaint(painter: _DashedLinePainter()),
            ),
            if (controller.userThought.value.isNotEmpty)
              Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    child: Text(
                      controller.userThought.value,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        height: 1.5,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 1,
                    child: CustomPaint(painter: _DashedLinePainter()),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateHeader() {
    final dateStr = DateFormat('MMM dd').format(controller.today).toUpperCase();
    final card = controller.dailyCard.value!;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Stack(
          children: [
            Image.asset(
              card.backgroundImageUrl,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.3)],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 16.h,
              left: 16.w,
              child: Text(
                dateStr,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32.sp,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStats() {
    final card = controller.dailyCard.value!;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 24.h),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              label: 'Days',
              value: '${card.persistenceDays}',
              color: const Color(0xFFFF6B6B),
            ),
          ),
          SizedBox(width: 24.w),
          Expanded(
            child: _buildStatCard(
              label: 'Done',
              value: '${card.completedHabits}',
              color: const Color(0xFF13ec37),
            ),
          ),
          SizedBox(width: 24.w),
          Expanded(
            child: _buildStatCard(
              label: 'Missed',
              value: '${card.uncompletedHabits}',
              color: const Color(0xFFFFA500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(
              color: const Color(0xFF9CA3AF),
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuote() {
    final card = controller.dailyCard.value!;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            card.motivationEn,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.normal,
              height: 1.5,
            ),
          ),
          SizedBox(height: 8.h),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '- ${card.author ?? "Unknown"}',
              style: TextStyle(color: Colors.white, fontSize: 14.sp),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThoughtsInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Write it on the card',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            border: Border.all(color: const Color(0xFF374151)),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Stack(
            children: [
              Obx(
                () => MyTextField(
                  value: controller.userThought.value,
                  onChange: controller.updateThought,
                  maxLines: 4,
                  textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
                  hintText: 'Remark',
                  border: InputBorder.none,
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Icon(
                  Icons.edit_outlined,
                  color: const Color(0xFF6B7280),
                  size: 20.sp,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF6B7280)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const dashWidth = 5.0;
    const dashSpace = 3.0;

    double startX = 0;
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset((startX + dashWidth).clamp(0, size.width), 0),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
