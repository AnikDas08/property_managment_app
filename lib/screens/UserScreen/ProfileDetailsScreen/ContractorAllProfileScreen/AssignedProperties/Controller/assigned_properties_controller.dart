import 'package:get/get.dart';

class AssignedPropertyItem {
  final String title;
  final String addressAndUnits;
  final String status;

  AssignedPropertyItem({
    required this.title,
    required this.addressAndUnits,
    required this.status,
  });
}

class AssignedPropertiesController extends GetxController {
  final List<AssignedPropertyItem> properties = [
    AssignedPropertyItem(
      title: "12 Park Lane",
      addressAndUnits: "London, SW1A 1AA · 4 Units",
      status: "Authorized",
    ),
    AssignedPropertyItem(
      title: "45 Queens Road",
      addressAndUnits: "London, SW2 3TR · 2 Units",
      status: "Authorized",
    ),
    AssignedPropertyItem(
      title: "88 King Street",
      addressAndUnits: "London, EC2V 8BB · 4 Rooms",
      status: "Authorized",
    ),
  ];
}
