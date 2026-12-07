double _parseDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

/// Top-level response wrapper for `GET /api/v1/admin/payment/attempts`.
class PaymentAttemptsResponse {
  final bool status;
  final String message;
  final List<PaymentAttempt> data;

  const PaymentAttemptsResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory PaymentAttemptsResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'];
    final attempts = <PaymentAttempt>[];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          attempts.add(PaymentAttempt.fromJson(item));
        } else if (item is Map) {
          attempts.add(
            PaymentAttempt.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return PaymentAttemptsResponse(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      data: attempts,
    );
  }
}

/// Individual payment attempt entry returned by `GET /api/v1/admin/payment/attempts`.
class PaymentAttempt {
  final String paymentId;
  final String orderId;
  final String paymentReference;
  final String paymentMethod;
  final String paymentStatus;
  final double amount;
  final String currency;
  final String gatewayOrderId;
  final String? gatewayPaymentId;
  final double totalAmount;
  final double paidAmount;
  final double balanceAmount;
  final String paymentType;
  final String customerId;
  final double requiredAdvance;
  final String paymentPlan;
  final String orderPaymentStatus;
  final String? createdAt;

  const PaymentAttempt({
    required this.paymentId,
    required this.orderId,
    required this.paymentReference,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.amount,
    required this.currency,
    required this.gatewayOrderId,
    this.gatewayPaymentId,
    required this.totalAmount,
    required this.paidAmount,
    required this.balanceAmount,
    required this.paymentType,
    required this.customerId,
    required this.requiredAdvance,
    required this.paymentPlan,
    required this.orderPaymentStatus,
    this.createdAt,
  });

  factory PaymentAttempt.fromJson(Map<String, dynamic> json) {
    final rawGatewayPaymentId = json['gatewayPaymentId']?.toString().trim();
    final rawCreatedAt = json['createdAt']?.toString().trim();

    return PaymentAttempt(
      paymentId: json['paymentId']?.toString() ?? '',
      orderId: json['orderId']?.toString() ?? '',
      paymentReference: json['paymentReference']?.toString() ?? '',
      paymentMethod: json['paymentMethod']?.toString() ?? '',
      paymentStatus: json['paymentStatus']?.toString() ?? '',
      amount: _parseDouble(json['amount']),
      currency: json['currency']?.toString() ?? 'INR',
      gatewayOrderId: json['gatewayOrderId']?.toString() ?? '',
      gatewayPaymentId:
          rawGatewayPaymentId != null && rawGatewayPaymentId.isNotEmpty
              ? rawGatewayPaymentId
              : null,
      totalAmount: _parseDouble(json['totalAmount']),
      paidAmount: _parseDouble(json['paidAmount']),
      balanceAmount: _parseDouble(json['balanceAmount']),
      paymentType: json['paymentType']?.toString() ?? '',
      customerId: json['customerId']?.toString() ?? '',
      requiredAdvance: _parseDouble(json['requiredAdvance']),
      paymentPlan: json['paymentPlan']?.toString() ?? '',
      orderPaymentStatus: json['orderPaymentStatus']?.toString() ?? '',
      createdAt: rawCreatedAt != null && rawCreatedAt.isNotEmpty
          ? rawCreatedAt
          : null,
    );
  }
}
