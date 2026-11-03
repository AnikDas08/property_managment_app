// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/dialog/inventory_dialogs.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../../constant/const_color.dart';
import '../../../../../../../constant/const_string.dart';
import '../../../../../../../widget/AppImage/app_image.dart';
import '../../../../../../../widget/ConfirmActionDialog/confirm_action_dialog.dart';
import '../../../../../../../widget/CustomDateField/custom_date_field.dart';
import '../../../../../../../widget/CustomDropdownField/custom_dropdown_field.dart';
import '../../../../../../../widget/CustomElevatedButton/custom_elevated_button.dart';
import '../../../../../../../widget/CustomTextFormField/custom_text_form_field.dart';
import '../../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../../../../../widget/text/custom_text.dart';
import '../controller/inventory_controller.dart';
import '../model/asset_record_model.dart';
import '../model/inventory_model.dart';

class InventoryDialogs {
  static void showRoomForm(InventoryController controller, {RoomModel? room}) {
    room != null ? controller.startEditRoom(room) : controller.startAddRoom();
    Get.dialog(
      Obx(
        () => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            title: room != null
                                ? ConstString.editRoom
                                : ConstString.addRoom,
                            textSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            textColor: ConstColor.titleColor,
                          ),
                          if (room == null)
                            CustomText(
                              title: ConstString.addRoomSubtitle,
                              textSize: 11.sp,
                              textColor: ConstColor.bodyColor,
                            ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: Get.back,
                      child: Container(
                        width: 32.r,
                        height: 32.r,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF2F5F8),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18.sp,
                          color: ConstColor.titleColor,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 18.h),
                CustomDropdownField<FlatFilterModel>(
                  label: ConstString.selectFlat,
                  value: controller.formSelectedFlat.value,
                  hintText: ConstString.selectFlat,
                  items: controller.flatFilters
                      .map(
                        (f) => DropdownMenuItem(
                          value: f,
                          child: CustomText(title: f.label, textSize: 14.sp),
                        ),
                      )
                      .toList(),
                  onChanged: (f) => controller.formSelectedFlat.value = f,
                ),
                SizedBox(height: 12.h),
                CustomTextFormField(
                  fromTitle: ConstString.roomNameLabel,
                  textController: controller.roomNameController,
                  hintText: CustomText(
                    title: ConstString.roomNameHint,
                    textColor: ConstColor.bodyColor,
                    textSize: 12.sp,
                  ),
                ),
                SizedBox(height: 12.h),
                CustomTextFormField(
                  fromTitle: ConstString.roomSizeOptional,
                  textController: controller.roomSizeController,
                  keyboardType: TextInputType.number,
                  numeric: true,
                  hintText: CustomText(
                    title: ConstString.roomSizeHint,
                    textColor: ConstColor.bodyColor,
                    textSize: 12.sp,
                  ),
                ),
                SizedBox(height: 20.h),
                CustomElevatedButton(
                  onPressed: () async {
                    if (controller.isSavingRoom.value) return;
                    final message = await controller.saveRoom();
                    if (message == null) return;
                    Get.back();
                    AppSnackBar.success(message);
                  },
                  child: CustomText(
                    title: controller.isSavingRoom.value
                        ? 'Saving...'
                        : (room != null
                            ? ConstString.saveChanges
                            : ConstString.addRoom),
                    textColor: Colors.white,
                    textSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void showItemForm(
    InventoryController controller, {
    InventoryItemModel? item,
  }) {
    item != null ? controller.startEditItem(item) : controller.startAddItem();
    Get.dialog(
      Obx(
        () => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 0.85.sh),
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16.r),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              title: item != null
                                  ? ConstString.editItem
                                  : ConstString.addItem,
                              textSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              textColor: ConstColor.titleColor,
                            ),
                            CustomText(
                              title: item != null
                                  ? ConstString.editItemSubtitle
                                  : ConstString.addItemSubtitle,
                              textSize: 11.sp,
                              textColor: ConstColor.bodyColor,
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: Get.back,
                        child: Container(
                          width: 32.r,
                          height: 32.r,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF2F5F8),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            size: 18.sp,
                            color: ConstColor.titleColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18.h),
                  CustomTextFormField(
                    fromTitle: item != null
                        ? ConstString.itemNameLabel
                        : ConstString.itemFixtureNameLabel,
                    textController: controller.itemNameController,
                    hintText: CustomText(
                      title: ConstString.itemFixtureNameHint,
                      textColor: ConstColor.bodyColor,
                      textSize: 14.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  CustomTextFormField(
                    fromTitle: ConstString.quantity,
                    textController: controller.itemQuantityController,
                    keyboardType: TextInputType.number,
                    numeric: true,
                    hintText: CustomText(
                      title: '1',
                      textColor: ConstColor.bodyColor,
                      textSize: 14.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  CustomDropdownField<String>(
                    label: 'Condition',
                    value: controller.itemCondition.value,
                    hintText: 'Select condition',
                    items: InventoryController.itemConditions
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: CustomText(
                              title: c[0].toUpperCase() + c.substring(1),
                              textSize: 14.sp,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) controller.itemCondition.value = v;
                    },
                  ),
                  SizedBox(height: 12.h),
                  CustomDateField(
                    label: ConstString.datePurchased,
                    date: controller.itemPurchasedDate.value,
                    onTap: () => controller.pickItemDate(
                      Get.context!,
                      controller.itemPurchasedDate,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  CustomDateField(
                    label: 'Warranty Expiry',
                    date: controller.itemWarrantyExpiry.value,
                    onTap: () => controller.pickItemDate(
                      Get.context!,
                      controller.itemWarrantyExpiry,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  CustomText(
                    title: ConstString.photoLabel,
                    textSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    textColor: ConstColor.titleColor,
                  ),
                  SizedBox(height: 8.h),
                  GestureDetector(
                    onTap: controller.pickItemPhoto,
                    child: Container(
                      width: double.infinity,
                      height: 100.h,
                      decoration: BoxDecoration(
                        border: Border.all(color: ConstColor.dividerColor),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: controller.itemPhotoPath.value != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12.r),
                              child: SizedBox(
                                width: double.infinity,
                                height: 100.h,
                                child: AppImage(
                                  path: controller.itemPhotoPath.value,
                                  width: double.infinity,
                                  height: 100.h,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.camera_alt_outlined,
                                  color: ConstColor.primaryColor,
                                  size: 22.sp,
                                ),
                                SizedBox(height: 4.h),
                                CustomText(
                                  title: ConstString.tapToAddPhoto,
                                  textSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  textColor: ConstColor.primaryColor,
                                ),
                              ],
                            ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  CustomElevatedButton(
                    onPressed: () async {
                      if (controller.isSavingItem.value) return;
                      final message = await controller.saveItem();
                      if (message == null) return;
                      Get.back();
                      AppSnackBar.success(message);
                    },
                    icon: item == null
                        ? Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size: 18.sp,
                          )
                        : null,
                    child: CustomText(
                      title: controller.isSavingItem.value
                          ? 'Saving...'
                          : (item != null
                              ? ConstString.saveChanges
                              : ConstString.addItem),
                      textColor: Colors.white,
                      textSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void confirmDeleteRoom(InventoryController controller, String id) {
    ConfirmActionDialog.show(
      title: ConstString.deleteProperty.replaceAll('property', 'room'),
      message: 'Remove this room and all its items? This cannot be undone.',
      confirmLabel: ConstString.delete,
      onConfirm: () => controller.deleteRoom(id),
    );
  }

  static void confirmDeleteItem(InventoryController controller, String id) {
    ConfirmActionDialog.show(
      title: 'Delete Item',
      message: 'Remove this item from the checklist? This cannot be undone.',
      confirmLabel: ConstString.delete,
      onConfirm: () => controller.deleteItem(id),
    );
  }
}
