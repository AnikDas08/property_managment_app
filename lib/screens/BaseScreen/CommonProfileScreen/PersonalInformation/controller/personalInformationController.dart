import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../constant/app_api_url.dart';
import '../../../../../service/api/api_service.dart';
import '../../../../../utils/app_role.dart';
import '../../../../../utils/log_print.dart';
import '../../../../../widget/MediaPickerBottomSheet/media_picker_bottom_sheet.dart';
import '../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../../UserScreen/LandlordAllScreen/DrawerAllScreen/Drawer/controller/app_drawer_controller.dart';
import '../../../../UserScreen/TenantAllScreen/TenantDrawerAllScreen/TenantDrawer/Controller/tenant_drawer_controller.dart';
import '../../../../UserScreen/ContrutorAllScreen/ContractorDrawerAllScreen/ContractorDrawer/Controller/contractor_drawer_controller.dart';
import '../../../ProfileAllScreen/Controller/profile_screen_controller.dart';

enum ProfileFieldType { text, email, phone, date, document }

/// One row of the form. Each role gets its own list in [PersonalInformationController].
class ProfileFieldModel {
  final String key;
  final String label;
  final ProfileFieldType type;
  final bool required;
  /// When true, the input wraps onto new lines as the user types.
  final bool multiline;

  const ProfileFieldModel(
    this.key,
    this.label, {
    this.type = ProfileFieldType.text,
    this.required = true,
    this.multiline = false,
  });
}

