import 'package:imusa04_landlord_app/utils/currency_utils.dart';

class TenantModel {
  final String id;
  final String name;
  final String? avatarUrl;

  const TenantModel({required this.id, required this.name, this.avatarUrl});
}

class UnitModel {
  final String id;
  final String label;
  final List<TenantModel> tenants;

  const UnitModel({required this.id, required this.label, this.tenants = const []});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnitModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class PropertyTypeModel {
  final String id;
  final String name;
  final String? type;

  String get label => name;

  const PropertyTypeModel({
    required this.id,
    required this.name,
    this.type,
  });

  factory PropertyTypeModel.fromJson(Map<String, dynamic> json) {
    return PropertyTypeModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      type: json['type']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'name': name,
    if (type != null) 'type': type,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropertyTypeModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => name;
}

typedef PropertyType = PropertyTypeModel;

enum EpcRating {
  a('a', 'A'),
  b('b', 'B'),
  c('c', 'C'),
  d('d', 'D'),
  e('e', 'E'),
  f('f', 'F'),
  g('g', 'G'),
  notRated('not_rated', 'Not Rated'),
  exempt('exempt', 'Exempt');

  final String value;
  final String label;
  const EpcRating(this.value, this.label);

  static EpcRating? fromValue(String? val) {
    if (val == null || val.isEmpty) return null;
    final clean = val.toLowerCase().trim();
    for (var e in EpcRating.values) {
      if (e.value.toLowerCase() == clean || e.name.toLowerCase() == clean) {
        return e;
      }
    }
    return null;
  }
}

enum CouncilTaxBand {
  bandA('band_a', 'Band A'),
  bandB('band_b', 'Band B'),
  bandC('band_c', 'Band C'),
  bandD('band_d', 'Band D'),
  bandE('band_e', 'Band E'),
  bandF('band_f', 'Band F'),
  bandG('band_g', 'Band G'),
  bandH('band_h', 'Band H'),
  notApplicable('not_applicable', 'Not Applicable');

  final String value;
  final String label;
  const CouncilTaxBand(this.value, this.label);

  static CouncilTaxBand? fromValue(String? val) {
    if (val == null || val.isEmpty) return null;
    final clean = val.toLowerCase().trim();
    for (var b in CouncilTaxBand.values) {
      if (b.value == clean ||
          b.name.toLowerCase() == clean ||
          'band_${b.name.toLowerCase().replaceAll('band', '')}' == clean ||
          clean == b.name.toLowerCase().replaceAll('band', '')) {
        return b;
      }
    }
    return null;
  }
}

class PropertyModel {
  final String id;
  final String name;
  final List<UnitModel> units;

  // ── Full property-detail fields (Properties feature) — all optional so
  // existing lightweight usages (Announcement/Maintenance/Finance) stay unaffected.
  final String? address;
  final String? streetAddress;
  final String? postcode;
  final String? floorsInBuilding;
  final PropertyType? propertyType;
  final bool isHmo;
  final String? yearBuilt;
  final DateTime? datePurchased;
  final double? valuation;
  final DateTime? valuationDate;
  final String? totalSizeSqft;
  final String? alarmCode;
  final String? furnishedNote;
  final EpcRating? epcRating;
  final DateTime? epcExpiry;
  final DateTime? insuranceRenewal;
  final DateTime? mortgageRenewal;
  final CouncilTaxBand? councilTaxBand;
  final String? notes;
  final List<String> photoUrls;
  final List<String> floorPlanUrls;
  final double? monthlyRent;
  final int? unitsCountOverride;
  final int? occupiedUnitsCountOverride;
  final String? formattedMonthlyRent;
  final String? formattedOccupancyRate;
  final String? occupancyBadge;
  final Map<String, dynamic>? rawData;

  const PropertyModel({
    required this.id,
    required this.name,
    this.units = const [],
    this.address,
    this.streetAddress,
    this.postcode,
    this.floorsInBuilding,
    this.propertyType,
    this.isHmo = false,
    this.yearBuilt,
    this.datePurchased,
    this.valuation,
    this.valuationDate,
    this.totalSizeSqft,
    this.alarmCode,
    this.furnishedNote,
    this.epcRating,
    this.epcExpiry,
    this.insuranceRenewal,
    this.mortgageRenewal,
    this.councilTaxBand,
    this.notes,
    this.photoUrls = const [],
    this.floorPlanUrls = const [],
    this.monthlyRent,
    this.unitsCountOverride,
    this.occupiedUnitsCountOverride,
    this.formattedMonthlyRent,
    this.formattedOccupancyRate,
    this.occupancyBadge,
    this.rawData,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    List<String> extractPhotoList(dynamic value) {
      if (value == null) return [];
      if (value is String && value.isNotEmpty && !value.toLowerCase().contains("null")) {
        return [value];
      }
      if (value is List) {
        final result = <String>[];
        for (var item in value) {
          if (item is String && item.isNotEmpty && !item.toLowerCase().contains("null")) {
            result.add(item);
          } else if (item is Map) {
            final u = item['url'] ?? item['path'] ?? item['image'] ?? item['imageUrl'] ?? item['photo'];
            if (u != null && u.toString().isNotEmpty && !u.toString().toLowerCase().contains("null")) {
              result.add(u.toString());
            }
          }
        }
        return result;
      }
      if (value is Map) {
        final u = value['url'] ?? value['path'] ?? value['image'] ?? value['imageUrl'] ?? value['photo'];
        if (u != null && u.toString().isNotEmpty && !u.toString().toLowerCase().contains("null")) {
          return [u.toString()];
        }
      }
      return [];
    }

    List<String> photos = extractPhotoList(json['propertyPhotos']);
    if (photos.isEmpty) photos = extractPhotoList(json['propertyPhoto']);
    if (photos.isEmpty) photos = extractPhotoList(json['photos']);
    if (photos.isEmpty) photos = extractPhotoList(json['photo']);
    if (photos.isEmpty) photos = extractPhotoList(json['photoUrls']);
    if (photos.isEmpty) photos = extractPhotoList(json['images']);
    if (photos.isEmpty) photos = extractPhotoList(json['image']);

    final List<String> floorPlans = (json['floorPlanPhotos'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        (json['floorPlanUrls'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        const [];

    final street = json['streetAddress']?.toString();
    final post = json['postCode']?.toString() ?? json['postcode']?.toString();
    final fullAddress = street != null && street.isNotEmpty
        ? (post != null && post.isNotEmpty ? '$street, $post' : street)
        : (json['address']?.toString() ?? '');

    final totalUnits = (json['totalUnits'] as num?)?.toInt() ??
        (json['unitsCountOverride'] as num?)?.toInt();
    final occupiedUnits = (json['occupiedUnits'] as num?)?.toInt() ??
        (json['occupiedUnitsCountOverride'] as num?)?.toInt();

    final rent = (json['monthlyRent'] as num?)?.toDouble();

    PropertyTypeModel? propType;
    if (json['propertyType'] is Map<String, dynamic>) {
      propType = PropertyTypeModel.fromJson(json['propertyType'] as Map<String, dynamic>);
    } else if (json['propertyType'] is String && (json['propertyType'] as String).isNotEmpty) {
      propType = PropertyTypeModel(id: json['propertyType'], name: '');
    }

    final epc = EpcRating.fromValue(json['epcRating']?.toString());
    final council = CouncilTaxBand.fromValue(json['councilTax']?.toString() ?? json['councilTaxBand']?.toString());

    return PropertyModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['propertyName']?.toString() ?? json['name']?.toString() ?? '',
      address: fullAddress,
      streetAddress: street,
      postcode: post,
      floorsInBuilding: json['floorsInBuilding']?.toString(),
      propertyType: propType,
      isHmo: json['isHmo'] == true,
      yearBuilt: json['yearBuilt']?.toString(),
      datePurchased: json['datePurchased'] != null
          ? DateTime.tryParse(json['datePurchased'].toString())
          : null,
      valuation: (json['valuation'] as num?)?.toDouble(),
      valuationDate: json['valuationDate'] != null
          ? DateTime.tryParse(json['valuationDate'].toString())
          : null,
      epcRating: epc,
      epcExpiry: json['epcExpireDate'] != null
          ? DateTime.tryParse(json['epcExpireDate'].toString())
          : null,
      insuranceRenewal: json['insuranceRenewal'] != null
          ? DateTime.tryParse(json['insuranceRenewal'].toString())
          : null,
      councilTaxBand: council,
      notes: json['buildingNotes']?.toString() ?? json['notes']?.toString(),
      photoUrls: photos,
      floorPlanUrls: floorPlans,
      monthlyRent: rent,
      unitsCountOverride: totalUnits,
      occupiedUnitsCountOverride: occupiedUnits,
      formattedMonthlyRent: toGbpOrNull(json['formattedMonthlyRent']?.toString()),
      formattedOccupancyRate: json['formattedOccupancyRate']?.toString(),
      occupancyBadge: json['occupancyBadge']?.toString() ??
          json['occupancyStatus']?.toString(),
      rawData: json,
    );
  }

  int get totalUnitsCount => unitsCountOverride ?? units.length;
  int get occupiedUnitsCount => occupiedUnitsCountOverride ?? units.where((u) => u.isOccupied).length;
  int get occupancyPercentage => totalUnitsCount == 0 ? 0 : ((occupiedUnitsCount / totalUnitsCount) * 100).round();
  bool get isFullyVacant => occupiedUnitsCount == 0;

  PropertyModel copyWith({
    String? name,
    List<UnitModel>? units,
    String? address,
    String? streetAddress,
    String? postcode,
    String? floorsInBuilding,
    PropertyType? propertyType,
    bool? isHmo,
    String? yearBuilt,
    DateTime? datePurchased,
    double? valuation,
    DateTime? valuationDate,
    String? totalSizeSqft,
    String? alarmCode,
    String? furnishedNote,
    EpcRating? epcRating,
    DateTime? epcExpiry,
    DateTime? insuranceRenewal,
    DateTime? mortgageRenewal,
    CouncilTaxBand? councilTaxBand,
    String? notes,
    List<String>? photoUrls,
    List<String>? floorPlanUrls,
    double? monthlyRent,
    int? unitsCountOverride,
    int? occupiedUnitsCountOverride,
  }) {
    return PropertyModel(
      id: id,
      name: name ?? this.name,
      units: units ?? this.units,
      address: address ?? this.address,
      streetAddress: streetAddress ?? this.streetAddress,
      postcode: postcode ?? this.postcode,
      floorsInBuilding: floorsInBuilding ?? this.floorsInBuilding,
      propertyType: propertyType ?? this.propertyType,
      isHmo: isHmo ?? this.isHmo,
      yearBuilt: yearBuilt ?? this.yearBuilt,
      datePurchased: datePurchased ?? this.datePurchased,
      valuation: valuation ?? this.valuation,
      valuationDate: valuationDate ?? this.valuationDate,
      totalSizeSqft: totalSizeSqft ?? this.totalSizeSqft,
      alarmCode: alarmCode ?? this.alarmCode,
      furnishedNote: furnishedNote ?? this.furnishedNote,
      epcRating: epcRating ?? this.epcRating,
      epcExpiry: epcExpiry ?? this.epcExpiry,
      insuranceRenewal: insuranceRenewal ?? this.insuranceRenewal,
      mortgageRenewal: mortgageRenewal ?? this.mortgageRenewal,
      councilTaxBand: councilTaxBand ?? this.councilTaxBand,
      notes: notes ?? this.notes,
      photoUrls: photoUrls ?? this.photoUrls,
      floorPlanUrls: floorPlanUrls ?? this.floorPlanUrls,
      monthlyRent: monthlyRent ?? this.monthlyRent,
      unitsCountOverride: unitsCountOverride ?? this.unitsCountOverride,
      occupiedUnitsCountOverride: occupiedUnitsCountOverride ?? this.occupiedUnitsCountOverride,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropertyModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          floorPlanUrls.length == other.floorPlanUrls.length &&
          photoUrls.length == other.photoUrls.length &&
          name == other.name;

  @override
  int get hashCode => id.hashCode;
}

extension UnitOccupancyX on UnitModel {
  bool get isOccupied => tenants.isNotEmpty;

  String get occupancyLabel =>
      isOccupied ? '${tenants.length} active tenant${tenants.length > 1 ? 's' : ''}' : 'Vacant — no tenants notified';

  String? get primaryTenantAvatar => tenants.isNotEmpty ? tenants.first.avatarUrl : null;
}