class TailorsResponse {
  final bool status;
  final String message;
  final List<Tailor> data;

  TailorsResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory TailorsResponse.fromJson(Map<String, dynamic> json) {
    return TailorsResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List?)
              ?.map((e) => Tailor.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class Tailor {
  final String id;
  final String tailorCode;
  final String userId;
  final String firstName;
  final String lastName;
  final String email;
  final String mobile;
  final String countryCode;
  final String profileImage;
  final int experienceYears;
  final String specialization;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final String rating;
  final int completedOrders;
  final String totalEarnings;
  final String visitCharge;
  final String stitchingCommissionPercent;
  final bool isAvailable;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  Tailor({
    required this.id,
    required this.tailorCode,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.mobile,
    required this.countryCode,
    required this.profileImage,
    required this.experienceYears,
    required this.specialization,
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
    required this.rating,
    required this.completedOrders,
    required this.totalEarnings,
    required this.visitCharge,
    required this.stitchingCommissionPercent,
    required this.isAvailable,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory Tailor.fromJson(Map<String, dynamic> json) {
    return Tailor(
      id: json['id'] ?? '',
      tailorCode: json['tailorCode'] ?? '',
      userId: json['userId'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      mobile: json['mobile'] ?? '',
      countryCode: json['countryCode'] ?? '',
      profileImage: json['profileImage'] ?? '',
      experienceYears: json['experienceYears'] ?? 0,
      specialization: json['specialization'] ?? '',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      pincode: json['pincode'] ?? '',
      rating: json['rating']?.toString() ?? '0.00',
      completedOrders: json['completedOrders'] ?? 0,
      totalEarnings: json['totalEarnings']?.toString() ?? '0.00',
      visitCharge: json['visitCharge']?.toString() ?? '0.00',
      stitchingCommissionPercent: json['stitchingCommissionPercent']?.toString() ?? '0.00',
      isAvailable: json['isAvailable'] ?? false,
      isActive: json['isActive'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }
}
