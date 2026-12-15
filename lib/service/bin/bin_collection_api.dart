import 'package:get/get.dart';
import '../../constant/app_api_url.dart';
import '../../screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/model/bin_schedule_model.dart';
import '../../utils/log_print.dart';
import '../api/api_service.dart';

/// Bin collection API, shared by Landlord (Council / Records → Bins) and
/// Tenant (Active Tenancy → Bins).
class BinCollectionApi {
  BinCollectionApi._();

  /// GET /bin-collections?propertyId=...  → the 5 bins (missing = unselected).
  /// Returns null when the request fails.
  static Future<List<BinScheduleModel>?> fetch(String propertyId) async {
    if (propertyId.isEmpty) return null;
    try {
      final res = await ApiServices.instance.getServices(
        AppApiUrl.instance.binCollections,
        queryParameters: {'propertyId': propertyId},
      );
      if (res != null && res['success'] == true) {
        return BinScheduleModel.fromApiList(res['data']);
      }
    } catch (e) {
      errorLog('BinCollectionApi.fetch', e);
    }
    return null;
  }

  /// Bins in [edited] that differ from [original].
  static List<BinScheduleModel> changed(
    List<BinScheduleModel> original,
    List<BinScheduleModel> edited,
  ) {
    final result = <BinScheduleModel>[];
    for (final b in edited) {
      final o = original.firstWhereOrNull((x) => x.type == b.type);
      if (o == null ||
          o.frequency != b.frequency ||
          o.day != b.day ||
          o.reminderEnabled != b.reminderEnabled) {
        result.add(b);
      }
    }
    return result;
  }

  /// POST /bin-collections once per bin (only fully selected bins).
  /// Returns null on success, or the first error message.
  static Future<String?> save(
    String propertyId,
    List<BinScheduleModel> bins,
  ) async {
    final toSend = bins.where((b) => b.isConfigured).toList();
    if (toSend.isEmpty) return null;
    final results = await Future.wait(toSend.map((b) async {
      try {
        final res = await ApiServices.instance.postServices(
          url: AppApiUrl.instance.binCollections,
          body: {
            'propertyId': propertyId,
            'name': b.type.name, // blue | brown | grey | green | extra
            'reminderType': b.frequency.toLowerCase(), // weekly | fortnightly | monthly
            'day': b.apiDay, // mon | tue | ...
            'isReminder': b.reminderEnabled,
          },
        );
        final ok = res != null &&
            (res['success'] == true ||
                res['statusCode'] == 200 ||
                res['statusCode'] == 201);
        return ok
            ? null
            : (res?['message']?.toString() ?? 'Failed to save ${b.type.label}');
      } catch (e) {
        errorLog('BinCollectionApi.save', e);
        return 'Failed to save ${b.type.label}';
      }
    }));
    return results.firstWhereOrNull((r) => r != null);
  }
}
