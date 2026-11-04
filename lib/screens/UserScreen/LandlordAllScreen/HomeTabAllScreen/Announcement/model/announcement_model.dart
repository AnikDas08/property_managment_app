// lib/screens/UserScreen/LandlordAllScreen/Announcement/model/announcement_model.dart
enum AnnouncementAudience { entireProperty, selectedFlats }

class AnnouncementModel {
  final String id;
  final String title;
  final String message;
  final String propertyName;
  final String? propertyId;
  final String? imageUrl;
  final String sentToLabel;
  final String dateTimeLabel;
  final AnnouncementAudience audience;
  final List<String> flatIds;
  final String? landlordName;

  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.message,
    required this.propertyName,
    this.propertyId,
    this.imageUrl,
    required this.sentToLabel,
    required this.dateTimeLabel,
    required this.audience,
    this.flatIds = const [],
    this.landlordName,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    String propertyName = '';
    String? propertyId;
    if (json['property'] is Map) {
      final p = json['property'] as Map;
      propertyName = p['propertyName']?.toString() ??
          p['name']?.toString() ??
          '';
      propertyId = p['_id']?.toString() ?? p['id']?.toString();
    } else if (json['property'] != null) {
      propertyId = json['property'].toString();
      propertyName = json['propertyName']?.toString() ?? '';
    }

    final scope = json['visibilityScope']?.toString().toLowerCase() ?? '';
    final audience = scope.contains('selected') || scope.contains('specific')
        ? AnnouncementAudience.selectedFlats
        : AnnouncementAudience.entireProperty;

    final flatIds = <String>[];
    final flatLabels = <String>[];
    if (json['flats'] is List) {
      for (final f in json['flats'] as List) {
        if (f is Map) {
          final id = f['_id']?.toString() ?? f['id']?.toString() ?? '';
          if (id.isNotEmpty) flatIds.add(id);
          final label = f['unitName']?.toString() ?? f['label']?.toString();
          if (label != null && label.isNotEmpty) flatLabels.add(label);
        } else if (f != null) {
          flatIds.add(f.toString());
        }
      }
    }

    String sentToLabel;
    if (audience == AnnouncementAudience.entireProperty) {
      sentToLabel = propertyName.isNotEmpty
          ? 'All flats in $propertyName'
          : 'Entire property';
    } else if (flatLabels.isNotEmpty) {
      sentToLabel = flatLabels.join(', ');
    } else if (flatIds.isNotEmpty) {
      sentToLabel = '${flatIds.length} selected flat${flatIds.length == 1 ? '' : 's'}';
    } else {
      sentToLabel = 'Selected flats';
    }

    String? landlordName;
    if (json['landlord'] is Map) {
      landlordName = json['landlord']['name']?.toString();
    }

    final createdAt = json['createdAt']?.toString();
    final dateTimeLabel = _formatDateTime(createdAt);

    final image = json['image']?.toString();
    final imageUrl = (image == null ||
            image.isEmpty ||
            image.toLowerCase().contains('null'))
        ? null
        : image;

    return AnnouncementModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      propertyName: propertyName,
      propertyId: propertyId,
      imageUrl: imageUrl,
      sentToLabel: sentToLabel,
      dateTimeLabel: dateTimeLabel,
      audience: audience,
      flatIds: flatIds,
      landlordName: landlordName,
    );
  }

  static String _formatDateTime(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final dt = DateTime.tryParse(raw);
    if (dt == null) return raw;
    final local = dt.toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '${months[local.month - 1]} ${local.day}, ${local.year} · $h:$m';
  }
}
