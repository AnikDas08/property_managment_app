// lib/screens/UserScreen/LandlordAllScreen/PropertyDetail/model/property_detail_model.dart
import 'package:flutter/material.dart';
import 'package:imusa04_landlord_app/utils/currency_utils.dart';

class UnitDetailModel {
  final String id;
  final String label;
  final String floorLabel;
  final String bedBathLabel;
  final double rent;
  final bool isOccupied;
  final String? photoUrl;
  final String? tenantId;
  final String? status;
  final String? formattedRent;
  final int? beds;
  final int? baths;
  final int? sqft;
  final String? unitType;
  final String? furnished;
  final Map<String, dynamic>? rawData;

  const UnitDetailModel({
    required this.id,
    required this.label,
    required this.floorLabel,
    required this.bedBathLabel,
    required this.rent,
    required this.isOccupied,
    this.photoUrl,
    this.tenantId,
    this.status,
    this.formattedRent,
    this.beds,
    this.baths,
    this.sqft,
    this.unitType,
    this.furnished,
    this.rawData,
  });

  factory UnitDetailModel.fromJson(Map<String, dynamic> json) {
    final id = json['_id']?.toString() ?? json['id']?.toString() ?? '';
    final label = json['unitName']?.toString() ?? json['label']?.toString() ?? '';
    final floorVal = json['floor']?.toString() ?? '';
    final floorLabel = floorVal.isNotEmpty
        ? 'Floor $floorVal'
        : (json['floorLabel']?.toString() ?? '');

    final beds = (json['beds'] as num?)?.toInt() ?? 0;
    final baths = (json['baths'] as num?)?.toInt() ?? 0;
    final sqft = (json['sqft'] as num?)?.toInt();

    final parts = <String>[];
    if (beds > 0) parts.add('$beds Bed${beds > 1 ? 's' : ''}');
    if (baths > 0) parts.add('$baths Bath${baths > 1 ? 's' : ''}');
    if (sqft != null && sqft > 0) parts.add('$sqft sqft');
    if (floorVal.isNotEmpty) parts.add('Floor $floorVal');

    final bedBath = parts.isNotEmpty
        ? parts.join(' · ')
        : (json['bedBathLabel']?.toString() ?? '');

    final rent = (json['rentPerMonth'] as num?)?.toDouble() ??
        (json['rent'] as num?)?.toDouble() ??
        (json['monthlyRent'] as num?)?.toDouble() ??
        0.0;

    final isOccupied = json['isOccupied'] == true ||
        (json['status']?.toString().toLowerCase() == 'occupied') ||
        json['tenant'] != null;

    String? photo;
    if (json['flatPhotos'] is List && (json['flatPhotos'] as List).isNotEmpty) {
      photo = (json['flatPhotos'] as List).first.toString();
    } else if (json['photoUrl'] != null) {
      photo = json['photoUrl'].toString();
    }

    String? tenantId;
    if (json['tenant'] is Map) {
      tenantId =
          json['tenant']['_id']?.toString() ?? json['tenant']['id']?.toString();
    } else if (json['tenant'] is String) {
      tenantId = json['tenant'].toString();
    }

    return UnitDetailModel(
      id: id,
      label: label,
      floorLabel: floorLabel,
      bedBathLabel: bedBath,
      rent: rent,
      isOccupied: isOccupied,
      photoUrl: photo,
      tenantId: tenantId,
      status: json['status']?.toString(),
      formattedRent: toGbpOrNull(json['formattedRentPerMonth']?.toString() ??
          json['formattedRent']?.toString()),
      beds: beds,
      baths: baths,
      sqft: sqft,
      unitType: json['unitType']?.toString(),
      furnished: json['furnished']?.toString(),
      rawData: json,
    );
  }

  String get displayTitle {
    String tenantName = '';
    if (rawData != null && rawData!['tenant'] is Map) {
      tenantName = rawData!['tenant']['name']?.toString() ?? '';
    }
    if (tenantName.isNotEmpty) {
      return '$label · $tenantName';
    }
    return label;
  }
}

class FloorGroupModel {
  final String floorLabel;
  final List<UnitDetailModel> units;
  const FloorGroupModel({required this.floorLabel, required this.units});
}

