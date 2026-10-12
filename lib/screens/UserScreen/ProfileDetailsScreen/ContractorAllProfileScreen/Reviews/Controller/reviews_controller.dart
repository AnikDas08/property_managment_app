import 'package:get/get.dart';

class ReviewItem {
  final String initials;
  final String name;
  final String role;
  final String timeAgo;
  final int stars;
  final String issueTitle;
  final String description;

  ReviewItem({
    required this.initials,
    required this.name,
    required this.role,
    required this.timeAgo,
    required this.stars,
    required this.issueTitle,
    required this.description,
  });
}

class ReviewsController extends GetxController {
  final List<ReviewItem> reviews = [
    ReviewItem(
      initials: "SJ",
      name: "Sarah Johnson",
      role: "Tenant",
      timeAgo: "2 days ago",
      stars: 5,
      issueTitle: "Kitchen sink leaking",
      description: "Fixed the kitchen pipe leak under 45 mins! Extremely punctual, clean worker, and polite demeanor.",
    ),
    ReviewItem(
      initials: "MS",
      name: "Marcus Sterling",
      role: "Landlord",
      timeAgo: "1 week ago",
      stars: 5,
      issueTitle: "Boiler not working",
      description: "Excellent service on short notice. Replaced boiler valve and provided safety certificate promptly.",
    ),
    ReviewItem(
      initials: "DM",
      name: "David Miller",
      role: "Tenant",
      timeAgo: "2 weeks ago",
      stars: 4,
      issueTitle: "Window latch broken",
      description: "Great communication and fair quote for the window latch replacement. Very happy with the result.",
    ),
    ReviewItem(
      initials: "ER",
      name: "Elena Rostova",
      role: "Landlord",
      timeAgo: "3 weeks ago",
      stars: 5,
      issueTitle: "Radiator not heating",
      description: "Arrived right on time for radiator bleeding. Highly recommend for any property maintenance.",
    ),
    ReviewItem(
      initials: "JW",
      name: "James Wilson",
      role: "Tenant",
      timeAgo: "1 month ago",
      stars: 5,
      issueTitle: "Tap replacement",
      description: "Tap replacement went smoothly.",
    ),
  ];
}
