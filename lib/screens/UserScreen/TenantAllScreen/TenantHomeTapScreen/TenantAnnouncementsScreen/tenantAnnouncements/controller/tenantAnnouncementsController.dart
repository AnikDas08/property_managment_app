import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';

class TenantAnnouncementModel {
  final String id;
  final String title;
  final String categoryLabel;
  final String dateLabel;
  final String? imageUrl;
  final String description;
  final String authorName;
  final String authorSubtitle;
  final String? authorProfileImage;

  const TenantAnnouncementModel({
    required this.id,
    required this.title,
    required this.categoryLabel,
    required this.dateLabel,
    this.imageUrl,
    required this.description,
    required this.authorName,
    required this.authorSubtitle,
    this.authorProfileImage,
  });

  factory TenantAnnouncementModel.fromJson(Map<String, dynamic> json) {
    final id = json['_id']?.toString() ?? json['id']?.toString() ?? '';
    final title = json['title']?.toString() ?? '';
    final description = json['message']?.toString() ?? '';

    // Image
    final image = json['image']?.toString();
    final imageUrl = AppApiUrl.resolveImageUrl(image);

    // Date
    final createdAt = json['createdAt']?.toString();
    final dateLabel = _formatDate(createdAt);

    // Landlord & Property
    String authorName = 'Property Management';
    String? authorProfileImage;
    String propertyName = '';
    if (json['landlord'] is Map) {
      authorName = json['landlord']['name']?.toString() ?? 'Property Management';
      final pImg = json['landlord']['profileImage']?.toString();
      authorProfileImage = AppApiUrl.resolveImageUrl(pImg);
    }
    if (json['property'] is Map) {
      propertyName = json['property']['propertyName']?.toString() ?? '';
    }
    final authorSubtitle = propertyName.isNotEmpty
        ? 'Property Management · $propertyName'
        : 'Property Management';

    // Category
    final scope = json['visibilityScope']?.toString() ?? '';
    final categoryLabel = scope == 'entire_property'
        ? ConstString.buildingNotice
        : ConstString.maintenance;

    return TenantAnnouncementModel(
      id: id,
      title: title,
      categoryLabel: categoryLabel,
      dateLabel: dateLabel,
      imageUrl: imageUrl.isNotEmpty ? imageUrl : null,
      description: description,
      authorName: authorName,
      authorSubtitle: authorSubtitle,
      authorProfileImage: authorProfileImage?.isNotEmpty == true ? authorProfileImage : null,
    );
  }

  static String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final dt = DateTime.tryParse(raw);
    if (dt == null) return raw;
    final local = dt.toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[local.month - 1]} ${local.day}, ${local.year}';
  }
}

class TenantAnnouncementsController extends GetxController {
  final isLoading = false.obs;
  final RxList<TenantAnnouncementModel> announcements = <TenantAnnouncementModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchAnnouncements();
  }

  Future<void> fetchAnnouncements() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.tenantMyAnnouncements,
      );

      if (response != null && response['success'] == true) {
        final dataList = response['data'] as List<dynamic>?;
        if (dataList != null) {
          announcements.value = dataList
              .map((e) => TenantAnnouncementModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (e) {
      errorLog("fetchAnnouncements", e);
    } finally {
      isLoading.value = false;
    }
  }

  void onAnnouncementTap(TenantAnnouncementModel announcement) {
    Get.toNamed(
      AppRoutes.tenantAnnouncementDetailsScreen,
      arguments: announcement.id,
    );
  }
}
