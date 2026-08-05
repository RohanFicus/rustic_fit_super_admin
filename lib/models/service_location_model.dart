class ServiceLocationsResponse {
  final bool status;
  final String message;
  final List<ServiceLocation> data;

  ServiceLocationsResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ServiceLocationsResponse.fromJson(Map<String, dynamic> json) {
    return ServiceLocationsResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List?)
              ?.map((e) => ServiceLocation.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class ServiceLocationResponse {
  final bool status;
  final String message;
  final ServiceLocation? data;

  ServiceLocationResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory ServiceLocationResponse.fromJson(Map<String, dynamic> json) {
    return ServiceLocationResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? ServiceLocation.fromJson(json['data']) : null,
    );
  }
}

class ServiceLocation {
  final String id;
  final String stateName;
  final String cityName;
  final String pincode;
  final String deliveryCharge;
  final String minimumOrderAmount;
  final bool pickupAvailable;
  final bool homeVisitAvailable;
  final bool deliveryAvailable;
  final int estimatedDeliveryDays;
  final int displayOrder;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  ServiceLocation({
    required this.id,
    required this.stateName,
    required this.cityName,
    required this.pincode,
    required this.deliveryCharge,
    required this.minimumOrderAmount,
    required this.pickupAvailable,
    required this.homeVisitAvailable,
    required this.deliveryAvailable,
    required this.estimatedDeliveryDays,
    required this.displayOrder,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ServiceLocation.fromJson(Map<String, dynamic> json) {
    return ServiceLocation(
      id: json['id'] ?? '',
      stateName: json['stateName'] ?? '',
      cityName: json['cityName'] ?? '',
      pincode: json['pincode'] ?? '',
      deliveryCharge: json['deliveryCharge']?.toString() ?? '0.00',
      minimumOrderAmount: json['minimumOrderAmount']?.toString() ?? '0.00',
      pickupAvailable: json['pickupAvailable'] ?? false,
      homeVisitAvailable: json['homeVisitAvailable'] ?? false,
      deliveryAvailable: json['deliveryAvailable'] ?? false,
      estimatedDeliveryDays: json['estimatedDeliveryDays'] ?? 0,
      displayOrder: json['displayOrder'] ?? 0,
      isActive: json['isActive'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stateName': stateName,
      'cityName': cityName,
      'pincode': pincode,
      'deliveryCharge': deliveryCharge,
      'minimumOrderAmount': minimumOrderAmount,
      'pickupAvailable': pickupAvailable,
      'homeVisitAvailable': homeVisitAvailable,
      'deliveryAvailable': deliveryAvailable,
      'estimatedDeliveryDays': estimatedDeliveryDays,
      'displayOrder': displayOrder,
      'isActive': isActive,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
