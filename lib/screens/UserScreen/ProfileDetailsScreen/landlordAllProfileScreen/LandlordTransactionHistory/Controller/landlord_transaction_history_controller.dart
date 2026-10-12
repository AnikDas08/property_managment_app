import 'package:get/get.dart';

class TransactionHistoryItem {
  final String name;
  final String addressAndDate;
  final String amount;
  final String status;

  TransactionHistoryItem({
    required this.name,
    required this.addressAndDate,
    required this.amount,
    required this.status,
  });
}

class LandlordTransactionHistoryController extends GetxController {
  final List<TransactionHistoryItem> transactions = [
    TransactionHistoryItem(
      name: "Sarah Johnson",
      addressAndDate: "12 Park Lane · Mar 1, 2025",
      amount: "£2,450",
      status: "Paid",
    ),
    TransactionHistoryItem(
      name: "David Wilson",
      addressAndDate: "45 Queens Rd · Mar 1, 2025",
      amount: "£1,850",
      status: "Overdue",
    ),
    TransactionHistoryItem(
      name: "Michael Lee",
      addressAndDate: "15 Victoria Ave · Feb 1, 2025",
      amount: "£1,950",
      status: "Paid",
    ),
    TransactionHistoryItem(
      name: "Sarah Johnson",
      addressAndDate: "12 Park Lane · Feb 1, 2025",
      amount: "£2,450",
      status: "Paid",
    ),
    TransactionHistoryItem(
      name: "David Wilson",
      addressAndDate: "45 Queens Rd · Feb 1, 2025",
      amount: "£1,850",
      status: "Paid",
    ),
  ];
}
