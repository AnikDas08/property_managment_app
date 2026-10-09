import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/const_string.dart';

class TenantPaymentRecordModel {
  final String id;
  final String name;
  final String subtitle;
  final String dateAndCategory;
  final String amount;
  final String status;
  final bool isPaid;

  const TenantPaymentRecordModel({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.dateAndCategory,
    required this.amount,
    required this.status,
    this.isPaid = true,
  });
}

class TenantPaymentsController extends GetxController {
  final RxInt selectedTab = 0.obs; // 0: Rent, 1: Extra charges, 2: Maintenance

  final RxString rentBalance = '£2,450'.obs;
  final RxString billOutstandingLabel = ConstString.oneBillOutstanding.obs;
  final RxString nextPaymentDueDate = 'Jul 1, 2026'.obs;

  final RxList<TenantPaymentRecordModel> rentRecords = <TenantPaymentRecordModel>[
    const TenantPaymentRecordModel(
      id: 'r1',
      name: 'Sarah Johnson',
      subtitle: 'Flat 2A · 12 Park Lane · Jun 2026',
      dateAndCategory: 'Jun 2, 2026 · Rent',
      amount: '£2,450',
      status: ConstString.paid,
    ),
    const TenantPaymentRecordModel(
      id: 'r2',
      name: 'Sarah Johnson',
      subtitle: 'Flat 2A · 12 Park Lane · May 2026',
      dateAndCategory: 'May 2, 2026 · Rent',
      amount: '£2,450',
      status: ConstString.paid,
    ),
    const TenantPaymentRecordModel(
      id: 'r3',
      name: 'Sarah Johnson',
      subtitle: 'Flat 2A · 12 Park Lane · Apr 2026',
      dateAndCategory: 'Apr 2, 2026 · Rent',
      amount: '£2,450',
      status: ConstString.paid,
    ),
    const TenantPaymentRecordModel(
      id: 'r4',
      name: 'Sarah Johnson',
      subtitle: 'Flat 2A · 12 Park Lane · Mar 2026',
      dateAndCategory: 'Mar 2, 2026 · Rent',
      amount: '£2,450',
      status: ConstString.paid,
    ),
  ].obs;

  final RxList<TenantPaymentRecordModel> extraChargesRecords = <TenantPaymentRecordModel>[
    const TenantPaymentRecordModel(
      id: 'e1',
      name: 'Sarah Johnson',
      subtitle: 'Flat 2A · 12 Park Lane · May 2026',
      dateAndCategory: 'May 15, 2026 · Parking Fee',
      amount: '£50',
      status: ConstString.paid,
    ),
    const TenantPaymentRecordModel(
      id: 'e2',
      name: 'Sarah Johnson',
      subtitle: 'Flat 2A · 12 Park Lane · Apr 2026',
      dateAndCategory: 'Apr 10, 2026 · Water Charge',
      amount: '£35',
      status: ConstString.paid,
    ),
  ].obs;

  final RxList<TenantPaymentRecordModel> maintenanceRecords = <TenantPaymentRecordModel>[
    const TenantPaymentRecordModel(
      id: 'm1',
      name: 'Sarah Johnson',
      subtitle: 'Flat 2A · 12 Park Lane · Jun 2026',
      dateAndCategory: 'Jun 12, 2026 · Kitchen Sink Repair Share',
      amount: '£85',
      status: ConstString.paid,
    ),
    const TenantPaymentRecordModel(
      id: 'm2',
      name: 'Sarah Johnson',
      subtitle: 'Flat 2A · 12 Park Lane · Mar 2026',
      dateAndCategory: 'Mar 20, 2026 · Lock Replacement',
      amount: '£40',
      status: ConstString.paid,
    ),
  ].obs;

  List<TenantPaymentRecordModel> get currentTabRecords {
    switch (selectedTab.value) {
      case 0:
        return rentRecords;
      case 1:
        return extraChargesRecords;
      case 2:
        return maintenanceRecords;
      default:
        return rentRecords;
    }
  }

  void onTabChanged(int index) {
    selectedTab.value = index;
  }

  void onPayNow() {
    // Leave callback empty for now. Payment processing flow will be implemented later.
  }

  void onRecordTap(TenantPaymentRecordModel record) {
    // Optional details tap handler
  }
}
