import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import 'package:imusa04_landlord_app/routes/app_routes/app_routes.dart';

class TenantAnnouncementModel {
  final String id;
  final String title;
  final String categoryLabel;
  final String dateLabel;
  final String? imageUrl;
  final String description;
  final String authorName;
  final String authorSubtitle;

  const TenantAnnouncementModel({
    required this.id,
    required this.title,
    required this.categoryLabel,
    required this.dateLabel,
    this.imageUrl,
    required this.description,
    required this.authorName,
    required this.authorSubtitle,
  });
}

class TenantAnnouncementsController extends GetxController {
  final RxList<TenantAnnouncementModel> announcements = <TenantAnnouncementModel>[
    const TenantAnnouncementModel(
      id: '1',
      title: 'Annual Boiler Service Next Week',
      categoryLabel: ConstString.maintenance,
      dateLabel: 'Jul 22, 2026',
      imageUrl: 'assets/images/home_screen_property.png',
      description:
          'Heating Co. will access units on Mon 28 Jul, 9–11am. Please ensure someone is home or leave a key with reception.',
      authorName: 'John Smith',
      authorSubtitle: 'Property Management · 12 Park Lane',
    ),
    const TenantAnnouncementModel(
      id: '2',
      title: 'Rubbish & Recycling Schedule Change',
      categoryLabel: ConstString.buildingNotice,
      dateLabel: 'Jul 18, 2026',
      imageUrl: null, // Text only
      description:
          'Council collection has moved to Thursday mornings. Please place recycling in blue bins by 7:30 AM.',
      authorName: 'John Smith',
      authorSubtitle: 'Property Management · 12 Park Lane',
    ),
  ].obs;

  void onAnnouncementTap(TenantAnnouncementModel announcement) {
    Get.toNamed(
      AppRoutes.tenantAnnouncementDetailsScreen,
      arguments: announcement,
    );
  }
}
