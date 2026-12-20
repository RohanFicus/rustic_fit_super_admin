import 'customer_model.dart';
import 'product_model.dart';
import 'size_model.dart';
import 'service_location_model.dart';
import 'tailor_model.dart';

class OrdersResponse {
  final bool status;
  final String message;
  final List<OrderData> data;

  OrdersResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory OrdersResponse.fromJson(Map<String, dynamic> json) {
    return OrdersResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List?)
              ?.map((e) => OrderData.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class OrderResponse {
  final bool status;
  final String message;
  final OrderData? data;

  OrderResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    return OrderResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? OrderData.fromJson(json['data']) : null,
    );
  }
}

class OrderData {
  final String id;
  final String orderNumber;
  final Customer? customer;
  final CustomerAddress? customerAddress;
  final Product? product;
  final SizeData? size;
  final ServiceLocation? serviceLocation;
  final Tailor? tailor;
  final String measurementSource;
  final String paymentMethod;
  final String paymentStatus;
  final String orderStatus;
  final String subtotal;
  final String deliveryCharge;
  final String discountAmount;
  final String taxAmount;
  final String totalAmount;
  final String estimatedDeliveryDate;
  final String specialInstruction;
  final String? sourceCartId;
  final String? paymentPlan;
  final String createdAt;
  final String updatedAt;
  final List<OrderMeasurement> measurements;
  final List<OrderTracking> tracking;

  OrderData({
    required this.id,
    required this.orderNumber,
    this.customer,
    this.customerAddress,
    this.product,
    this.size,
    this.serviceLocation,
    this.tailor,
    required this.measurementSource,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.orderStatus,
    required this.subtotal,
    required this.deliveryCharge,
    required this.discountAmount,
    required this.taxAmount,
    required this.totalAmount,
    required this.estimatedDeliveryDate,
    required this.specialInstruction,
    this.sourceCartId,
    this.paymentPlan,
    required this.createdAt,
    required this.updatedAt,
    required this.measurements,
    required this.tracking,
  });

  factory OrderData.fromJson(Map<String, dynamic> json) {
    return OrderData(
      id: json['id'] ?? '',
      orderNumber: json['orderNumber'] ?? '',
      customer: json['customer'] != null ? Customer.fromJson(json['customer']) : null,
      customerAddress: json['customerAddress'] != null ? CustomerAddress.fromJson(json['customerAddress']) : null,
      product: json['product'] != null ? Product.fromJson(json['product']) : null,
      size: json['size'] != null ? SizeData.fromJson(json['size']) : null,
      serviceLocation: json['serviceLocation'] != null ? ServiceLocation.fromJson(json['serviceLocation']) : null,
      tailor: json['tailor'] != null ? Tailor.fromJson(json['tailor']) : null,
      measurementSource: json['measurementSource'] ?? '',
      paymentMethod: json['paymentMethod'] ?? '',
      paymentStatus: json['paymentStatus'] ?? '',
      orderStatus: json['orderStatus'] ?? '',
      subtotal: json['subtotal']?.toString() ?? '0.00',
      deliveryCharge: json['deliveryCharge']?.toString() ?? '0.00',
      discountAmount: json['discountAmount']?.toString() ?? '0.00',
      taxAmount: json['taxAmount']?.toString() ?? '0.00',
      totalAmount: json['totalAmount']?.toString() ?? '0.00',
      estimatedDeliveryDate: json['estimatedDeliveryDate'] ?? '',
      specialInstruction: json['specialInstruction'] ?? '',
      sourceCartId: json['sourceCartId']?.toString(),
      paymentPlan: json['paymentPlan']?.toString(),
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      measurements: (json['measurements'] as List?)
              ?.map((e) => OrderMeasurement.fromJson(e))
              .toList() ??
          [],
      tracking: (json['tracking'] as List?)
              ?.map((e) => OrderTracking.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class OrderMeasurement {
  final String id;
  final OrderMeasurementDetail? measurement;
  final String measurementValue;
  final String measurementStatus;
  final bool isVerified;
  final OrderCapturedUser? capturedByUser;
  final String capturedRole;
  final String remarks;
  final String createdAt;
  final String updatedAt;

  OrderMeasurement({
    required this.id,
    this.measurement,
    required this.measurementValue,
    required this.measurementStatus,
    required this.isVerified,
    this.capturedByUser,
    required this.capturedRole,
    required this.remarks,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrderMeasurement.fromJson(Map<String, dynamic> json) {
    return OrderMeasurement(
      id: json['id'] ?? '',
      measurement: json['measurement'] != null ? OrderMeasurementDetail.fromJson(json['measurement']) : null,
      measurementValue: json['measurementValue']?.toString() ?? '',
      measurementStatus: json['measurementStatus'] ?? '',
      isVerified: json['isVerified'] ?? false,
      capturedByUser: json['capturedByUser'] != null ? OrderCapturedUser.fromJson(json['capturedByUser']) : null,
      capturedRole: json['capturedRole'] ?? '',
      remarks: json['remarks'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }
}

class OrderMeasurementDetail {
  final String id;
  final String measurementName;
  final String measurementUnit;
  final int displayOrder;
  final bool isActive;

  OrderMeasurementDetail({
    required this.id,
    required this.measurementName,
    required this.measurementUnit,
    required this.displayOrder,
    required this.isActive,
  });

  factory OrderMeasurementDetail.fromJson(Map<String, dynamic> json) {
    return OrderMeasurementDetail(
      id: json['id'] ?? '',
      measurementName: json['measurementName'] ?? '',
      measurementUnit: json['measurementUnit'] ?? '',
      displayOrder: json['displayOrder'] ?? 0,
      isActive: json['isActive'] ?? false,
    );
  }
}

class OrderCapturedUser {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String mobile;
  final String countryCode;
  final String role;
  final String profileImage;
  final bool isActive;

  OrderCapturedUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.mobile,
    required this.countryCode,
    required this.role,
    required this.profileImage,
    required this.isActive,
  });

  factory OrderCapturedUser.fromJson(Map<String, dynamic> json) {
    return OrderCapturedUser(
      id: json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      mobile: json['mobile'] ?? '',
      countryCode: json['countryCode'] ?? '',
      role: json['role'] ?? '',
      profileImage: json['profileImage'] ?? '',
      isActive: json['isActive'] ?? false,
    );
  }

  String get fullName => '$firstName $lastName'.trim();
}

class OrderTracking {
  final String id;
  final String orderId;
  final String statusCode;
  final String title;
  final String description;
  final bool visibleToCustomer;
  final String eventTime;
  final String createdAt;
  final String updatedAt;

  OrderTracking({
    required this.id,
    required this.orderId,
    required this.statusCode,
    required this.title,
    required this.description,
    required this.visibleToCustomer,
    required this.eventTime,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrderTracking.fromJson(Map<String, dynamic> json) {
    return OrderTracking(
      id: json['id'] ?? '',
      orderId: json['orderId'] ?? '',
      statusCode: json['statusCode'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      visibleToCustomer: json['visibleToCustomer'] ?? false,
      eventTime: json['eventTime'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }
}
