int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

double _parseDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

/// Top-level response wrapper for `GET /api/v1/admin/dashboard`.
class DashboardResponse {
  final bool status;
  final String message;
  final DashboardData? data;

  const DashboardResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory DashboardResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return DashboardResponse(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      data: rawData is Map<String, dynamic>
          ? DashboardData.fromJson(rawData)
          : null,
    );
  }
}

/// Aggregated metrics and operational summaries returned by the admin dashboard API.
class DashboardData {
  final int customers;
  final int activeCustomers;
  final int products;
  final int activeProducts;
  final int tailors;
  final int activeTailors;
  final int deliveryPartners;
  final int activeDeliveryPartners;
  final int orders;
  final Map<String, int> ordersByStatus;
  final int activeStitchingTasks;
  final int completedStitchingTasks;
  final int activeDeliveryTasks;
  final int pendingAlterations;
  final int activeAlterations;
  final List<DashboardPaymentSummary> payments;

  const DashboardData({
    required this.customers,
    required this.activeCustomers,
    required this.products,
    required this.activeProducts,
    required this.tailors,
    required this.activeTailors,
    required this.deliveryPartners,
    required this.activeDeliveryPartners,
    required this.orders,
    required this.ordersByStatus,
    required this.activeStitchingTasks,
    required this.completedStitchingTasks,
    required this.activeDeliveryTasks,
    required this.pendingAlterations,
    required this.activeAlterations,
    required this.payments,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final rawStatuses = json['ordersByStatus'];
    final parsedStatuses = <String, int>{};
    if (rawStatuses is Map) {
      for (final entry in rawStatuses.entries) {
        parsedStatuses[entry.key.toString()] = _parseInt(entry.value);
      }
    }

    final rawPayments = json['payments'];
    final parsedPayments = <DashboardPaymentSummary>[];
    if (rawPayments is List) {
      for (final item in rawPayments) {
        if (item is Map<String, dynamic>) {
          parsedPayments.add(DashboardPaymentSummary.fromJson(item));
        } else if (item is Map) {
          parsedPayments.add(
            DashboardPaymentSummary.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return DashboardData(
      customers: _parseInt(json['customers']),
      activeCustomers: _parseInt(json['activeCustomers']),
      products: _parseInt(json['products']),
      activeProducts: _parseInt(json['activeProducts']),
      tailors: _parseInt(json['tailors']),
      activeTailors: _parseInt(json['activeTailors']),
      deliveryPartners: _parseInt(json['deliveryPartners']),
      activeDeliveryPartners: _parseInt(json['activeDeliveryPartners']),
      orders: _parseInt(json['orders']),
      ordersByStatus: parsedStatuses,
      activeStitchingTasks: _parseInt(json['activeStitchingTasks']),
      completedStitchingTasks: _parseInt(json['completedStitchingTasks']),
      activeDeliveryTasks: _parseInt(json['activeDeliveryTasks']),
      pendingAlterations: _parseInt(json['pendingAlterations']),
      activeAlterations: _parseInt(json['activeAlterations']),
      payments: parsedPayments,
    );
  }

  double get totalPaidAmount =>
      payments.fold(0.0, (sum, p) => sum + p.paidAmount);

  double get totalBalanceAmount =>
      payments.fold(0.0, (sum, p) => sum + p.balanceAmount);

  double get totalOrderValue => totalPaidAmount + totalBalanceAmount;

  int get totalPaymentOrders =>
      payments.fold(0, (sum, p) => sum + p.orders);
}

/// Payment status bucket inside `DashboardData.payments`.
class DashboardPaymentSummary {
  final String status;
  final int orders;
  final double paidAmount;
  final double balanceAmount;

  const DashboardPaymentSummary({
    required this.status,
    required this.orders,
    required this.paidAmount,
    required this.balanceAmount,
  });

  factory DashboardPaymentSummary.fromJson(Map<String, dynamic> json) {
    return DashboardPaymentSummary(
      status: json['status']?.toString() ?? 'UNKNOWN',
      orders: _parseInt(json['orders']),
      paidAmount: _parseDouble(json['paidAmount']),
      balanceAmount: _parseDouble(json['balanceAmount']),
    );
  }
}
