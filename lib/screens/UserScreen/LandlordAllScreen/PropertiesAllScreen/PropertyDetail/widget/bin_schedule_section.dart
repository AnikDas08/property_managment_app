import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../widget/CustomDropdownField/custom_dropdown_field.dart';
import '../../../../../../widget/text/custom_text.dart';
import '../model/bin_schedule_model.dart';

class BinScheduleEditSection extends StatefulWidget {
  const BinScheduleEditSection({
    super.key,
    required this.bins,
    required this.onChanged,
  });

  final List<BinScheduleModel> bins;
  final VoidCallback onChanged;

  @override
  State<BinScheduleEditSection> createState() => _BinScheduleEditSectionState();
}

class _BinScheduleEditSectionState extends State<BinScheduleEditSection> {
  void _handleChanged() {
    setState(() {});
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.delete_outline_rounded,
              size: 16.sp,
              color: ConstColor.primaryColor,
            ),
            SizedBox(width: 6.w),
            CustomText(
              title: 'Bin Collection Schedule',
              textSize: 14.sp,
              fontWeight: FontWeight.w700,
              textColor: ConstColor.titleColor,
            ),
          ],
        ),
        SizedBox(height: 4.h),
        CustomText(
          title:
              'Set collection frequency and day for each bin. Smart reminders trigger 1 day before.',
          textSize: 11.sp,
          textColor: ConstColor.bodyColor,
          maxLine: 2,
        ),
        SizedBox(height: 10.h),
        ...widget.bins.map((bin) => _BinEditCard(bin: bin, onChanged: _handleChanged)),
      ],
    );
  }
}

class _BinEditCard extends StatelessWidget {
  const _BinEditCard({required this.bin, required this.onChanged});

  final BinScheduleModel bin;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final c = bin.type.color;
    final bg = bin.type.bgColor;
    final reminderDay = bin.reminderDayLabel;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: bin.type.borderColor, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28.r,
                height: 28.r,
                decoration: BoxDecoration(
                  color: bg,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.withAlpha(90)),
                ),
                child: Icon(Icons.delete_rounded, size: 15.sp, color: c),
              ),
              SizedBox(width: 8.w),
              CustomText(
                title: bin.type.label,
                textSize: 14.sp,
                fontWeight: FontWeight.w700,
                textColor: c,
              ),
              const Spacer(),
              if (bin.isConfigured && bin.reminderEnabled && reminderDay.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.notifications_active_outlined,
                          size: 11.sp, color: c),
                      SizedBox(width: 4.w),
                      CustomText(
                        title: '1d before: $reminderDay',
                        textSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        textColor: c,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: CustomDropdownField<String>(
                  label: 'Frequency',
                  value: BinScheduleModel.frequencyOptions.contains(bin.frequency)
                      ? bin.frequency
                      : null,
                  hintText: 'Select',
                  items: BinScheduleModel.frequencyOptions
                      .map(
                        (f) => DropdownMenuItem(
                          value: f,
                          child: CustomText(title: f, textSize: 13.sp),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    bin.frequency = v ?? '';
                    if (bin.frequency == 'Not set') {
                      bin.day = '';
                    }
                    onChanged();
                  },
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: CustomDropdownField<String>(
                  label: 'Day',
                  value: BinScheduleModel.dayOptions.contains(bin.day)
                      ? bin.day
                      : null,
                  hintText: 'Select',
                  items: BinScheduleModel.dayOptions
                      .map(
                        (d) => DropdownMenuItem(
                          value: d,
                          child: CustomText(title: d, textSize: 13.sp),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    bin.day = v ?? '';
                    onChanged();
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                title: 'Smart Reminder (1 day before)',
                textSize: 12.sp,
                fontWeight: FontWeight.w500,
                textColor: ConstColor.titleColor,
              ),
              Switch.adaptive(
                value: bin.reminderEnabled,
                activeTrackColor: c,
                onChanged: (val) {
                  bin.reminderEnabled = val;
                  onChanged();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BinScheduleViewSection extends StatelessWidget {
  const BinScheduleViewSection({
    super.key,
    required this.bins,
    this.onTap,
  });

  final List<BinScheduleModel> bins;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: ConstColor.titleColor.withAlpha(30)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  title: 'Bin Collection Schedule',
                  textSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  textColor: ConstColor.titleColor,
                ),
                if (onTap != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_outlined,
                        size: 14.sp,
                        color: ConstColor.primaryColor,
                      ),
                      SizedBox(width: 4.w),
                      CustomText(
                        title: 'Edit',
                        textSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        textColor: ConstColor.primaryColor,
                      ),
                    ],
                  ),
              ],
            ),
            SizedBox(height: 10.h),
            ...bins.asMap().entries.map((entry) {
              final bin = entry.value;
              final isLast = entry.key == bins.length - 1;
              final c = bin.type.color;
              final bg = bin.type.bgColor;
              final scheduleText = bin.isConfigured
                  ? '${bin.frequency} · ${bin.day}'
                  : 'Not configured';
              final remDay = bin.reminderDayLabel;

              return Container(
                margin: EdgeInsets.only(bottom: isLast ? 0 : 8.h),
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: bin.type.borderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 30.r,
                      height: 30.r,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: c.withAlpha(90)),
                      ),
                      child: Icon(Icons.delete_rounded, size: 16.sp, color: c),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            title: bin.type.label,
                            textSize: 13.sp,
                            fontWeight: FontWeight.w700,
                            textColor: c,
                          ),
                          SizedBox(height: 2.h),
                          CustomText(
                            title: scheduleText,
                            textSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            textColor: ConstColor.titleColor,
                          ),
                        ],
                      ),
                    ),
                    if (bin.isConfigured &&
                        bin.reminderEnabled &&
                        remDay.isNotEmpty)
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.alarm_on_rounded, size: 12.sp, color: c),
                            SizedBox(width: 4.w),
                            CustomText(
                              title: remDay,
                              textSize: 10.sp,
                              fontWeight: FontWeight.w600,
                              textColor: c,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

