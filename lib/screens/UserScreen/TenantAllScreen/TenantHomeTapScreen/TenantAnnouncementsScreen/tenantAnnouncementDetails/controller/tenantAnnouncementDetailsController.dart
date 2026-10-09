import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';
import '../../tenantAnnouncements/controller/tenantAnnouncementsController.dart';

class TenantAnnouncementDetailsController extends GetxController {
  late Rx<TenantAnnouncementModel> announcement;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is TenantAnnouncementModel) {
      announcement = (Get.arguments as TenantAnnouncementModel).obs;
    } else {
      announcement = const TenantAnnouncementModel(
        id: '1',
        title: 'Annual Boiler Service Next Week',
        categoryLabel: ConstString.maintenance,
        dateLabel: 'Jul 22, 2026',
        imageUrl: 'assets/images/home_screen_property.png',
        description:
            'Heating Co. will access units on Mon 28 Jul, 9–11am. Please ensure someone is home or leave a key with reception.',
        authorName: 'John Smith',
        authorSubtitle: 'Property Management · 12 Park Lane',
      ).obs;
    }
  }
}
