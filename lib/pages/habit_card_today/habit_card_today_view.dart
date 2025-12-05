import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:habit_card/components/text_field.dart';
import 'package:habit_card/utils/index.dart';
import 'package:intl/intl.dart';
import 'habit_card_today_logic.dart';

class HabitCardTodayView extends GetView<HabitCardTodayLogic> {
  const HabitCardTodayView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Obx(
          () => Column(
            children: [
              _buildHeader(),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: controller.isDateScrollExpanded.value
                    ? _buildDateScrollBar()
                    : const SizedBox.shrink(),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.refresh,
                  backgroundColor: const Color(0xFF1C1C1E),
                  color: const Color(0xFF13ec37),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildSearchBar(),
                        SizedBox(height: 24.h),
                        if (controller.allTodayHabits.isEmpty &&
                            controller.pausedHabits.isEmpty)
                          _buildEmptyState()
                        else ...[
                          ..._buildHabitSections(),
                          if (controller.pausedHabits.isNotEmpty)
                            _buildPausedSection(),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 8.w),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => controller.selectDate(15),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: const Color(0xFFA1A1AA),
                  size: 22.sp,
                ),
                SizedBox(width: 4.w),
                Obx(
                  () => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('MMMM').format(controller.today.value),
                        style: TextStyle(
                          color: const Color(0xFFE4E4E7),
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        DateFormat('EEEE').format(controller.today.value),
                        style: TextStyle(
                          color: const Color(0xFFE4E4E7),
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: controller.toggleDateScroll,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(
                  () => Text(
                    DateFormat('MM/dd').format(controller.today.value),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Obx(
                  () => Icon(
                    controller.isDateScrollExpanded.value
                        ? Icons.arrow_drop_down
                        : Icons.arrow_drop_up,
                    color: Colors.white,
                    size: 26.sp,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => Get.toNamed(
              '/habit_card_daily_card',
              arguments: {'fromToday': controller.today.value},
            ),
            child: Row(
              children: [
                Icon(
                  Icons.card_giftcard,
                  color: const Color(0xFFA1A1AA),
                  size: 22.sp,
                ),
                SizedBox(width: 4.w),
                Obx(
                  () => Text(
                    '${controller.completedCount.value}/${controller.totalCount.value}',
                    style: TextStyle(
                      color: const Color(0xFFE4E4E7),
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateScrollBar() {
    return SizedBox(
      height: 64.h,
      child: ListView.builder(
        controller: controller.dateScrollController,
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        itemCount: 30,
        itemBuilder: (context, index) {
          final offset = index - 15;
          final date = DateTime.now().add(Duration(days: offset));
          final isSelected = controller.selectedDateIndex.value == index;
          final isToday = index == 15;

          return GestureDetector(
            onTap: () => controller.selectDate(index),
            child: Container(
              margin: EdgeInsets.only(right: 8.w),
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF13ec37).withOpacity(0.2)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isToday
                        ? 'TODAY'
                        : DateFormat('EEE').format(date).toUpperCase(),
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFF13ec37)
                          : const Color(0xFFA1A1AA),
                      fontSize: 10.sp,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFF13ec37)
                          : const Color(0xFFA1A1AA),
                      fontSize: 14.sp,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.only(left: 8.w, right: 8.h, top: 16.h),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48.h,
              decoration: BoxDecoration(
                color: const Color(0xFF27272A),
                border: Border.all(color: const Color(0xFF3F3F46)),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Icon(
                      Icons.search,
                      color: const Color(0xFFA1A1AA),
                      size: 24.sp,
                    ),
                  ),
                  Expanded(
                    child: Obx(
                      () => MyTextField(
                        value: controller.searchKeyword.value,
                        onChange: controller.onSearchChanged,
                        textStyle: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                        ),
                        hintText: 'Search habits...',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      margin: EdgeInsets.only(top: 80.h),
      padding: EdgeInsets.all(40.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_available,
            size: 80.sp,
            color: const Color(0xFF3F3F46),
          ),
          SizedBox(height: 16.h),
          Text(
            'No habits for today',
            style: TextStyle(
              color: const Color(0xFFA1A1AA),
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Add your first habit to get started',
            style: TextStyle(color: const Color(0xFF71717A), fontSize: 14.sp),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildHabitSections() {
    final sections = <Widget>[];

    for (var timePeriod in controller.timePeriods) {
      final habits = controller.habitsByTimePeriod[timePeriod] ?? [];
      if (habits.isNotEmpty) {
        sections.add(_buildHabitSection(timePeriod, habits));
      }
    }

    return sections;
  }

  Widget _buildHabitSection(String title, List habits) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      margin: EdgeInsets.only(bottom: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12.h),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 12.h,
              crossAxisSpacing: 12.w,
              childAspectRatio: 0.72,
            ),
            itemCount: habits.length,
            itemBuilder: (context, index) {
              final habit = habits[index];

              return Obx(() {
                final record = controller.checkInRecords[habit.id];
                final isCompleted = record?.status == 1;

                return FutureBuilder<int>(
                  future: controller.getConsecutiveDays(habit.id),
                  builder: (context, snapshot) {
                    final days = snapshot.data ?? 0;
                    return _buildHabitCard(
                      habit: habit,
                      days: days,
                      isCompleted: isCompleted,
                    );
                  },
                );
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHabitCard({
    required habit,
    required int days,
    bool isCompleted = false,
  }) {
    final challenge = controller.habitChallenges[habit.id];
    final hasChallenge = challenge != null;

    return GestureDetector(
      onTap: () => controller.handleHabitTap(habit),
      child: Opacity(
        opacity: 1.0,
        child: Column(
          children: [
            
            if (hasChallenge)
              Stack(
                alignment: Alignment.center,
                children: [
                  
                  SizedBox(
                    width: 56.w,
                    height: 56.h,
                    child: CircularProgressIndicator(
                      value: challenge.completedDays / challenge.targetDays,
                      strokeWidth: 3.w,
                      backgroundColor: Colors.grey.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _getChallengeColor(
                          challenge.completedDays / challenge.targetDays,
                        ),
                      ),
                    ),
                  ),
                  _AnimatedCircleBackground(
                    isCompleted: isCompleted,
                    child: Icon(
                      getHabitIcon(habit.icon),
                      size: 26.sp,
                      color: Colors.white,
                    ),
                  ),
                  
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      padding: EdgeInsets.all(2.w),
                      decoration: const BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                      ),
                      child: Text('⚡', style: TextStyle(fontSize: 10.sp)),
                    ),
                  ),
                ],
              )
            else
              _AnimatedCircleBackground(
                isCompleted: isCompleted,
                child: Icon(
                  getHabitIcon(habit.icon),
                  size: 26.sp,
                  color: Colors.white,
                ),
              ),
            SizedBox(height: 6.h),
            SizedBox(
              height: 30.h,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  habit.name,
                  style: TextStyle(
                    color: isCompleted ? Colors.white : const Color(0xFFA1A1AA),
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            
            if (hasChallenge)
              Text(
                '${challenge.completedDays}/${challenge.targetDays}',
                style: TextStyle(
                  color: Colors.orange,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                ),
              )
            else if (days > 0)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.whatshot, size: 12.sp, color: Colors.yellow),
                  SizedBox(width: 2.w),
                  Text(
                    '${days}d',
                    style: TextStyle(color: Colors.yellow, fontSize: 12.sp),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Color _getChallengeColor(double progress) {
    if (progress < 0.3) return Colors.orange;
    if (progress < 0.7) return Colors.blue;
    return Colors.green;
  }

  Widget _buildPausedSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('⏸', style: TextStyle(fontSize: 16.sp)),
              SizedBox(width: 6.w),
              Text(
                'Paused Habits',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ...controller.pausedHabits.map((habit) {
            final daysLeft = DateTime.parse(
              habit.pauseEndDate!,
            ).difference(DateTime.now()).inDays;
            return Container(
              margin: EdgeInsets.only(bottom: 8.h),
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.grey.withOpacity(0.3)),
              ),
              child: Opacity(
                opacity: 0.5,
                child: Row(
                  children: [
                    Container(
                      width: 40.w,
                      height: 40.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(
                        getHabitIcon(habit.icon),
                        size: 20.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.name,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Resume in $daysLeft days',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.yellow.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        'Paused',
                        style: TextStyle(
                          color: Colors.yellow.shade700,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFAB() {
    return GestureDetector(
      onTap: () async {
        final result = await Get.toNamed('/habit_card_new_habit');
        if (result == true) {
          controller.refresh();
        }
      },
      child: Container(
        width: 52.w,
        height: 52.h,
        decoration: BoxDecoration(
          color: const Color(0xFF13ec37),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF13ec37).withOpacity(0.3),
              blurRadius: 16,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Icon(Icons.add, color: const Color(0xFF102213), size: 32.sp),
      ),
    );
  }
}

class _AnimatedCircleBackground extends StatefulWidget {
  final bool isCompleted;
  final Widget child;

  const _AnimatedCircleBackground({
    required this.isCompleted,
    required this.child,
  });

  @override
  State<_AnimatedCircleBackground> createState() =>
      _AnimatedCircleBackgroundState();
}

class _AnimatedCircleBackgroundState extends State<_AnimatedCircleBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    if (widget.isCompleted) {
      _animationController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(_AnimatedCircleBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCompleted != oldWidget.isCompleted) {
      if (widget.isCompleted) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 52.w,
      height: 52.h,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Stack(
            children: [
              Container(
                width: 52.w,
                height: 52.h,
                decoration: const BoxDecoration(
                  color: Color(0xFF3F3F46),
                  shape: BoxShape.circle,
                ),
              ),

              ClipPath(
                clipper: _CircleClipper(),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: 52.w,
                    height: 52.h * _animation.value,
                    decoration: BoxDecoration(
                      color: const Color(0xFF13ec37).withOpacity(0.8),
                      shape: BoxShape.rectangle,
                    ),
                  ),
                ),
              ),

              Center(child: widget.child),
            ],
          );
        },
      ),
    );
  }
}

class _CircleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.addOval(
      Rect.fromCircle(
        center: Offset(size.width / 2, size.height / 2),
        radius: size.width / 2,
      ),
    );
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
