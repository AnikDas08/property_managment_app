import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../../widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';

class CertificateItem {
  final String title;
  final String fileName;

  CertificateItem({required this.title, required this.fileName});
}

class CertificatesController extends GetxController {
  final List<CertificateItem> certificates = [
    CertificateItem(title: "Public Liability Insurance", fileName: "liability-insurance-2026.pdf"),
  ].obs;

  final TextEditingController nameController = TextEditingController();
  final RxString selectedFileName = ''.obs;

  void showAddCertificateDialog() {
    nameController.clear();
    selectedFileName.value = '';
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Add Certificate", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text("Certificate Name", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  hintText: "e.g. Gas Safe Registration",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
              const SizedBox(height: 16),
              const Text("Attachment", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _openMediaPicker,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey.shade50,
                  ),
                  child: Obx(
                    () => Column(
                      children: [
                        const Icon(Icons.cloud_upload_outlined, color: Colors.blue, size: 28),
                        const SizedBox(height: 8),
                        Text(
                          selectedFileName.value.isNotEmpty
                              ? selectedFileName.value
                              : "Choose Document File",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text("PDF, PNG, JPG up to 10MB", style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveCertificate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("Save Certificate", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openMediaPicker() {
    MediaPickerBottomSheet.show(
      onGallery: () async {
        final XFile? file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
        if (file != null) {
          selectedFileName.value = file.name;
        }
      },
      onCamera: () async {
        final XFile? file = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 80);
        if (file != null) {
          selectedFileName.value = file.name;
        }
      },
    );
  }

  void _saveCertificate() {
    if (nameController.text.isNotEmpty) {
      certificates.add(CertificateItem(title: nameController.text, fileName: "new-document.pdf"));
      Get.back(); // close dialog
      Get.snackbar("Success", "Certificate saved successfully", snackPosition: SnackPosition.BOTTOM);
    }
  }

  void viewCertificate(CertificateItem item) {
    Get.snackbar("View", "Viewing ${item.fileName}", snackPosition: SnackPosition.BOTTOM);
  }

  void deleteCertificate(CertificateItem item) {
    certificates.remove(item);
  }

  @override
  void onClose() {
    nameController.dispose();
    super.onClose();
  }
}
