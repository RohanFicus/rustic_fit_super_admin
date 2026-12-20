import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruscfit_super_admin/models/order_model.dart';
import 'package:ruscfit_super_admin/models/payment_attempt_model.dart';
import 'package:ruscfit_super_admin/screens/transactions_screen.dart';
import 'package:ruscfit_super_admin/widgets/admin_table_view.dart';

void main() {
  List<PaymentAttempt> buildSampleAttempts() {
    return PaymentAttemptsResponse.fromJson({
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
          'paymentId': '061be3d2-16c3-4633-91e2-3c70d10baa27',
          'orderId': '66954fd4-c4e0-46b7-9a2c-1ab520ad91c4',
          'paymentReference': 'PAY-PAYd727fc6d21e74fec9',
          'paymentMethod': 'ONLINE',
          'paymentStatus': 'PAID',
          'amount': '7425.74',
          'currency': 'INR',
          'gatewayOrderId': 'plink_U5fkU1wW7CJE9W',
          'gatewayPaymentId': 'pay_U5fnd5JI3lZuRD',
          'totalAmount': '7425.74',
          'paidAmount': '7425.74',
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
        {
          'paymentId': '282d4473-5960-4a8b-8430-da32f19318ad',
          'orderId': '1202718f-de8e-4ee6-a42b-c13e64947dd5',
          'paymentReference': 'PAY-PAY2fc3c83801a8475ab',
          'paymentMethod': 'ONLINE',
          'paymentStatus': 'CREATED',
          'amount': '3182.46',
          'currency': 'INR',
          'gatewayOrderId': 'order_U5eIAOIhWVNymY',
          'totalAmount': '3182.46',
          'paidAmount': '0.00',
          'balanceAmount': '3182.46',
          'paymentType': 'FULL',
          'customerId': 'e4ad51de-b13b-4af1-863a-7e5135413950',
          'requiredAdvance': '0.00',
          'paymentPlan': 'FULL',
          'orderPaymentStatus': 'PENDING',
        },
      ],
    }).data;
  }

  Widget wrapScreen({
    required Future<List<PaymentAttempt>> Function() loadAttempts,
    Future<List<OrderData>> Function()? loadOrders,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 1400,
          height: 900,
          child: SingleChildScrollView(
            child: TransactionsScreen(
              loadPaymentAttempts: loadAttempts,
              loadOrders: loadOrders ?? () async => [],
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders summary cards, attempts table, filters, and details', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      wrapScreen(loadAttempts: () async => buildSampleAttempts()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Transaction History'), findsOneWidget);
    expect(find.text('Total Attempts'), findsOneWidget);
    expect(find.text('Attempted Volume'), findsOneWidget);
    expect(find.text('Collected Revenue'), findsOneWidget);
    expect(find.text('₹17,710.30'), findsOneWidget);
    expect(find.text('₹10,284.56'), findsOneWidget);
    // ₹7,425.74 appears both as Pending Balance summary and as row 2's amount.
    expect(find.text('₹7,425.74'), findsNWidgets(2));

    expect(find.text('PAY-PAY967b510508f84aac8'), findsOneWidget);
    expect(find.text('PAY-PAY4f100150271a4ab78'), findsOneWidget);

    // Filter by CREATED folder tab
    await tester.tap(
      find.descendant(
        of: find.byType(AdminFolderTabStrip),
        matching: find.text('CREATED'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PAY-PAY967b510508f84aac8'), findsNothing);
    expect(find.text('PAY-PAY4f100150271a4ab78'), findsOneWidget);

    // Search for specific reference
    await tester.enterText(find.byType(TextField), '2fc3c838');
    await tester.pumpAndSettle();
    expect(find.text('PAY-PAY4f100150271a4ab78'), findsNothing);
    expect(find.text('PAY-PAY2fc3c83801a8475ab'), findsOneWidget);

    // Open details dialog
    await tester.tap(find.byIcon(Icons.visibility_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Payment Attempt Details'), findsOneWidget);
    expect(find.text('order_U5eIAOIhWVNymY'), findsOneWidget);
    expect(find.text('Not captured yet'), findsOneWidget);
  });

  testWidgets('renders error state and retries on failure', (
    WidgetTester tester,
  ) async {
    var attempts = 0;

    await tester.pumpWidget(
      wrapScreen(
        loadAttempts: () async {
          attempts++;
          if (attempts == 1) {
            throw Exception('Server unavailable');
          }
          return buildSampleAttempts();
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load payment attempts'), findsOneWidget);
    expect(find.text('Server unavailable'), findsOneWidget);

    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();

    expect(find.text('PAY-PAY967b510508f84aac8'), findsOneWidget);
    expect(attempts, 2);
  });
}
