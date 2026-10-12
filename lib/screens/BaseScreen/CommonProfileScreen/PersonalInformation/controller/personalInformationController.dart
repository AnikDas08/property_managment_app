import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../utils/app_role.dart';
import '../../../../../utils/log_print.dart';
import '../../../../../widget/app_snack_bar/app_snack_bar.dart';
// TODO: verify this path — the Media Picker file location wasn't included in the shared files.
import '../../../../../widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';

enum ProfileFieldType { text, email, phone, date, document }

/// One row of the form. Each role gets its own list in [PersonalInformationController].
class ProfileFieldModel {
  final String key;
  final String label;
  final ProfileFieldType type;
  final bool required;

  const ProfileFieldModel(
      this.key,
      this.label, {
        this.type = ProfileFieldType.text,
        this.required = true,
      });
}

class PersonalInformationController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  // ─── Role-based form definition ───
  late final List<ProfileFieldModel> fields = _fieldsFor(selectedUserRole);

  // One TextEditingController per text-like field (document has none).
  final Map<String, TextEditingController> textControllers = {};

  // ─── Reactive state (only what the UI must rebuild for) ───
  final Rxn<File> avatarFile = Rxn<File>();
  final Rxn<File> documentFile = Rxn<File>();
  final RxnString documentName = RxnString();
  final RxBool documentError = false.obs;
  final RxBool isSaving = false.obs;

  // TODO: set from the user model / API once available.
  String? avatarUrl;

  DateTime? _dobValue;

  // ─── Field definitions ───
  static const _email = ProfileFieldModel('email', 'Email', type: ProfileFieldType.email);
  static const _phone = ProfileFieldModel('phone', 'Phone', type: ProfileFieldType.phone);
  static const _dob = ProfileFieldModel('dob', 'Date of Birth', type: ProfileFieldType.date);
  static const _nid = ProfileFieldModel('nid', 'NID number');
  static const _idDocument = ProfileFieldModel('idDocument', 'ID document', type: ProfileFieldType.document);
  static const _emergencyPhone = ProfileFieldModel('emergencyPhone', 'Emergency phone', type: ProfileFieldType.phone);




  List<ProfileFieldModel> _fieldsFor(AppUserType role) {
    switch (role) {
      case AppUserType.landlord:
        return const [
          ProfileFieldModel('fullName', 'First Name'),
          _email,
          _phone,
          ProfileFieldModel('address', 'Address'),
        ];
      case AppUserType.tenant:
        return const [
          ProfileFieldModel('fullName', 'Full Name'),
          _dob,
          _nid,
          _idDocument,
          _email,
          _phone,
          _emergencyPhone,
          ProfileFieldModel('address', 'Home address', required: false),
        ];
      case AppUserType.contractor:
        return const [
          ProfileFieldModel('fullName', 'Full Name'),
          _dob,
          _nid,
          _idDocument,
          _email,
          _phone,
          ProfileFieldModel('companyName', 'Company Name'),
          _emergencyPhone,
        ];
    }
  }

  // TODO: replace with the real profile from the API (Dio) for the logged-in user.
  Map<String, String> _initialValuesFor(AppUserType role) {
    switch (role) {
      case AppUserType.landlord:
        return {
          'fullName': 'Sazad Chowdhury',
          'email': 'zeqi@mailinator.com',
          'phone': '+44 7700 900123',
          'address': '14 Oakwood Drive, London, SW1A 2AA',
        };
      case AppUserType.tenant:
        return {
          'fullName': 'Sarah Johnson',
          'nid': '4859217360',
          'idDocument': 'NID Proof.jpg',
          'email': 'sarah.j@email.com',
          'phone': '+44 7700 900456',
          'emergencyPhone': '+44 7700 900789',
        };
      case AppUserType.contractor:
        return {
          'fullName': 'Mike Thompson',
          'nid': '4859217360',
          'idDocument': 'NID Proof.jpg',
          'email': 'sarah.j@email.com',
          'phone': '+44 7700 900456',
          'companyName': 'Plumber Pro Ltd',
          'emergencyPhone': '+44 7700 900789',
        };
    }
  }

  // ─── Lifecycle ───
  @override
  void onInit() {
    final initial = _initialValuesFor(selectedUserRole);
    for (final field in fields) {
      if (field.type == ProfileFieldType.document) {
        documentName.value = initial[field.key];
      } else {
        textControllers[field.key] = TextEditingController(text: initial[field.key] ?? '');
      }
    }
    super.onInit();
  }

  @override
  void onClose() {
    for (final c in textControllers.values) {
      c.dispose();
    }
    super.onClose();
  }

  // ─── Validation ───
  String? validate(ProfileFieldModel field, String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return field.required ? 'This field is required' : null;

    switch (field.type) {
      case ProfileFieldType.email:
        return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)
            ? null
            : 'Enter a valid email address';
      case ProfileFieldType.phone:
        final digits = v.replaceAll(RegExp(r'\D'), '');
        final validChars = RegExp(r'^[+\d\s\-()]+$').hasMatch(v);
        return (validChars && digits.length >= 7 && digits.length <= 15)
            ? null
            : 'Enter a valid phone number';
      default:
        return null;
    }
  }

  // ─── Pickers (via the shared MediaPickerBottomSheet) ───
  void pickAvatar() {
    MediaPickerBottomSheet.show(
      onGallery: () => _pickImage(ImageSource.gallery, forAvatar: true),
      onCamera: () => _pickImage(ImageSource.camera, forAvatar: true),
    );
  }

  void pickDocument() {
    MediaPickerBottomSheet.show(
      onGallery: () => _pickImage(ImageSource.gallery, forAvatar: false),
      onCamera: () => _pickImage(ImageSource.camera, forAvatar: false),
    );
  }

  Future<void> _pickImage(ImageSource source, {required bool forAvatar}) async {
    try {
      final XFile? picked = await _picker.pickImage(source: source, imageQuality: 80);
      if (picked == null) return;

      if (forAvatar) {
        avatarFile.value = File(picked.path);
      } else {
        documentFile.value = File(picked.path);
        documentName.value = picked.name;
        documentError.value = false;
      }
    } catch (e) {
      errorLog("_pickImage", e);
      AppSnackBar.message("Couldn't open the selected source");
    }
  }

  Future<void> pickDate(ProfileFieldModel field) async {
    final context = Get.context;
    final textController = textControllers[field.key];
    if (context == null || textController == null) return;

    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dobValue ?? DateTime(now.year - 25),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked == null) return;

    _dobValue = picked;
    textController.text =
    '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
  }

  // ─── Save ───
  /// Text values keyed by field key — send this (plus avatarFile / documentFile) to the API.
  Map<String, String> get formValues => {
    for (final e in textControllers.entries) e.key: e.value.text.trim(),
  };

  Future<void> onSave() async {
    if (isSaving.value) return;
    FocusManager.instance.primaryFocus?.unfocus();

    final formOk = formKey.currentState?.validate() ?? false;
    final documentMissing = fields.any(
          (f) => f.type == ProfileFieldType.document && f.required && documentName.value == null,
    );
    documentError.value = documentMissing;
    if (!formOk || documentMissing) return;

    isSaving.value = true;
    try {
      await Future.delayed(const Duration(seconds: 2)); // TODO: replace with Dio API call (formValues)
      isSaving.value = false;
      AppSnackBar.message("Profile updated successfully");
      Get.back();
    } catch (e) {
      isSaving.value = false;
      errorLog("onSave", e);
    }
  }
}