class PersonalInformationController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late final List<ProfileFieldModel> fields = _fieldsFor(selectedUserRole);

  final Map<String, TextEditingController> textControllers = {};

  final Rxn<File> avatarFile = Rxn<File>();
  final Rxn<File> documentFile = Rxn<File>();
  final RxnString documentName = RxnString();
  final RxBool documentError = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isLoading = false.obs;

  final RxnString avatarUrlRx = RxnString();
  String? get avatarUrl => avatarUrlRx.value;

  String? _gender;
  DateTime? _dobValue;

  static const _email =
      ProfileFieldModel('email', 'Email', type: ProfileFieldType.email);
  static const _phone =
      ProfileFieldModel('phone', 'Phone', type: ProfileFieldType.phone);
  static const _dob =
      ProfileFieldModel('dob', 'Date of Birth', type: ProfileFieldType.date);
  static const _nid = ProfileFieldModel('nid', 'NID number');
  static const _idDocument = ProfileFieldModel(
    'idDocument',
    'ID document',
    type: ProfileFieldType.document,
  );
  static const _emergencyPhone = ProfileFieldModel(
    'emergencyPhone',
    'Emergency Contact',
    type: ProfileFieldType.phone,
  );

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
          _idDocument,
          _email,
          _phone,
          _emergencyPhone,
          ProfileFieldModel(
            'address',
            'Forwarding address',
            required: false,
            multiline: true,
          ),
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

  @override
  void onInit() {
    for (final field in fields) {
      if (field.type != ProfileFieldType.document) {
        textControllers[field.key] = TextEditingController();
      }
    }
    super.onInit();
    fetchProfile();
  }

  @override
  void onClose() {
    for (final c in textControllers.values) {
      c.dispose();
    }
    super.onClose();
  }

  Future<void> fetchProfile() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.userProfileInfo,
      );
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is Map<String, dynamic>) {
          _applyProfile(data);
        }
      }
    } catch (e) {
      errorLog('PersonalInformationController.fetchProfile', e);
    } finally {
      isLoading.value = false;
    }
  }

  void _applyProfile(Map<String, dynamic> data) {
    void setText(String key, String? value) {
      final c = textControllers[key];
      if (c != null) c.text = value?.trim() ?? '';
    }

    setText('fullName', data['name']?.toString());
    setText('email', data['email']?.toString());
    setText('phone', data['phone']?.toString());
    setText('address', data['address']?.toString());
    setText('nid', data['nid']?.toString() ?? data['nidNumber']?.toString());
    setText('emergencyPhone', data['emergencyPhone']?.toString());
    setText('companyName', data['companyName']?.toString());

    _gender = data['gender']?.toString();

    final dobRaw = data['dateOfBirth']?.toString() ?? data['dob']?.toString();
    if (dobRaw != null && dobRaw.isNotEmpty) {
      final dt = DateTime.tryParse(dobRaw)?.toLocal();
      if (dt != null) {
        _dobValue = dt;
        setText(
          'dob',
          '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}',
        );
      } else {
        setText('dob', dobRaw);
      }
    }

    String? image = data['profileImage']?.toString();
    if (image != null &&
        (image.isEmpty || image.toLowerCase().contains('null'))) {
      image = null;
    }
    avatarUrlRx.value = image;

    final nidPhoto = data['nidPhoto']?.toString();
    if (nidPhoto != null &&
        nidPhoto.isNotEmpty &&
        !nidPhoto.toLowerCase().contains('null')) {
      documentName.value = nidPhoto.split('/').last;
    }
  }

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

  Future<void> _pickImage(
    ImageSource source, {
    required bool forAvatar,
  }) async {
    try {
      final XFile? picked =
          await _picker.pickImage(source: source, imageQuality: 80);
      if (picked == null) return;

      if (forAvatar) {
        avatarFile.value = File(picked.path);
      } else {
        documentFile.value = File(picked.path);
        documentName.value = picked.name;
        documentError.value = false;
      }
    } catch (e) {
      errorLog('_pickImage', e);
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

  Map<String, String> get formValues => {
        for (final e in textControllers.entries) e.key: e.value.text.trim(),
      };

  Map<String, dynamic> _buildDataPayload() {
    final values = formValues;
    final data = <String, dynamic>{
      'name': values['fullName'] ?? '',
      'email': values['email'] ?? '',
    };

    final phone = values['phone'];
    if (phone != null && phone.isNotEmpty) data['phone'] = phone;

    final address = values['address'];
    if (address != null && address.isNotEmpty) data['address'] = address;

    final companyName = values['companyName'];
    if (companyName != null && companyName.isNotEmpty) {
      data['companyName'] = companyName;
    }

    final emergencyPhone = values['emergencyPhone'];
    if (emergencyPhone != null && emergencyPhone.isNotEmpty) {
      data['emergencyPhone'] = emergencyPhone;
    }

    final nid = values['nid'];
    if (nid != null && nid.isNotEmpty) data['nid'] = nid;

    if (_gender != null && _gender!.isNotEmpty) {
      data['gender'] = _gender;
    }

    if (_dobValue != null) {
      data['dateOfBirth'] =
          '${_dobValue!.year.toString().padLeft(4, '0')}-${_dobValue!.month.toString().padLeft(2, '0')}-${_dobValue!.day.toString().padLeft(2, '0')}';
    }

    return data;
  }

  Future<void> onSave() async {
    if (isSaving.value) return;
    FocusManager.instance.primaryFocus?.unfocus();

    final formOk = formKey.currentState?.validate() ?? false;
    final documentMissing = fields.any(
      (f) =>
          f.type == ProfileFieldType.document &&
          f.required &&
          documentName.value == null,
    );
    documentError.value = documentMissing;
    if (!formOk || documentMissing) return;

    isSaving.value = true;
    try {
      final files = <Map<String, String>>[];
      if (avatarFile.value != null) {
        files.add({
          'name': 'profileImage',
          'path': avatarFile.value!.path,
        });
      }
      if (documentFile.value != null) {
        files.add({
          'name': 'nidPhoto',
          'path': documentFile.value!.path,
        });
      }

      final response = await ApiServices.instance.multipartImage(
        AppApiUrl.instance.userProfile,
        method: 'PATCH',
        body: {
          'data': jsonEncode(_buildDataPayload()),
        },
        files: files,
      );

      if (response != null &&
          (response['success'] == true ||
              response['statusCode'] == 200 ||
              response['statusCode'] == 201)) {
        final message =
            response['message']?.toString() ?? 'Profile updated successfully';

        if (Get.isRegistered<ProfileScreenController>()) {
          await Get.find<ProfileScreenController>().fetchProfile();
        }
        if (Get.isRegistered<AppDrawerController>()) {
          await Get.find<AppDrawerController>().fetchProfile();
        }
        if (Get.isRegistered<TenantDrawerController>()) {
          await Get.find<TenantDrawerController>().fetchProfile();
        }
        if (Get.isRegistered<ContractorDrawerController>()) {
          await Get.find<ContractorDrawerController>().fetchProfile();
        }

        Get.back();
        AppSnackBar.success(message);
      } else if (response != null && response['message'] != null) {
        AppSnackBar.error(response['message'].toString());
      } else {
        AppSnackBar.error('Failed to update profile');
      }
    } catch (e) {
      errorLog('onSave', e);
      AppSnackBar.error('Failed to update profile');
    } finally {
      isSaving.value = false;
    }
  }
}
