// lib/screens/UserScreen/LandlordAllScreen/Maintenance/model/contractor_model.dart
import 'package:flutter/material.dart';
import '../../../../../../constant/app_api_url.dart';

class ReviewModel {
  final String id;
  final String reviewerName;
  final String? reviewerImage;
  final double rating;
  final String comment;
  final String jobLabel;
  final String jobId;
  final String dateLabel;
  const ReviewModel({
    required this.id,
    required this.reviewerName,
    this.reviewerImage,
    required this.rating,
    required this.comment,
    required this.jobLabel,
    this.jobId = '',
    required this.dateLabel,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final tenant = json['tenant'] is Map
        ? json['tenant'] as Map
        : null;
    final maintenance = json['maintenance'] is Map
        ? json['maintenance'] as Map
        : null;

    final name = tenant?['name']?.toString() ??
        json['reviewerName']?.toString() ??
        'Tenant';

    String? image = tenant?['profileImage']?.toString();
    if (image != null &&
        (image.isEmpty || image.toLowerCase().contains('null'))) {
      image = null;
    }

    final issueTitle = maintenance?['issueTitle']?.toString() ?? '';
    final jobId = maintenance?['jobId']?.toString() ?? '';
    final jobLabel = issueTitle.isNotEmpty
        ? issueTitle
        : (jobId.isNotEmpty ? jobId : 'Maintenance job');

    final createdAt = json['createdAt']?.toString() ??
        maintenance?['completedAt']?.toString();

    return ReviewModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      reviewerName: name,
      reviewerImage: image,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      comment: json['feedback']?.toString() ??
          json['comment']?.toString() ??
          '',
      jobLabel: jobLabel,
      jobId: jobId,
      dateLabel: _formatDateLabel(createdAt),
    );
  }

  static String _formatDateLabel(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return raw;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }
}

class ContractorModel {
  final String id;
  /// User account id for chat (`participant`). Falls back to [id] when absent.
  final String userId;
  final String name;
  final String roleLabel;
  final Color roleColor;
  final String? avatarUrl;
  final String? phone;
  final String? email;
  final String? companyName;
  final String? personalMessage;
  final String? status;
  final bool isSuggested;
  final bool isVerified;
  final double? rating;
  final int totalReviews;
  final bool isOnline;
  final List<ReviewModel> reviews;
  final List<String> trades;

  const ContractorModel({
    required this.id,
    this.userId = '',
    required this.name,
    required this.roleLabel,
    required this.roleColor,
    this.avatarUrl,
    this.phone,
    this.email,
    this.companyName,
    this.personalMessage,
    this.status,
    this.isSuggested = false,
    this.isVerified = false,
    this.rating,
    this.totalReviews = 0,
    this.isOnline = false,
    this.reviews = const [],
    this.trades = const [],
  });

  String get chatParticipantId =>
      userId.isNotEmpty ? userId : id;

