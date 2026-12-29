// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/conduct_inspection_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../constant/const_color.dart';
import '../../../../../../widget/AppImage/app_image.dart';
import '../../../../../../widget/CustomDropdownField/custom_dropdown_field.dart';
import '../../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../../widget/CustomTextFormField/custom_text_form_field.dart';
import '../../../../../../widget/GlobalAppBar/global_app_bar.dart';
import '../../../../../../widget/text/custom_text.dart';
import 'controller/inspections_controller.dart';
import 'model/inspection_model.dart';

class ConductInspectionScreen extends StatelessWidget {
  const ConductInspectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InspectionsController());
    return Scaffold(
      backgroundColor: ConstColor.screenBackground,
      appBar: GlobalAppBar(title: 'Conduct Inspection'),
      body: Obx(
        () => ListView(
          padding: EdgeInsets.all(16.r),
          children: [
            // ── Flat / Area ──
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.apartment_rounded, size: 16.sp, color: ConstColor.titleColor),
                      SizedBox(width: 6.w),
                      CustomText(
                        title: 'Select Flat / Area',
                        textSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        textColor: ConstColor.titleColor,
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  CustomDropdownField<InspectionAreaOption>(
                    value: controller.selectedArea.value,
                    items: controller.areaOptions
                        .map((a) => DropdownMenuItem(
                              value: a,
                              child: CustomText(title: a.label, textSize: 14.sp),
                            ))
                        .toList(),
                    onChanged: controller.selectArea,
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),

            // ── Room checklist ──
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            title: 'ROOM CHECKLIST',
                            textSize: 10.sp,
                            fontWeight: FontWeight.w600,
                            textColor: ConstColor.bodyColor,
                            letterSpacing: 0.4,
                          ),
                          CustomText(
                            title: '${controller.checkedCount} of ${controller.checklist.length} Checked',
                            textSize: 11.sp,
                            textColor: ConstColor.bodyColor,
                          ),
                        ],
                      ),
                      if (controller.checklist.isNotEmpty)
                        GestureDetector(
                          onTap: controller.markAllPass,
                          child: CustomText(
                            title: 'Mark All Pass',
                            textSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            textColor: ConstColor.contractorIconColor,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  if (controller.isLoadingRooms.value)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      child: const Center(child: CircularProgressIndicator()),
                    )
                  else ...[
                    if (controller.checklist.isEmpty)
                      Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: CustomText(
                          title: controller.selectedArea.value?.isCommunal == true
                              ? 'Add the areas you are inspecting (e.g. Stairs, Lobby).'
                              : 'No rooms found in this flat\'s Inventory. Add rooms to inspect.',
                          textSize: 12.sp,
                          textColor: ConstColor.bodyColor,
                          maxLine: 2,
                        ),
                      ),
                    ...List.generate(controller.checklist.length, (index) {
                      return _RoomRow(
                        key: ValueKey('room-$index-${controller.checklist[index].roomName}'),
                        index: index,
                        room: controller.checklist[index],
                        controller: controller,
                      );
                    }),
                    SizedBox(height: 10.h),
                    GestureDetector(
                      onTap: () => _showAddRoomDialog(controller),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_rounded, size: 16.sp, color: ConstColor.primaryColor),
                          SizedBox(width: 4.w),
                          CustomText(
                            title: 'Add room',
                            textSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            textColor: ConstColor.primaryColor,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 16.h),

            // ── Photos & notes ──
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                        title: 'PHOTOS & NOTES',
                        textSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        textColor: ConstColor.bodyColor,
                        letterSpacing: 0.4,
                      ),
                      CustomText(
                        title: '${controller.attachedPhotos.length} attached',
                        textSize: 11.sp,
                        textColor: ConstColor.bodyColor,
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  if (controller.attachedPhotos.isNotEmpty) ...[
                    SizedBox(
                      height: 72.r,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: controller.attachedPhotos.length,
                        separatorBuilder: (_, _) => SizedBox(width: 8.w),
                        itemBuilder: (context, i) => ClipRRect(
                          borderRadius: BorderRadius.circular(10.r),
                          child: Stack(
                            children: [
                              AppImage(
                                filePath: controller.attachedPhotos[i],
                                width: 72.r,
                                height: 72.r,
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                top: 3.r,
                                right: 3.r,
                                child: GestureDetector(
                                  onTap: () => controller.removePhoto(i),
                                  child: CircleAvatar(
                                    radius: 10.r,
                                    backgroundColor: Colors.black54,
                                    child: Icon(Icons.close_rounded, size: 12.sp, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                  ],
                  GestureDetector(
                    onTap: controller.addPhoto,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        border: Border.all(color: ConstColor.dividerColor),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.camera_alt_outlined, size: 14.sp, color: ConstColor.primaryColor),
                          SizedBox(width: 6.w),
                          CustomText(
                            title: 'Add Photo',
                            textSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            textColor: ConstColor.primaryColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  CustomTextFormField(
                    fromTitle: 'Notes',
                    textController: controller.notesController,
                    hintText: CustomText(
                      title: 'Record inspector observations or tenant feedback...',
                      textColor: ConstColor.bodyColor,
                      textSize: 14.sp,
                    ),
                    maxLine: 3,
                    minLines: 3,
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            CustomElevatedButton(
              onPressed: controller.isSaving.value || controller.isLoadingRooms.value
                  ? null
                  : controller.saveInspectionReport,
              icon: Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 18.sp),
              child: CustomText(
                title: controller.isSaving.value ? 'Saving…' : 'Save Inspection Report',
                textColor: Colors.white,
                textSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddRoomDialog(InspectionsController controller) async {
    final name = await Get.dialog<String>(const _AddRoomDialog());
    if (name != null) controller.addRoom(name);
  }
}

/// Owns its TextEditingController and disposes it in [dispose], i.e. only after
/// the dialog's close animation has finished (disposing it earlier caused
/// "_dependents.isEmpty" assertion errors).
class _AddRoomDialog extends StatefulWidget {
  const _AddRoomDialog();

  @override
  State<_AddRoomDialog> createState() => _AddRoomDialogState();
}

class _AddRoomDialogState extends State<_AddRoomDialog> {
  final _input = TextEditingController();

  void _submit() {
    final name = _input.text.trim();
    FocusScope.of(context).unfocus();
    Get.back(result: name.isEmpty ? null : name);
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: CustomText(title: 'Add room', textSize: 15.sp, fontWeight: FontWeight.w700),
      content: TextField(
        controller: _input,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'e.g. Kitchen, Stairs'),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
        TextButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}

class _RoomRow extends StatelessWidget {
  const _RoomRow({super.key, required this.index, required this.room, required this.controller});

  final int index;
  final RoomChecklistItemModel room;
  final InspectionsController controller;

  @override
  Widget build(BuildContext context) {
    final isDefect = room.status == RoomCheckStatus.defect;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (index > 0)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: Divider(color: ConstColor.dividerColor, height: 1),
          ),
        Row(
          children: [
            Icon(room.icon, size: 18.sp, color: ConstColor.bodyColor),
            SizedBox(width: 8.w),
            Expanded(
              child: GestureDetector(
                // Long-press removes a room added by mistake.
                onLongPress: () => controller.removeRoom(index),
                child: CustomText(
                  title: room.roomName,
                  textSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  textColor: ConstColor.titleColor,
                ),
              ),
            ),
            _StatusPill(
              label: 'Pass',
              isSelected: room.status == RoomCheckStatus.pass,
              color: ConstColor.tenantIconColor,
              onTap: () => controller.setRoomStatus(index, RoomCheckStatus.pass),
            ),
            SizedBox(width: 6.w),
            _StatusPill(
              label: 'Fair',
              isSelected: room.status == RoomCheckStatus.fair,
              color: ConstColor.contractorIconColor,
              onTap: () => controller.setRoomStatus(index, RoomCheckStatus.fair),
            ),
            SizedBox(width: 6.w),
            _StatusPill(
              label: 'Defect',
              isSelected: isDefect,
              color: ConstColor.errorColor,
              onTap: () => controller.setRoomStatus(index, RoomCheckStatus.defect),
            ),
          ],
        ),
        if (isDefect) ...[
          SizedBox(height: 8.h),
          Container(
            padding: EdgeInsets.all(10.r),
            decoration: BoxDecoration(
              color: ConstColor.errorBg,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  initialValue: room.defectNotes,
                  onChanged: (v) => controller.setDefectNote(index, v),
                  maxLines: 2,
                  minLines: 1,
                  style: TextStyle(fontSize: 12.sp, color: ConstColor.titleColor),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'Describe the defect (optional)',
                    hintStyle: TextStyle(fontSize: 12.sp, color: ConstColor.bodyColor),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                Align(
                  alignment: Alignment.centerRight,
                  child: room.repairLogged
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle_rounded, size: 14.sp, color: ConstColor.tenantIconColor),
                            SizedBox(width: 4.w),
                            CustomText(
                              title: 'Repair logged',
                              textSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              textColor: ConstColor.tenantIconColor,
                            ),
                          ],
                        )
                      : GestureDetector(
                          onTap: () => controller.logRepairForDefect(index),
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                            decoration: BoxDecoration(
                              color: ConstColor.errorColor,
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: CustomText(
                              title: '+ Log Repair',
                              textSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              textColor: Colors.white,
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: ConstColor.titleColor.withAlpha(30)),
      ),
      child: child,
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: isSelected ? color.withAlpha(30) : Colors.white,
          border: Border.all(color: isSelected ? color : ConstColor.dividerColor),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: CustomText(
          title: label,
          textSize: 11.sp,
          fontWeight: FontWeight.w600,
          textColor: isSelected ? color : ConstColor.bodyColor,
        ),
      ),
    );
  }
}