class PropertyTenantModel {
  final String id;
  final String name;
  final String? avatarUrl;
  final String unitLabel;
  final String? flatId;
  final double rent;
  final bool isActive;
  final String email;
  final String? phone;
  final String? emergencyContact;
  final String? address;
  final String status;
  final String? formattedRent;
  final DateTime? leaseStartDate;
  final DateTime? leaseEndDate;
  final double? securityDeposit;
  final double? advanceRent;
  final String? depositProtectionScheme;
  final String? personalMessage;
  final String? nidPhoto;
  final String? nidNumber;
  final String? dateOfBirth;
  final Map<String, dynamic>? rawData;

  const PropertyTenantModel({
    required this.id,
    required this.name,
    this.avatarUrl,
    required this.unitLabel,
    this.flatId,
    required this.rent,
    this.isActive = true,
    this.email = '',
    this.phone,
    this.emergencyContact,
    this.address,
    this.status = 'active',
    this.formattedRent,
    this.leaseStartDate,
    this.leaseEndDate,
    this.securityDeposit,
    this.advanceRent,
    this.depositProtectionScheme,
    this.personalMessage,
    this.nidPhoto,
    this.nidNumber,
    this.dateOfBirth,
    this.rawData,
  });

  factory PropertyTenantModel.fromJson(Map<String, dynamic> json) {
    final id = json['_id']?.toString() ?? json['id']?.toString() ?? '';
    final name = json['name']?.toString() ?? '';
    final email = json['email']?.toString() ?? '';
    final phone = json['phone']?.toString();
    final emergency = json['emergencyContact']?.toString();
    final address = json['address']?.toString();
    final status = json['status']?.toString() ?? 'active';
    final rent = (json['rentAmount'] as num?)?.toDouble() ??
        (json['rent'] as num?)?.toDouble() ??
        0.0;

    String unit = '';
    String? flatId;
    if (json['flat'] is Map) {
      unit = json['flat']['unitName']?.toString() ?? '';
      flatId = json['flat']['_id']?.toString() ??
          json['flat']['id']?.toString();
    } else if (json['flat'] is String) {
      flatId = json['flat'].toString();
    } else if (json['flatId'] != null) {
      flatId = json['flatId'].toString();
    }
    if (json['unitLabel'] != null && unit.isEmpty) {
      unit = json['unitLabel'].toString();
    }

    String? avatar = json['profileImage']?.toString();
    if (avatar == null || avatar.isEmpty || avatar.toLowerCase().contains("null")) {
      avatar = json['avatarUrl']?.toString();
    }

    String? nidPhoto = json['nidPhoto']?.toString() ??
        json['nidImage']?.toString() ??
        json['nidUrl']?.toString() ??
        json['nidProof']?.toString();

    String? nidNumber = json['nidNumber']?.toString() ??
        json['documentNo']?.toString();

    final nidVal = json['nid']?.toString();
    if (nidVal != null &&
        nidVal.isNotEmpty &&
        !nidVal.toLowerCase().contains("null")) {
      if (nidVal.contains('/') ||
          nidVal.toLowerCase().endsWith('.png') ||
          nidVal.toLowerCase().endsWith('.jpg') ||
          nidVal.toLowerCase().endsWith('.jpeg') ||
          nidVal.toLowerCase().endsWith('.pdf')) {
        nidPhoto ??= nidVal;
      } else {
        nidNumber ??= nidVal;
      }
    }

    if (nidPhoto != null &&
        (nidPhoto.isEmpty || nidPhoto.toLowerCase().contains("null"))) {
      nidPhoto = null;
    }

    final dob = json['dateOfBirth']?.toString() ?? json['dob']?.toString();

    return PropertyTenantModel(
      id: id,
      name: name,
      avatarUrl: avatar,
      unitLabel: unit,
      flatId: flatId,
      rent: rent,
      isActive: status.toLowerCase() == 'active',
      email: email,
      phone: phone,
      emergencyContact: emergency,
      address: address,
      status: status,
      formattedRent: toGbpOrNull(json['formattedRent']?.toString()),
      leaseStartDate: json['leaseStartDate'] != null
          ? DateTime.tryParse(json['leaseStartDate'].toString())
          : null,
      leaseEndDate: json['leaseEndDate'] != null
          ? DateTime.tryParse(json['leaseEndDate'].toString())
          : null,
      securityDeposit: (json['securityDeposit'] as num?)?.toDouble(),
      advanceRent: (json['advanceRent'] as num?)?.toDouble(),
      depositProtectionScheme: json['depositProtectionScheme']?.toString(),
      personalMessage: json['personalMessage']?.toString(),
      nidPhoto: nidPhoto,
      nidNumber: nidNumber,
      dateOfBirth: dob,
      rawData: json,
    );
  }
}

