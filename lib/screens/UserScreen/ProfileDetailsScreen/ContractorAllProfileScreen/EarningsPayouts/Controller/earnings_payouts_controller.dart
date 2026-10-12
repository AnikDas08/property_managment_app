import 'package:get/get.dart';

class EarningItem {
  final String title;
  final String date;
  final String amount;

  EarningItem({required this.title, required this.date, required this.amount});
}

class EarningsPayoutsController extends GetxController {
  final List<EarningItem> earnings = [
    EarningItem(title: "Tap replacement", date: "Mar 1, 2025", amount: "+£185"),
    EarningItem(title: "Pipe valve replacement", date: "Feb 18, 2025", amount: "+£140"),
    EarningItem(title: "Annual gas check", date: "Jan 30, 2025", amount: "+£120"),
  ];
}
