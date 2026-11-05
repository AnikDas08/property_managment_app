class UserProfileModel {
  final String id;
  final String name;
  final String role;
  final String email;
  final String? profileImage;
  final String? gender;
  final String? status;
  final bool verified;
  final String? nidPhoto;
  final String? timezone;

  const UserProfileModel({
    required this.id,
    required this.name,
    required this.role,
    required this.email,
    this.profileImage,
    this.gender,
    this.status,
    this.verified = false,
    this.nidPhoto,
    this.timezone,
  });

  String get roleLabel {
    switch (role.toLowerCase()) {
      case 'tenant':
        return 'Tenant';
      case 'contractor':
        return 'Contractor';
      case 'landlord':
      default:
        return 'Landlord';
    }
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    String? image = json['profileImage']?.toString() ??
        json['avatarUrl']?.toString();
    if (image != null &&
        (image.isEmpty || image.toLowerCase().contains('null'))) {
      image = null;
    }

    String? nid = json['nidPhoto']?.toString();
    if (nid != null &&
        (nid.isEmpty || nid.toLowerCase().contains('null'))) {
      nid = null;
    }

    return UserProfileModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      profileImage: image,
      gender: json['gender']?.toString(),
      status: json['status']?.toString(),
      verified: json['verified'] == true,
      nidPhoto: nid,
      timezone: json['timezone']?.toString(),
    );
  }
}