class TenantDetailModel {
  final String id;
  final String fullName;
  final String? avatarUrl;
  final bool isActive;
  final String unitLabel;
  final String? flatId;
  final String propertyName;
  final String dateOfBirth;
  final String nid;
  final String email;
  final String phone;
  final String emergencyContact;
  final String address;
  final String nidProofFileName;
  final String? nidPhoto;
  final String depositSummary;
  final String keysSummary;
  final String buildingInfoSummary;
  final int documentsCount;
  final String? latestNoteSummary;
  final String? latestNoteDateLabel;
  final LeaseAgreementModel leaseAgreement;
  final DepositInfoModel deposit;
  final PaymentsHistoryModel paymentsHistory;
  final List<KeySetModel> keySets;
  final List<TenantNoteModel> notes;
  final List<TenantDocumentModel> documents;

  const TenantDetailModel({
    required this.id,
    required this.fullName,
    this.avatarUrl,
    this.isActive = true,
    required this.unitLabel,
    this.flatId,
    required this.propertyName,
    required this.dateOfBirth,
    required this.nid,
    required this.email,
    required this.phone,
    required this.emergencyContact,
    required this.address,
    required this.nidProofFileName,
    this.nidPhoto,
    required this.depositSummary,
    required this.keysSummary,
    required this.buildingInfoSummary,
    required this.documentsCount,
    this.latestNoteSummary,
    this.latestNoteDateLabel,
    required this.leaseAgreement,
    required this.deposit,
    required this.paymentsHistory,
    required this.keySets,
    required this.notes,
    required this.documents,
  });

  TenantDetailModel copyWith({
    String? keysSummary,
    List<KeySetModel>? keySets,
    String? flatId,
    List<TenantNoteModel>? notes,
    String? latestNoteSummary,
    String? latestNoteDateLabel,
  }) {
    return TenantDetailModel(
      id: id,
      fullName: fullName,
      avatarUrl: avatarUrl,
      isActive: isActive,
      unitLabel: unitLabel,
      flatId: flatId ?? this.flatId,
      propertyName: propertyName,
      dateOfBirth: dateOfBirth,
      nid: nid,
      email: email,
      phone: phone,
      emergencyContact: emergencyContact,
      address: address,
      nidProofFileName: nidProofFileName,
      nidPhoto: nidPhoto,
      depositSummary: depositSummary,
      keysSummary: keysSummary ?? this.keysSummary,
      buildingInfoSummary: buildingInfoSummary,
      documentsCount: documentsCount,
      latestNoteSummary: latestNoteSummary ?? this.latestNoteSummary,
      latestNoteDateLabel: latestNoteDateLabel ?? this.latestNoteDateLabel,
      leaseAgreement: leaseAgreement,
      deposit: deposit,
      paymentsHistory: paymentsHistory,
      keySets: keySets ?? this.keySets,
      notes: notes ?? this.notes,
      documents: documents,
    );
  }
}

class KeySetModel {
  final String id;
  final String keyType;
  final int quantity;
  final String location;
  final String heldBy;
  const KeySetModel({required this.id, required this.keyType, required this.quantity, required this.location, required this.heldBy});
}

class TenantNoteModel {
  final String id;
  final String text;
  final String dateLabel;
  final String authorLabel;
  const TenantNoteModel({required this.id, required this.text, required this.dateLabel, required this.authorLabel});
}

class TenantDocumentModel {
  final String id;
  final String fileName;
  final String dateLabel;
  final String categoryLabel;
  const TenantDocumentModel({required this.id, required this.fileName, required this.dateLabel, required this.categoryLabel});
}

