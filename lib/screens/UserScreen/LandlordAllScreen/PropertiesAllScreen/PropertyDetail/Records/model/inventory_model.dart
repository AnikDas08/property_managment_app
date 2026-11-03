// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/model/inventory_model.dart
class InventoryItemModel {
  final String id;
  String name;
  String? photoPath;
  int quantity;
  String condition;
  DateTime? purchasedDate;
  DateTime? warrantyExpiry;

  InventoryItemModel({
    required this.id,
    required this.name,
    this.photoPath,
    this.quantity = 1,
    this.condition = 'pass',
    this.purchasedDate,
    this.warrantyExpiry,
  });
}

class RoomModel {
  final String id;
  String name;
  String sizeLabel; // e.g. "95 sq ft" — empty if not set
  String flatId;
  int itemsCount;
  List<InventoryItemModel> items;

  RoomModel({
    required this.id,
    required this.name,
    this.sizeLabel = '',
    this.flatId = '',
    this.itemsCount = 0,
    required this.items,
  });

  int get displayItemsCount => items.isNotEmpty ? items.length : itemsCount;
}
