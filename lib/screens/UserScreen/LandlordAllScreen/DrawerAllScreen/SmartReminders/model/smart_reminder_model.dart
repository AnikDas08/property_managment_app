// lib/screens/UserScreen/LandlordAllScreen/SmartReminders/model/smart_reminder_model.dart
enum ReminderCategory { overdue, dueSoon, upcoming }

class SmartReminderModel {
  final String id;
  final String title;
  final String propertyName;
  final String? propertyId;
  final String? flatLabel;
  final DateTime expiryDate;
  final String expiryDateLabel;
  final String daysLateLabel;
  final ReminderCategory category;
  final String? note;
  final String? status;
  final String? statusText;

  const SmartReminderModel({
    required this.id,
    required this.title,
    required this.propertyName,
    this.propertyId,
    this.flatLabel,
    required this.expiryDate,
    required this.expiryDateLabel,
    required this.daysLateLabel,
    required this.category,
    this.note,
    this.status,
    this.statusText,
  });

  factory SmartReminderModel.fromJson(Map<String, dynamic> json) {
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

    final dueRaw = json['dueDate']?.toString() ??
        json['expiryDate']?.toString() ??
        '';
    final dueDate = DateTime.tryParse(dueRaw)?.toLocal() ?? DateTime.now();

    final status = json['status']?.toString().toLowerCase().trim() ?? '';
    final normalizedStatus = status.replaceAll(' ', '_').replaceAll('-', '_');
    final isOverdue = json['isOverdue'] == true ||
        normalizedStatus == 'overdue' ||
        normalizedStatus == 'late';
    // UI only has Overdue / Due Soon — treat every non-overdue item as due soon
    final category =
        isOverdue ? ReminderCategory.overdue : ReminderCategory.dueSoon;

    final statusText = json['statusText']?.toString();
    final daysLate = (json['daysLate'] as num?)?.toInt();
    final daysRemaining = (json['daysRemaining'] as num?)?.toInt();

    String daysLateLabel;
    if (statusText != null && statusText.isNotEmpty) {
      daysLateLabel = statusText;
    } else if (isOverdue && daysLate != null) {
      daysLateLabel = '$daysLate day${daysLate == 1 ? '' : 's'} late';
    } else if (daysRemaining != null && daysRemaining > 0) {
      daysLateLabel = '$daysRemaining day${daysRemaining == 1 ? '' : 's'} left';
    } else {
      daysLateLabel = isOverdue ? 'Overdue' : 'Upcoming';
    }

    return SmartReminderModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      propertyName: propertyName,
      propertyId: propertyId,
      flatLabel: json['flatLabel']?.toString() ?? json['flat']?.toString(),
      expiryDate: dueDate,
      expiryDateLabel: _formatDate(dueDate),
      daysLateLabel: daysLateLabel,
      category: category,
      note: json['note']?.toString(),
      status: json['status']?.toString(),
      statusText: statusText,
    );
  }

  static String _formatDate(DateTime d) {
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
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}
