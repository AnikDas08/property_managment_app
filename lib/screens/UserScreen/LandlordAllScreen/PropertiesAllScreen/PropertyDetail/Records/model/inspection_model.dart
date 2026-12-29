// lib/screens/UserScreen/LandlordAllScreen/PropertiesAllScreen/PropertyDetail/Records/model/inspection_model.dart
import 'package:flutter/material.dart';

/// Room result. `none` = not checked yet (UI only, never sent to the API).
enum RoomCheckStatus { none, pass, fair, defect }

extension RoomCheckStatusApi on RoomCheckStatus {
  /// Backend ROOM_INSPECTION_STATUS value.
  String get apiValue => switch (this) {
        RoomCheckStatus.fair => 'fair',
        RoomCheckStatus.defect => 'defect',
        _ => 'pass',
      };

  String get label => switch (this) {
        RoomCheckStatus.pass => 'Pass',
        RoomCheckStatus.fair => 'Fair',
        RoomCheckStatus.defect => 'Defect',
        RoomCheckStatus.none => '—',
      };

  static RoomCheckStatus fromApi(String? v) => switch (v?.toLowerCase()) {
        'fair' => RoomCheckStatus.fair,
        'defect' => RoomCheckStatus.defect,
        'pass' => RoomCheckStatus.pass,
        _ => RoomCheckStatus.none,
      };
}

/// Icon picked from the room name (rooms come from the backend as free text).
IconData roomIconFor(String roomName) {
  final n = roomName.toLowerCase();
  if (n.contains('kitchen')) return Icons.kitchen_outlined;
  if (n.contains('bed')) return Icons.bed_outlined;
  if (n.contains('bath') || n.contains('shower') || n.contains('toilet') || n.contains('wc')) {
    return Icons.bathtub_outlined;
  }
  if (n.contains('living') || n.contains('lounge') || n.contains('sitting')) {
    return Icons.weekend_outlined;
  }
  if (n.contains('hall') || n.contains('entrance') || n.contains('corridor')) {
    return Icons.door_front_door_outlined;
  }
  if (n.contains('stair')) return Icons.stairs_outlined;
  if (n.contains('garden') || n.contains('yard')) return Icons.yard_outlined;
  return Icons.meeting_room_outlined;
}

/// One room line of an inspection (backend `roomChecklist[]` item).
class RoomChecklistItemModel {
  final String? id; // checklist item _id (saved reports only)
  final String? roomId; // InventoryRoom _id, when the room came from Inventory
  final String roomName;
  RoomCheckStatus status;
  String defectNotes;
  bool repairLogged;

  RoomChecklistItemModel({
    this.id,
    this.roomId,
    required this.roomName,
    this.status = RoomCheckStatus.none,
    this.defectNotes = '',
    this.repairLogged = false,
  });

  IconData get icon => roomIconFor(roomName);

  factory RoomChecklistItemModel.fromJson(Map<String, dynamic> json, {bool keepStatus = true}) {
    final room = json['room'];
    return RoomChecklistItemModel(
      id: json['_id']?.toString(),
      roomId: room is Map ? room['_id']?.toString() : room?.toString(),
      roomName: json['roomName']?.toString() ?? '',
      status: keepStatus ? RoomCheckStatusApi.fromApi(json['status']?.toString()) : RoomCheckStatus.none,
      defectNotes: json['defectNotes']?.toString() ?? '',
      repairLogged: json['repairLogged'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        if (roomId != null && roomId!.isNotEmpty) 'room': roomId,
        'roomName': roomName,
        'status': status.apiValue,
        if (status == RoomCheckStatus.defect && defectNotes.trim().isNotEmpty)
          'defectNotes': defectNotes.trim(),
        'repairLogged': repairLogged,
      };
}

/// Flat or communal area that can be inspected.
class InspectionAreaOption {
  final String? flatId; // null → communal area
  final String label;

  const InspectionAreaOption({this.flatId, required this.label});

  bool get isCommunal => flatId == null;

  @override
  bool operator ==(Object other) =>
      other is InspectionAreaOption && other.flatId == flatId && other.label == label;

  @override
  int get hashCode => Object.hash(flatId, label);
}

/// A saved inspection report (backend Inspection document).
class InspectionRecordModel {
  final String id;
  final String areaLabel;
  final String dateLabel;
  final bool isCommunal;
  final String? addressLabel;
  final String? inspectorName;
  final String? inspectorNotes;
  final List<String> photoUrls;
  final List<RoomChecklistItemModel> checklist;

  const InspectionRecordModel({
    required this.id,
    required this.areaLabel,
    required this.dateLabel,
    this.isCommunal = false,
    this.addressLabel,
    this.inspectorName,
    this.inspectorNotes,
    this.photoUrls = const [],
    this.checklist = const [],
  });

  int get defectCount => checklist.where((r) => r.status == RoomCheckStatus.defect).length;

  /// e.g. "6 rooms · 1 defect" — summary shown in the list.
  String get summaryLabel {
    if (checklist.isEmpty) return 'No rooms checked';
    final rooms = '${checklist.length} room${checklist.length == 1 ? '' : 's'}';
    if (defectCount == 0) return '$rooms · All clear';
    return '$rooms · $defectCount defect${defectCount == 1 ? '' : 's'}';
  }

  factory InspectionRecordModel.fromJson(Map<String, dynamic> json) {
    final flat = json['flat'];
    final property = json['property'];
    final inspector = json['inspector'];
    final isCommunal = json['isCommunalArea'] == true;

    final flatName = flat is Map ? flat['unitName']?.toString() ?? '' : '';
    final area = json['areaName']?.toString() ?? '';

    String? address;
    if (property is Map) {
      final parts = [
        property['streetAddress']?.toString() ?? '',
        property['postCode']?.toString() ?? '',
      ].where((e) => e.trim().isNotEmpty).toList();
      if (parts.isNotEmpty) address = parts.join(', ');
    }

    String? inspectorName;
    if (inspector is Map) {
      final name = inspector['name']?.toString() ??
          [inspector['firstName'], inspector['lastName']]
              .where((e) => e != null && e.toString().isNotEmpty)
              .join(' ');
      if (name.trim().isNotEmpty) inspectorName = name.trim();
    }

    final notes = json['notes']?.toString().trim() ?? '';

    return InspectionRecordModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      areaLabel: isCommunal || flatName.isEmpty ? (area.isEmpty ? 'Inspection' : area) : flatName,
      dateLabel: _formatDate(json['inspectionDate']?.toString() ?? json['createdAt']?.toString()),
      isCommunal: isCommunal,
      addressLabel: address,
      inspectorName: inspectorName,
      inspectorNotes: notes.isEmpty ? null : notes,
      photoUrls: (json['inspectionPhotos'] as List? ?? [])
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList(),
      checklist: (json['roomChecklist'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(RoomChecklistItemModel.fromJson)
          .toList(),
    );
  }

  static String _formatDate(String? raw) {
    final d = raw == null ? null : DateTime.tryParse(raw)?.toLocal();
    if (d == null) return '';
    const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }
}
