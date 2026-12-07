import 'package:flutter_test/flutter_test.dart';
import 'package:ruscfit_super_admin/models/payment_attempt_model.dart';

void main() {
  group('PaymentAttemptsResponse.fromJson', () {
    test('parses full api/v1/admin/payment/attempts payload accurately', () {
      final sampleJson = <String, dynamic>{
        'status': true,
        'message': 'SUCCESS',
        'data': [
          {
            'paymentId': '5c4db084-ce4a-4e5b-a74f-005f6d04d955',
            'orderId': 'd9ada575-ddef-4b42-9f40-700a2e4f973e',
            'paymentReference': 'PAY-PAY967b510508f84aac8',
            'paymentMethod': 'ONLINE',
            'paymentStatus': 'PAID',
            'amount': '2858.82',
            'currency': 'INR',
            'gatewayOrderId': 'plink_U5iKHSKoyxyNR5',
            'gatewayPaymentId': 'pay_U5iPBMSLKj6Rbh',
            'totalAmount': '2858.82',
            'paidAmount': '2858.82',
            'balanceAmount': '0.00',
            'paymentType': 'FULL',
            'customerId': 'e4ad51de-b13b-4af1-863a-7e5135413950',
            'requiredAdvance': '0.00',
            'paymentPlan': 'FULL',
            'orderPaymentStatus': 'PAID',
          },
          {
            'paymentId': '6ebcf583-6eee-4f2e-8bea-12300a0de8c3',
            'orderId': 'b8ee689d-15ea-41e2-9899-cde12e0afbfc',
            'paymentReference': 'PAY-PAY4f100150271a4ab78',
            'paymentMethod': 'ONLINE',
            'paymentStatus': 'CREATED',
            'amount': '4243.28',
            'currency': 'INR',
            'gatewayOrderId': 'order_U5f3s6qp4O0LFX',
            'totalAmount': '4243.28',
            'paidAmount': '0.00',
            'balanceAmount': '4243.28',
            'paymentType': 'FULL',
            'customerId': 'e4ad51de-b13b-4af1-863a-7e5135413950',
            'requiredAdvance': '0.00',
            'paymentPlan': 'FULL',
            'orderPaymentStatus': 'PENDING',
          },
        ],
      };

      final response = PaymentAttemptsResponse.fromJson(sampleJson);
      expect(response.status, isTrue);
      expect(response.message, 'SUCCESS');
      expect(response.data.length, 2);

      final paid = response.data[0];
      expect(paid.paymentId, '5c4db084-ce4a-4e5b-a74f-005f6d04d955');
      expect(paid.paymentReference, 'PAY-PAY967b510508f84aac8');
      expect(paid.paymentMethod, 'ONLINE');
      expect(paid.paymentStatus, 'PAID');
      expect(paid.amount, closeTo(2858.82, 0.001));
      expect(paid.gatewayOrderId, 'plink_U5iKHSKoyxyNR5');
      expect(paid.gatewayPaymentId, 'pay_U5iPBMSLKj6Rbh');
      expect(paid.paidAmount, closeTo(2858.82, 0.001));
      expect(paid.balanceAmount, closeTo(0.0, 0.001));
      expect(paid.orderPaymentStatus, 'PAID');

      final created = response.data[1];
      expect(created.paymentStatus, 'CREATED');
      expect(created.gatewayPaymentId, isNull);
      expect(created.gatewayOrderId, 'order_U5f3s6qp4O0LFX');
      expect(created.balanceAmount, closeTo(4243.28, 0.001));
      expect(created.orderPaymentStatus, 'PENDING');
    });

    test('handles null/numeric fields safely', () {
      final response = PaymentAttemptsResponse.fromJson({
        'status': false,
        'data': [
          {
            'paymentId': 'p1',
            'amount': 1500,
            'gatewayPaymentId': '',
            'balanceAmount': null,
          },
        ],
      });

      expect(response.status, isFalse);
      expect(response.data.single.amount, 1500.0);
      expect(response.data.single.gatewayPaymentId, isNull);
      expect(response.data.single.balanceAmount, 0.0);
      expect(response.data.single.currency, 'INR');
    });
  });
}
