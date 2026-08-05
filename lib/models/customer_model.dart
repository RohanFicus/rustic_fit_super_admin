class CustomersResponse {
  final bool status;
  final String message;
  final List<Customer> data;

  CustomersResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory CustomersResponse.fromJson(Map<String, dynamic> json) {
    return CustomersResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List?)
              ?.map((e) => Customer.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class Customer {
  final String id;
  final String userId;
  final String firstName;
  final String lastName;
  final String email;
  final String mobile;
  final String countryCode;
  final String gender;
  final String dateOfBirth;
  final String profileImage;
  final int totalOrders;
  final String totalSpend;
  final int loyaltyPoints;
  final bool isActive;
  final bool isDeleted;
  final String createdAt;
  final String updatedAt;
  final List<CustomerAddress> addresses;

  Customer({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.mobile,
    required this.countryCode,
    required this.gender,
    required this.dateOfBirth,
    required this.profileImage,
    required this.totalOrders,
    required this.totalSpend,
    required this.loyaltyPoints,
    required this.isActive,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
    required this.addresses,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      mobile: json['mobile'] ?? '',
      countryCode: json['countryCode'] ?? '',
      gender: json['gender'] ?? '',
      dateOfBirth: json['dateOfBirth'] ?? '',
      profileImage: json['profileImage'] ?? '',
      totalOrders: json['totalOrders'] ?? 0,
      totalSpend: json['totalSpend']?.toString() ?? '0.00',
      loyaltyPoints: json['loyaltyPoints'] ?? 0,
      isActive: json['isActive'] ?? false,
      isDeleted: json['isDeleted'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      addresses: (json['addresses'] as List?)
              ?.map((e) => CustomerAddress.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class CustomerAddress {
  final String id;
  final String customerId;
  final String addressType;
  final String addressLine1;
  final String addressLine2;
  final String landmark;
  final String city;
  final String state;
  final String pincode;
  final String latitude;
  final String longitude;
  final bool isDefault;
  final bool isActive;
  final bool isDeleted;
  final String createdAt;
  final String updatedAt;

  CustomerAddress({
    required this.id,
    required this.customerId,
    required this.addressType,
    required this.addressLine1,
    required this.addressLine2,
    required this.landmark,
    required this.city,
    required this.state,
    required this.pincode,
    required this.latitude,
    required this.longitude,
    required this.isDefault,
    required this.isActive,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CustomerAddress.fromJson(Map<String, dynamic> json) {
    return CustomerAddress(
      id: json['id'] ?? '',
      customerId: json['customerId'] ?? '',
      addressType: json['addressType'] ?? '',
      addressLine1: json['addressLine1'] ?? '',
      addressLine2: json['addressLine2'] ?? '',
      landmark: json['landmark'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      pincode: json['pincode'] ?? '',
      latitude: json['latitude']?.toString() ?? '',
      longitude: json['longitude']?.toString() ?? '',
      isDefault: json['isDefault'] ?? false,
      isActive: json['isActive'] ?? false,
      isDeleted: json['isDeleted'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  String get formattedAddress {
    List<String> parts = [
      addressLine1,
      if (addressLine2.isNotEmpty) addressLine2,
      if (landmark.isNotEmpty) 'Landmark: $landmark',
      '$city, $state - $pincode'
    ];
    return parts.join(', ');
  }
}

class CustomerResponse {
  final bool status;
  final String message;
  final Customer? data;

  CustomerResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory CustomerResponse.fromJson(Map<String, dynamic> json) {
    return CustomerResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? Customer.fromJson(json['data']) : null,
    );
  }
}

class CustomerAddressesResponse {
  final bool status;
  final String message;
  final List<CustomerAddress> data;

  CustomerAddressesResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory CustomerAddressesResponse.fromJson(Map<String, dynamic> json) {
    return CustomerAddressesResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List?)
              ?.map((e) => CustomerAddress.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class CustomerAddressResponse {
  final bool status;
  final String message;
  final CustomerAddress? data;

  CustomerAddressResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory CustomerAddressResponse.fromJson(Map<String, dynamic> json) {
    return CustomerAddressResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? CustomerAddress.fromJson(json['data']) : null,
    );
  }
}
