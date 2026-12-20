/// API list wrapper for `GET /admin/delivery-partner`.
class DeliveryPartnersResponse {
  final bool status;
  final String message;
  final List<DeliveryPartner> data;

  DeliveryPartnersResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory DeliveryPartnersResponse.fromJson(Map<String, dynamic> json) {
    return DeliveryPartnersResponse(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      data: (json['data'] as List?)
              ?.whereType<Map>()
              .map(
                (e) => DeliveryPartner.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList() ??
          [],
    );
  }
}

/// API single-item wrapper for `POST /admin/delivery-partner`.
class DeliveryPartnerResponse {
  final bool status;
  final String message;
  final DeliveryPartner? data;

  DeliveryPartnerResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory DeliveryPartnerResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return DeliveryPartnerResponse(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      data: rawData is Map
          ? DeliveryPartner.fromJson(Map<String, dynamic>.from(rawData))
          : null,
    );
  }
}

/// Delivery partner profile returned by `/admin/delivery-partner`.
class DeliveryPartner {
  final String id;
  final String partnerCode;
  final String userId;
  final String firstName;
  final String lastName;
  final String email;
  final String mobile;
  final String countryCode;
  final String profileImage;
  final String vehicleType;
  final String vehicleNumber;
  final String drivingLicenseNumber;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final String rating;
  final int completedDeliveries;
  final String totalEarnings;
  final String deliveryChargePerOrder;
  final bool isAvailable;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  DeliveryPartner({
    required this.id,
    required this.partnerCode,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.mobile,
    required this.countryCode,
    required this.profileImage,
    this.vehicleType = '',
    this.vehicleNumber = '',
    this.drivingLicenseNumber = '',
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
    required this.rating,
    required this.completedDeliveries,
    required this.totalEarnings,
    required this.deliveryChargePerOrder,
    required this.isAvailable,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName'.trim();

  String get formattedPhone {
    final trimmedMobile = mobile.trim();
    if (trimmedMobile.isEmpty) return 'N/A';
    final trimmedCode = countryCode.trim();
    if (trimmedCode.isEmpty) return trimmedMobile;
    final normalizedCode =
        trimmedCode.startsWith('+') ? trimmedCode : '+$trimmedCode';
    return '$normalizedCode $trimmedMobile';
  }

  double get ratingValue => double.tryParse(rating) ?? 0.0;
  double get earningsValue => double.tryParse(totalEarnings) ?? 0.0;
  double get chargePerOrderValue =>
      double.tryParse(deliveryChargePerOrder) ?? 0.0;

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  factory DeliveryPartner.fromJson(Map<String, dynamic> json) {
    return DeliveryPartner(
      id: json['id']?.toString() ?? '',
      partnerCode: json['partnerCode']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      countryCode: json['countryCode']?.toString() ?? '',
      profileImage: json['profileImage']?.toString() ?? '',
      vehicleType: json['vehicleType']?.toString() ?? '',
      vehicleNumber: json['vehicleNumber']?.toString() ?? '',
      drivingLicenseNumber: json['drivingLicenseNumber']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      pincode: json['pincode']?.toString() ?? '',
      rating: json['rating']?.toString() ?? '0.00',
      completedDeliveries: _parseInt(json['completedDeliveries']),
      totalEarnings: json['totalEarnings']?.toString() ?? '0.00',
      deliveryChargePerOrder:
          json['deliveryChargePerOrder']?.toString() ?? '0.00',
      isAvailable: json['isAvailable'] == true,
      isActive: json['isActive'] == true,
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
    );
  }
}
