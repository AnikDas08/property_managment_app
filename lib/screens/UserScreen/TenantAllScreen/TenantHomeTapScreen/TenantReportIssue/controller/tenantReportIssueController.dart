import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';
import 'package:imusa04_landlord_app/widget/app_snack_bar/app_snack_bar.dart';

class TenantReportIssueController extends GetxController {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  final RxString selectedIssueType = ConstString.issueTypeHandyman.obs;
  final RxInt selectedPriorityIndex = 1.obs; // 0: Low, 1: Medium, 2: High

  final RxList<String> mediaPaths = <String>[].obs;
  final ImagePicker _picker = ImagePicker();

  final List<String> issueTypeOptions = const [
    ConstString.issueTypePlumber,
    ConstString.issueTypeHeating,
    ConstString.issueTypeElectrician,
    ConstString.issueTypeHandyman,
    ConstString.issueTypeRoofer,
    ConstString.issueTypeCarpenter,
    ConstString.issueTypeDecorator,
  ];

  void onIssueTypeChanged(String? newValue) {
    if (newValue != null) {
      selectedIssueType.value = newValue;
    }
  }

  void onPriorityChanged(int index) {
    selectedPriorityIndex.value = index;
  }

  Future<void> onAddMediaTap() async {
    await MediaPickerBottomSheet.show(
      onCamera: () async {
        try {
          final XFile? file = await _picker.pickImage(
            source: ImageSource.camera,
            imageQuality: 80,
          );
          if (file != null && file.path.isNotEmpty) {
            mediaPaths.add(file.path);
          }
        } catch (e) {
          AppSnackBar.error('Failed to open camera');
        }
      },
      onGallery: () async {
        try {
          final List<XFile> files = await _picker.pickMultipleMedia(
            imageQuality: 80,
          );
          if (files.isNotEmpty) {
            for (final file in files) {
              if (file.path.isNotEmpty) {
                mediaPaths.add(file.path);
              }
            }
          } else {
            final XFile? file = await _picker.pickMedia(
              imageQuality: 80,
            );
            if (file != null && file.path.isNotEmpty) {
              mediaPaths.add(file.path);
            }
          }
        } catch (e) {
          try {
            final XFile? file = await _picker.pickImage(
              source: ImageSource.gallery,
              imageQuality: 80,
            );
            if (file != null && file.path.isNotEmpty) {
              mediaPaths.add(file.path);
            }
          } catch (_) {
            AppSnackBar.error('Failed to open gallery');
          }
        }
      },
    );
  }

  void onRemoveMedia(int index) {
    if (index >= 0 && index < mediaPaths.length) {
      mediaPaths.removeAt(index);
    }
  }

  void onSubmitIssue() {
    if (titleController.text.trim().isEmpty) {
      AppSnackBar.error('Please enter issue title');
      return;
    }
    if (descriptionController.text.trim().isEmpty) {
      AppSnackBar.error('Please enter issue description');
      return;
    }

    Get.back();
    AppSnackBar.success('Maintenance issue submitted successfully');
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    super.onClose();
  }
}
