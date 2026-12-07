import 'package:flutter_test/flutter_test.dart';
import 'package:ruscfit_super_admin/models/dashboard_model.dart';

void main() {
  group('DashboardResponse.fromJson', () {
    test('parses full api/v1/admin/dashboard payload accurately', () {
      final sampleJson = <String, dynamic>{
        'status': true,
        'message': 'Dashboard fetched successfully.',
        'data': {
          'customers': 9,
          'activeCustomers': 9,
          'products': 10,
          'activeProducts': 10,
          'tailors': 3,
          'activeTailors': 3,
          'deliveryPartners': 1,
          'activeDeliveryPartners': 1,
          'orders': 4,
          'ordersByStatus': {
            'ORDER_CREATED': 4,
            'PAYMENT_PENDING': 0,
            'PAYMENT_SUCCESS': 0,
            'PAYMENT_FAILED': 0,
            'ADMIN_REVIEW': 0,
            'ADMIN_APPROVED': 0,
            'ORDER_REJECTED': 0,
            'MEASUREMENT_REQUIRED': 0,
            'MEASUREMENT_SUBMITTED': 0,
            'MEASUREMENT_VERIFIED': 0,
            'RAW_CLOTH_PICKUP_ASSIGNED': 0,
            'RAW_CLOTH_PICKUP_ACCEPTED': 0,
            'RAW_CLOTH_PICKED': 0,
            'RAW_CLOTH_DELIVERED_TO_TAILOR': 0,
            'TAILOR_ASSIGNED': 0,
            'TAILOR_ACCEPTED': 0,
            'TAILOR_REJECTED': 0,
            'STITCHING_STARTED': 0,
            'STITCHING_COMPLETED': 0,
            'QUALITY_CHECK': 0,
            'QC_APPROVED': 0,
            'QC_FAILED': 0,
            'ALTERATION_REQUIRED': 0,
            'ALTERATION_ASSIGNED': 0,
            'ALTERATION_IN_PROGRESS': 0,
            'ALTERATION_COMPLETED': 0,
            'READY_FOR_DELIVERY': 0,
            'FINISHED_CLOTH_PICKUP_ASSIGNED': 0,
            'FINISHED_CLOTH_PICKUP_ACCEPTED': 0,
            'FINISHED_CLOTH_PICKED': 0,
            'OUT_FOR_DELIVERY': 0,
            'DELIVERY_FAILED': 0,
            'DELIVERED': 0,
            'CUSTOMER_CONFIRMED': 0,
            'CANCELLED': 0,
          },
          'activeStitchingTasks': 0,
          'completedStitchingTasks': 0,
          'activeDeliveryTasks': 0,
          'pendingAlterations': 0,
          'activeAlterations': 0,
          'payments': [
            {
              'status': 'PAID',
              'orders': 2,
              'paidAmount': '10284.56',
              'balanceAmount': '0.00',
            },
            {
              'status': 'PENDING',
              'orders': 2,
              'paidAmount': '0.00',
              'balanceAmount': '7425.74',
            },
          ],
        },
      };

      final response = DashboardResponse.fromJson(sampleJson);

      expect(response.status, isTrue);
      expect(response.message, 'Dashboard fetched successfully.');
      expect(response.data, isNotNull);

      final data = response.data!;
      expect(data.customers, 9);
      expect(data.activeCustomers, 9);
      expect(data.products, 10);
      expect(data.activeProducts, 10);
      expect(data.tailors, 3);
      expect(data.activeTailors, 3);
      expect(data.deliveryPartners, 1);
      expect(data.activeDeliveryPartners, 1);
      expect(data.orders, 4);

      expect(data.ordersByStatus.length, 35);
      expect(data.ordersByStatus['ORDER_CREATED'], 4);
      expect(data.ordersByStatus['CANCELLED'], 0);

      expect(data.activeStitchingTasks, 0);
      expect(data.completedStitchingTasks, 0);
      expect(data.activeDeliveryTasks, 0);
      expect(data.pendingAlterations, 0);
      expect(data.activeAlterations, 0);

      expect(data.payments.length, 2);
      expect(data.payments[0].status, 'PAID');
      expect(data.payments[0].orders, 2);
      expect(data.payments[0].paidAmount, closeTo(10284.56, 0.001));
      expect(data.payments[0].balanceAmount, closeTo(0.0, 0.001));

      expect(data.payments[1].status, 'PENDING');
      expect(data.payments[1].orders, 2);
      expect(data.payments[1].paidAmount, closeTo(0.0, 0.001));
      expect(data.payments[1].balanceAmount, closeTo(7425.74, 0.001));

      expect(data.totalPaidAmount, closeTo(10284.56, 0.001));
      expect(data.totalBalanceAmount, closeTo(7425.74, 0.001));
      expect(data.totalOrderValue, closeTo(17710.30, 0.001));
      expect(data.totalPaymentOrders, 4);
    });

    test('handles missing or numeric-typed fields safely', () {
      final response = DashboardResponse.fromJson({
        'status': false,
        'data': {
          'customers': '5',
          'ordersByStatus': {'CUSTOM_STATUS': 2},
          'payments': [
            {
              'status': 'PAID',
              'orders': '1',
              'paidAmount': 500,
              'balanceAmount': null,
            },
          ],
        },
      });

      expect(response.status, isFalse);
      final data = response.data!;
      expect(data.customers, 5);
      expect(data.activeCustomers, 0);
      expect(data.ordersByStatus['CUSTOM_STATUS'], 2);
      expect(data.payments.single.orders, 1);
      expect(data.payments.single.paidAmount, 500.0);
      expect(data.payments.single.balanceAmount, 0.0);
    });
  });
}
