// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/tenant_notes_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../constant/const_string.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import '../controller/property_detail_controller.dart';
import '../model/property_detail_model.dart';

class TenantNotesScreen extends GetView<PropertyDetailController> {
  const TenantNotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(
        title: ConstString.notes,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 6.w),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: controller.openEditNotesFromAppBar,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: ConstColor.dividerColor),
                    ),
                    child: CustomText(
                      title: ConstString.edit,
                      textSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      textColor: ConstColor.titleColor,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                GestureDetector(
                  onTap: controller.openAddNote,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: ConstColor.primaryColor,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: CustomText(
                      title: ConstString.addLabel,
                      textSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      textColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          final loading = controller.isLoadingTenantNotes.value;
          final notes = controller.tenantNotesRx;

          if (loading) {
            return const Center(
              child: CircularProgressIndicator(
                color: ConstColor.primaryColor,
              ),
            );
          }

          if (notes.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 28.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 28.r,
                      backgroundColor: ConstColor.infoBg,
                      child: Icon(
                        Icons.sticky_note_2_outlined,
                        size: 28.sp,
                        color: ConstColor.primaryColor,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    CustomText(
                      title: 'No notes available',
                      textSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      textColor: ConstColor.titleColor,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8.h),
                    CustomText(
                      title:
                          'There are no notes for this tenant yet. Create one to keep private reminders and updates.',
                      textSize: 13.sp,
                      textColor: ConstColor.bodyColor,
                      textAlign: TextAlign.center,
                      maxLine: 3,
                    ),
                    SizedBox(height: 20.h),
                    GestureDetector(
                      onTap: controller.openAddNote,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 12.h,
                        ),
                        decoration: BoxDecoration(
                          color: ConstColor.primaryColor,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: CustomText(
                          title: 'Create note',
                          textSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          textColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            color: ConstColor.primaryColor,
            onRefresh: controller.fetchTenantNotes,
            child: ListView.separated(
              padding: EdgeInsets.all(16.r),
              itemCount: notes.length,
              separatorBuilder: (_, index) => SizedBox(height: 10.h),
              itemBuilder: (context, index) => _NoteTile(
                data: notes[index],
                onEdit: () => controller.openEditNote(notes[index]),
                onDelete: () => controller.confirmDeleteNote(notes[index].id),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _NoteTile extends StatelessWidget {
  const _NoteTile({
    required this.data,
    required this.onEdit,
    required this.onDelete,
  });

  final TenantNoteModel data;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: ConstColor.titleColor.withAlpha(30)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  title: data.text,
                  textSize: 13.sp,
                  textColor: ConstColor.titleColor,
                  maxLine: 6,
                ),
                SizedBox(height: 4.h),
                CustomText(
                  title: data.dateLabel.isEmpty
                      ? data.authorLabel
                      : '${data.dateLabel} · ${data.authorLabel}',
                  textSize: 11.sp,
                  textColor: ConstColor.bodyColor,
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            color: Colors.white,
            surfaceTintColor: Colors.white,
            icon: Icon(
              Icons.more_vert_rounded,
              size: 18.sp,
              color: ConstColor.bodyColor,
            ),
            onSelected: (v) {
              if (v == 'edit') onEdit();
              if (v == 'delete') onDelete();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 16.sp),
                    SizedBox(width: 8.w),
                    CustomText(title: ConstString.edit, textSize: 13.sp),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 16.sp,
                      color: ConstColor.errorColor,
                    ),
                    SizedBox(width: 8.w),
                    CustomText(
                      title: ConstString.delete,
                      textSize: 13.sp,
                      textColor: ConstColor.errorColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
