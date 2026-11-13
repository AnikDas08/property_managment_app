import 'package:get/get.dart';
import 'package:imusa04_landlord_app/constant/app_api_url.dart';
import 'package:imusa04_landlord_app/service/api/api_service.dart';
import 'package:imusa04_landlord_app/utils/log_print.dart';

class ReviewSummary {
  final double averageRating;
  final int totalReviews;
  final Map<int, int> ratingDistribution;

  const ReviewSummary({
    this.averageRating = 0.0,
    this.totalReviews = 0,
    this.ratingDistribution = const {5: 0, 4: 0, 3: 0, 2: 0, 1: 0},
  });
}

class ReviewItem {
  final String id;
  final String initials;
  final String name;
  final String role;
  final String? profileImage;
  final String timeAgo;
  final int stars;
  final String issueTitle;
  final String description;

  ReviewItem({
    required this.id,
    required this.initials,
    required this.name,
    required this.role,
    this.profileImage,
    required this.timeAgo,
    required this.stars,
    required this.issueTitle,
    required this.description,
  });
}

class ReviewsController extends GetxController {
  final RxBool isLoading = false.obs;
  final Rx<ReviewSummary> summary = const ReviewSummary().obs;
  final RxList<ReviewItem> reviews = <ReviewItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchMyReviews();
  }

  Future<void> fetchMyReviews() async {
    isLoading.value = true;
    try {
      final response = await ApiServices.instance.getServices(
        AppApiUrl.instance.contractorMyReviews,
      );

      appLog("Contractor Reviews Response: $response");

      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data != null && data is Map<String, dynamic>) {
          // Parse summary
          if (data['summary'] != null && data['summary'] is Map<String, dynamic>) {
            final sMap = data['summary'] as Map<String, dynamic>;
            final avg = double.tryParse(sMap['averageRating']?.toString() ?? '0') ?? 0.0;
            final total = int.tryParse(sMap['totalReviews']?.toString() ?? '0') ?? 0;

            final Map<int, int> dist = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
            if (sMap['ratingDistribution'] != null && sMap['ratingDistribution'] is Map) {
              final distMap = sMap['ratingDistribution'] as Map<dynamic, dynamic>;
              distMap.forEach((key, val) {
                final k = int.tryParse(key.toString());
                final v = int.tryParse(val.toString());
                if (k != null && v != null && dist.containsKey(k)) {
                  dist[k] = v;
                }
              });
            }

            summary.value = ReviewSummary(
              averageRating: avg,
              totalReviews: total,
              ratingDistribution: dist,
            );
          }

          // Parse reviews list
          if (data['reviews'] != null && data['reviews'] is List) {
            final List<dynamic> list = data['reviews'];
            reviews.value = list.map((item) {
              final Map<String, dynamic> rMap = item as Map<String, dynamic>;

              final tenantMap = rMap['tenant'] as Map<String, dynamic>?;
              final landlordMap = rMap['landlord'] as Map<String, dynamic>?;
              final userMap = tenantMap ?? landlordMap ?? (rMap['user'] as Map<String, dynamic>?);

              final String name = userMap?['name']?.toString() ?? 'User';
              final String rawRole = userMap?['role']?.toString() ?? (tenantMap != null ? 'tenant' : 'landlord');
              final String role = rawRole.isNotEmpty
                  ? rawRole[0].toUpperCase() + rawRole.substring(1).toLowerCase()
                  : 'User';
              final String? profileImg = userMap?['profileImage']?.toString();

              final maintenanceMap = rMap['maintenance'] as Map<String, dynamic>?;
              final String issueTitle = maintenanceMap?['issueTitle']?.toString() ??
                  maintenanceMap?['title']?.toString() ??
                  'Maintenance Issue';

              final int rating = int.tryParse(rMap['rating']?.toString() ?? '5') ?? 5;
              final String feedback = rMap['feedback']?.toString() ?? rMap['description']?.toString() ?? '';
              final String timeLabel = rMap['timeAgo']?.toString() ?? _formatTimeAgo(rMap['createdAt']?.toString());

              return ReviewItem(
                id: rMap['_id']?.toString() ?? '',
                initials: _getInitials(name),
                name: name,
                role: role,
                profileImage: profileImg,
                timeAgo: timeLabel,
                stars: rating,
                issueTitle: issueTitle,
                description: feedback,
              );
            }).toList();
          }
        }
      }
    } catch (e) {
      errorLog('fetchMyReviews error', e);
    } finally {
      isLoading.value = false;
    }
  }

  String _getInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'U';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return trimmed.substring(0, trimmed.length >= 2 ? 2 : 1).toUpperCase();
  }

  String _formatTimeAgo(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'Recently';
    final dateTime = DateTime.tryParse(dateStr);
    if (dateTime == null) return dateStr;
    final diff = DateTime.now().difference(dateTime);

    if (diff.inDays >= 30) {
      final months = (diff.inDays / 30).floor();
      return '${months}m ago';
    } else if (diff.inDays >= 7) {
      final weeks = (diff.inDays / 7).floor();
      return '${weeks}w ago';
    } else if (diff.inDays >= 1) {
      return '${diff.inDays}d ago';
    } else if (diff.inHours >= 1) {
      return '${diff.inHours}h ago';
    } else if (diff.inMinutes >= 1) {
      return '${diff.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
