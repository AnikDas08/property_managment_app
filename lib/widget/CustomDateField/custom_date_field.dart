// lib/common_widget/datefield/custom_date_field.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constant/const_color.dart';
import '../../utils/date_input_formatter.dart';
import '../CustomTextFormField/custom_text_form_field.dart';
import '../text/custom_text.dart';

class CustomDateField extends StatefulWidget {
  const CustomDateField({
    super.key,
    this.label,
    required this.date,
    this.onTap,
    this.onDateChanged,
    this.hintText = 'DD/MM/YYYY',
    this.backgroundColor,
  });

  final String? label;
  final DateTime? date;
  final VoidCallback? onTap;
  final ValueChanged<DateTime?>? onDateChanged;
  final String hintText;
  final Color? backgroundColor;

  @override
  State<CustomDateField> createState() => _CustomDateFieldState();
}

class _CustomDateFieldState extends State<CustomDateField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.date != null ? DateInputFormatter.formatDisplay(widget.date!) : '',
    );
  }

  @override
  void didUpdateWidget(covariant CustomDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.date != oldWidget.date) {
      final parsedCurrent = DateInputFormatter.tryParse(_controller.text);
      if (widget.date == null && parsedCurrent != null) {
        _controller.clear();
      } else if (widget.date != null && parsedCurrent != widget.date) {
        final formatted = DateInputFormatter.formatDisplay(widget.date!);
        _controller.value = TextEditingValue(
          text: formatted,
          selection: TextSelection.collapsed(offset: formatted.length),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onDateChanged != null) {
      return CustomTextFormField(
        fromTitle: widget.label ?? '',
        textController: _controller,
        backgroundColor: widget.backgroundColor,
        keyboardType: TextInputType.datetime,
        numeric: true,
        inputFormatters: [DateInputFormatter()],
        onChanged: (v) => widget.onDateChanged!(DateInputFormatter.tryParse(v)),
        hintText: CustomText(
          title: widget.hintText,
          textColor: ConstColor.bodyColor,
          textSize: 14.sp,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          Padding(
            padding: EdgeInsets.only(bottom: 6.h),
            child: CustomText(
              title: widget.label!,
              textSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        GestureDetector(
          onTap: widget.onTap,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: widget.backgroundColor ?? Colors.white,
              border: Border.all(color: ConstColor.dividerColor),
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  title: widget.date != null
                      ? DateInputFormatter.formatDisplay(widget.date!)
                      : widget.hintText,
                  textSize: 14.sp,
                  textColor: widget.date != null
                      ? ConstColor.titleColor
                      : ConstColor.bodyColor,
                ),
                Icon(
                  Icons.calendar_today_outlined,
                  size: 16.sp,
                  color: ConstColor.bodyColor,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}