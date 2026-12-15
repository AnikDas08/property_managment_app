import 'package:get/get.dart';
import '../../../../../../../service/bin/bin_collection_api.dart';
import '../../../../../../../widget/app_snack_bar/app_snack_bar.dart';
import '../../../../../LandlordAllScreen/PropertiesAllScreen/PropertyDetail/model/bin_schedule_model.dart';

/// Tenant → Active Tenancy → Bins.
/// Same bin API as the landlord: GET / POST /bin-collections for the property.
class TenantBinsController extends GetxController {
  String propertyId = '';

  final RxList<BinScheduleModel> savedBins = BinScheduleModel.defaults().obs;
  final RxList<BinScheduleModel> editingBins = BinScheduleModel.defaults().obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    propertyId = Get.arguments?.toString() ?? '';
    fetchBins();
  }

  Future<void> fetchBins() async {
    if (propertyId.isEmpty) return;
    isLoading.value = true;
    try {
      final bins = await BinCollectionApi.fetch(propertyId);
      if (bins != null) {
        savedBins.value = bins;
        editingBins.value = bins.map((b) => b.copy()).toList();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveBins() async {
    if (propertyId.isEmpty) {
      AppSnackBar.error('Property not found');
      return;
    }
    if (isSaving.value) return;

    final changed = BinCollectionApi.changed(savedBins, editingBins);
    if (changed.isEmpty) {
      AppSnackBar.message('No changes to save');
      return;
    }
    final partial = changed.firstWhereOrNull((b) => b.isPartial);
    if (partial != null) {
      AppSnackBar.error(
          'Please select both frequency and day for ${partial.type.label}');
      return;
    }

    isSaving.value = true;
    try {
      final error = await BinCollectionApi.save(propertyId, changed);
      if (error != null) {
        AppSnackBar.error(error);
        return;
      }
      AppSnackBar.success('Bin collections updated successfully');
      await fetchBins();
    } finally {
      isSaving.value = false;
    }
  }
}