class PaymentHistoryEntryModel {
  final String label;
  final String dueDateLabel;
  final double amount;
  final bool isPaid;
  const PaymentHistoryEntryModel({required this.label, required this.dueDateLabel, required this.amount, this.isPaid = true});
}

class DepositInfoModel {
  final double monthlyRent;
  final double dueCharges;
  final String nextMonthLabel;
  final double nextMonthAmount;
  final double depositAmount;
  final String moveInDate;
  final String scheme;
  final String leaseEndsDate;
  const DepositInfoModel({
    required this.monthlyRent, required this.dueCharges, required this.nextMonthLabel, required this.nextMonthAmount,
    required this.depositAmount, required this.moveInDate, required this.scheme, required this.leaseEndsDate,
  });
}

class PaymentsHistoryModel {
  final double lastPayment;
  final String lastPaymentDate;
  final double nextDue;
  final String nextDueDate;
  final double depositHeld;
  final double advancePaid;
  final List<PaymentHistoryEntryModel> stillDue;
  final List<PaymentHistoryEntryModel> monthly;
  const PaymentsHistoryModel({
    required this.lastPayment, required this.lastPaymentDate, required this.nextDue, required this.nextDueDate,
    required this.depositHeld, required this.advancePaid, required this.stillDue, required this.monthly,
  });
}

class LeaseAgreementModel {
  final String documentName;
  final String issuedDate;
  final String landlordName;
  const LeaseAgreementModel({required this.documentName, required this.issuedDate, required this.landlordName});
}

enum DepositScheme { myDeposits, securityDeposits }

extension DepositSchemeX on DepositScheme {
  String get label => switch (this) {
    DepositScheme.myDeposits => 'MyDeposits',
    DepositScheme.securityDeposits => 'Security Deposits',
  };

  String get apiKey => switch (this) {
    DepositScheme.myDeposits => 'my_deposits',
    DepositScheme.securityDeposits => 'security_deposit',
  };
}

enum UploadDocCategory { tenancyAgreement, gasSafety, electrical, epc, depositProtection, howToRent, other }

extension UploadDocCategoryX on UploadDocCategory {
  String get label => switch (this) {
    UploadDocCategory.tenancyAgreement => 'Tenancy agreement',
    UploadDocCategory.gasSafety => 'Gas safety (CP12)',
    UploadDocCategory.electrical => 'Electrical (EICR)',
    UploadDocCategory.epc => 'EPC certificate',
    UploadDocCategory.depositProtection => 'Deposit protection',
    UploadDocCategory.howToRent => 'How to Rent guide',
    UploadDocCategory.other => 'Other file',
  };

  IconData get icon => switch (this) {
    UploadDocCategory.tenancyAgreement => Icons.description_outlined,
    UploadDocCategory.gasSafety => Icons.local_fire_department_outlined,
    UploadDocCategory.electrical => Icons.bolt_outlined,
    UploadDocCategory.epc => Icons.eco_outlined,
    UploadDocCategory.depositProtection => Icons.shield_outlined,
    UploadDocCategory.howToRent => Icons.menu_book_outlined,
    UploadDocCategory.other => Icons.insert_drive_file_outlined,
  };

  Color get iconColor => switch (this) {
    UploadDocCategory.tenancyAgreement => const Color(0xFF1A73E8),
    UploadDocCategory.gasSafety => const Color(0xFFD93025),
    UploadDocCategory.electrical => const Color(0xFFF57C00),
    UploadDocCategory.epc => const Color(0xFF1E8E3E),
    UploadDocCategory.depositProtection => const Color(0xFF1E8E3E),
    UploadDocCategory.howToRent => const Color(0xFF1A73E8),
    UploadDocCategory.other => const Color(0xFF64748B),
  };

  Color get bgColor => switch (this) {
    UploadDocCategory.tenancyAgreement => const Color(0xFFEBF3FF),
    UploadDocCategory.gasSafety => const Color(0xFFFDE8E8),
    UploadDocCategory.electrical => const Color(0xFFFEF3E8),
    UploadDocCategory.epc => const Color(0xFFE6F4EA),
    UploadDocCategory.depositProtection => const Color(0xFFE6F4EA),
    UploadDocCategory.howToRent => const Color(0xFFE8F0FE),
    UploadDocCategory.other => const Color(0xFFF1F5F9),
  };
}