  factory ContractorModel.fromJson(Map<String, dynamic> json) {
    final contractor = json['contractor'] is Map
        ? json['contractor'] as Map
        : null;
    final user = json['user'] is Map
        ? json['user'] as Map
        : (contractor?['user'] is Map ? contractor!['user'] as Map : null);

    // Top-level relation id — used for detail / reviews / list.
    final id = json['_id']?.toString() ??
        json['id']?.toString() ??
        contractor?['_id']?.toString() ??
        contractor?['id']?.toString() ??
        '';

    // Nested contractor user id — used only as chat `participant`.
    final userId = json['contractorId']?.toString() ??
        contractor?['_id']?.toString() ??
        contractor?['id']?.toString() ??
        user?['_id']?.toString() ??
        user?['id']?.toString() ??
        json['userId']?.toString() ??
        '';

    final name = json['name']?.toString() ??
        contractor?['name']?.toString() ??
        user?['name']?.toString() ??
        json['companyName']?.toString() ??
        '';

    final email = json['email']?.toString() ??
        contractor?['email']?.toString() ??
        user?['email']?.toString();
    final phone = json['phone']?.toString() ??
        json['phoneNumber']?.toString() ??
        json['contactNumber']?.toString() ??
        json['mobile']?.toString() ??
        contractor?['phone']?.toString() ??
        contractor?['phoneNumber']?.toString() ??
        contractor?['contactNumber']?.toString() ??
        contractor?['mobile']?.toString() ??
        user?['phone']?.toString() ??
        user?['phoneNumber']?.toString() ??
        user?['contactNumber']?.toString() ??
        user?['mobile']?.toString();
    final companyName = json['companyName']?.toString() ??
        contractor?['companyName']?.toString();

    String? avatar = json['profileImage']?.toString() ??
        contractor?['profileImage']?.toString() ??
        user?['profileImage']?.toString() ??
        json['avatarUrl']?.toString();
    if (avatar != null &&
        (avatar.isEmpty || avatar.toLowerCase().contains('null'))) {
      avatar = null;
    } else if (avatar != null) {
      final resolved = AppApiUrl.resolveImageUrl(avatar);
      avatar = resolved.isEmpty ? null : resolved;
    }

    final trades = <String>[];
    if (json['trades'] is List) {
      for (final t in json['trades'] as List) {
        if (t is Map) {
          final tradeName = t['name']?.toString() ?? '';
          if (tradeName.isNotEmpty) trades.add(tradeName);
        } else if (t != null) {
          trades.add(t.toString());
        }
      }
    }

    final roleLabel = trades.isNotEmpty
        ? trades.first
        : (json['roleLabel']?.toString() ??
            companyName ??
            'Contractor');

    final verified = json['verified'] == true ||
        contractor?['verified'] == true ||
        json['isVerified'] == true;

    double? rating = (json['rating'] as num?)?.toDouble() ??
        (json['averageRating'] as num?)?.toDouble() ??
        (contractor?['rating'] as num?)?.toDouble() ??
        (contractor?['averageRating'] as num?)?.toDouble();
    int totalReviews = (json['totalReviews'] as num?)?.toInt() ??
        (contractor?['totalReviews'] as num?)?.toInt() ??
        0;

    if (json['reviewSummary'] is Map) {
      final summary = json['reviewSummary'] as Map;
      rating ??= (summary['averageRating'] as num?)?.toDouble();
      totalReviews = (summary['totalReviews'] as num?)?.toInt() ?? totalReviews;
    }
    if (json['summary'] is Map) {
      final summary = json['summary'] as Map;
      rating ??= (summary['averageRating'] as num?)?.toDouble();
      totalReviews = (summary['totalReviews'] as num?)?.toInt() ?? totalReviews;
    }

    final status = json['status']?.toString() ??
        contractor?['status']?.toString();
    final isOnline = status?.toLowerCase() == 'active';

    final isSuggested = json['isSuggested'] == true;

    return ContractorModel(
      id: id,
      userId: userId,
      name: name,
      roleLabel: roleLabel,
      roleColor: _colorForTrade(roleLabel),
      avatarUrl: avatar,
      phone: phone,
      email: email,
      companyName: companyName,
      personalMessage: json['personalMessage']?.toString(),
      status: status,
      isSuggested: isSuggested,
      isVerified: verified,
      rating: rating,
      totalReviews: totalReviews,
      isOnline: isOnline,
      trades: trades,
    );
  }

  ContractorModel copyWith({
    double? rating,
    int? totalReviews,
    List<ReviewModel>? reviews,
  }) {
    return ContractorModel(
      id: id,
      userId: userId,
      name: name,
      roleLabel: roleLabel,
      roleColor: roleColor,
      avatarUrl: avatarUrl,
      phone: phone,
      email: email,
      companyName: companyName,
      personalMessage: personalMessage,
      status: status,
      isSuggested: isSuggested,
      isVerified: isVerified,
      rating: rating ?? this.rating,
      totalReviews: totalReviews ?? this.totalReviews,
      isOnline: isOnline,
      reviews: reviews ?? this.reviews,
      trades: trades,
    );
  }

  static Color _colorForTrade(String trade) {
    final t = trade.toLowerCase();
    if (t.contains('electric')) return const Color(0xFF7C3AED);
    if (t.contains('heat') || t.contains('gas')) return const Color(0xFFEA580C);
    if (t.contains('plumb')) return const Color(0xFF2563EB);
    if (t.contains('roof')) return const Color(0xFF0F766E);
    if (t.contains('paint')) return const Color(0xFFDB2777);
    if (t.contains('carpent')) return const Color(0xFFB45309);
    return const Color(0xFF2563EB);
  }
}
