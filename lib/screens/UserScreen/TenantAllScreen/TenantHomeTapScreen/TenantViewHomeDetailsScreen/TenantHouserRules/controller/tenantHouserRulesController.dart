import 'package:get/get.dart';

class TenantHouserRulesController extends GetxController {
  final RxList<String> houseRulesList = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadSampleHouseRules();
  }

  void _loadSampleHouseRules() {
    houseRulesList.assignAll([
      'Quiet hours after 10 PM — keep noise down for neighbours.',
      'Report maintenance issues through the app so your landlord can respond quickly.',
      'No smoking inside the building or communal areas.',
      'Guests may not stay more than 14 consecutive nights without written approval.',
      'Recycling bins are in the rear garden shed — please sort waste correctly.',
      'Bicycle storage is in the basement — do not leave bikes in the hallway.',
    ]);
  }
}
