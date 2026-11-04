// lib/screens/UserScreen/LandlordAllScreen/TenantsDirectory/model/tenant_directory_model.dart
class TenantDirectoryModel {
  final String id;
  final String tenancyId;
  final String name;
  final String? avatarUrl;
  final String email;
  final String? phone;
  final String unitLabel;
  final String? flatId;
  final String propertyName;
  final String? propertyId;
  final double rent;
  final String status;
  final DateTime? leaseStartDate;
  final DateTime? leaseEndDate;
  final double? securityDeposit;
  final double? advanceRent;
  final String? depositProtectionScheme;
  final String? personalMessage;
  final Map<String, dynamic>? rawData;

  const TenantDirectoryModel({
    required this.id,
    this.tenancyId = '',
    required this.name,
    this.avatarUrl,
    this.email = '',
    this.phone,
    required this.unitLabel,
    this.flatId,
    required this.propertyName,
    this.propertyId,
    required this.rent,
    this.status = 'active',
    this.leaseStartDate,
    this.leaseEndDate,
    this.securityDeposit,
    this.advanceRent,
    this.depositProtectionScheme,
    this.personalMessage,
    this.rawData,
  });

  bool get isActive => status.toLowerCase() == 'active';

  factory TenantDirectoryModel.fromJson(Map<String, dynamic> json) {
    final tenant = json['tenant'] is Map
        ? Map<String, dynamic>.from(json['tenant'] as Map)
        : null;
    final property = json['property'] is Map
        ? Map<String, dynamic>.from(json['property'] as Map)
        : null;
    final flat = json['flat'] is Map
        ? Map<String, dynamic>.from(json['flat'] as Map)
        : null;

    final tenancyId = json['_id']?.toString() ?? json['id']?.toString() ?? '';
    final tenantId = tenant?['_id']?.toString() ??
        tenant?['id']?.toString() ??
        tenancyId;

    final name = tenant?['name']?.toString() ??
        json['name']?.toString() ??
        '';

    String? avatar = tenant?['profileImage']?.toString() ??
        json['profileImage']?.toString() ??
        json['avatarUrl']?.toString();
    if (avatar != null &&
        (avatar.isEmpty || avatar.toLowerCase().contains('null'))) {
      avatar = null;
    }

    final unitLabel = flat?['unitName']?.toString() ??
        json['unitLabel']?.toString() ??
        '';
    final flatId = flat?['_id']?.toString() ??
        flat?['id']?.toString() ??
        (json['flat'] is String ? json['flat'].toString() : null);

    final propertyName = property?['propertyName']?.toString() ??
        property?['name']?.toString() ??
        json['propertyName']?.toString() ??
        '';
    final propertyId = property?['_id']?.toString() ??
        property?['id']?.toString() ??
        (json['property'] is String ? json['property'].toString() : null);

    final rent = (json['rentAmount'] as num?)?.toDouble() ??
        (flat?['rentPerMonth'] as num?)?.toDouble() ??
        (json['rent'] as num?)?.toDouble() ??
        0;

    final status = json['status']?.toString() ??
        tenant?['status']?.toString() ??
        'active';

    return TenantDirectoryModel(
      id: tenantId,
      tenancyId: tenancyId,
      name: name,
      avatarUrl: avatar,
      email: json['email']?.toString() ??
          tenant?['email']?.toString() ??
          '',
      phone: json['phone']?.toString() ?? tenant?['phone']?.toString(),
      unitLabel: unitLabel,
      flatId: flatId,
      propertyName: propertyName,
      propertyId: propertyId,
      rent: rent,
      status: status,
      leaseStartDate: _parseDate(json['leaseStartDate']),
      leaseEndDate: _parseDate(json['leaseEndDate']),
      securityDeposit: (json['securityDeposit'] as num?)?.toDouble(),
      advanceRent: (json['advanceRent'] as num?)?.toDouble(),
      depositProtectionScheme: json['depositProtectionScheme']?.toString(),
      personalMessage: json['personalMessage']?.toString(),
      rawData: json,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
