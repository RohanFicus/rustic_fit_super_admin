import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruscfit_super_admin/models/dashboard_model.dart';
import 'package:ruscfit_super_admin/models/order_model.dart';
import 'package:ruscfit_super_admin/screens/dashboard_overview_screen.dart';

void main() {
  DashboardData buildSampleDashboard() {
    return DashboardResponse.fromJson({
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
          'STITCHING_STARTED': 0,
          'DELIVERED': 0,
          'CANCELLED': 0,
        },
        'activeStitchingTasks': 2,
        'completedStitchingTasks': 5,
        'activeDeliveryTasks': 1,
        'pendingAlterations': 3,
        'activeAlterations': 1,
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
    }).data!;
  }

  Widget wrapScreen({
    required Future<DashboardData> Function() loadDashboard,
    Future<List<OrderData>> Function()? loadRecentOrders,
    Function(String)? onMenuSelected,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 1400,
          height: 900,
          child: SingleChildScrollView(
            child: DashboardOverviewScreen(
              onMenuSelected: onMenuSelected ?? (_) {},
              loadDashboard: loadDashboard,
              loadRecentOrders: loadRecentOrders ?? () async => [],
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders KPI cards, tasks, payments, and order pipeline', (
    WidgetTester tester,
  ) async {
    String? navigatedMenu;

    await tester.pumpWidget(
      wrapScreen(
        loadDashboard: () async => buildSampleDashboard(),
        onMenuSelected: (menu) => navigatedMenu = menu,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Dashboard Overview'), findsOneWidget);
    expect(find.text('Total Orders'), findsOneWidget);
    expect(find.text('Revenue Collected'), findsOneWidget);
    expect(find.text('₹10,284.56'), findsOneWidget);
    expect(find.textContaining('9/9 Active'), findsOneWidget);
    expect(find.textContaining('10/10 Active'), findsOneWidget);
    expect(find.textContaining('3/3 Active'), findsOneWidget);
    expect(find.textContaining('1/1 Active'), findsOneWidget);

    // Operations & Tasks
    expect(find.text('Operations & Tasks'), findsOneWidget);
    expect(find.text('Active Stitching Tasks'), findsOneWidget);
    expect(find.text('Pending Alterations'), findsOneWidget);

    // Payments Breakdown
    expect(find.text('Payments Summary'), findsOneWidget);
    expect(find.text('PAID'), findsOneWidget);
    expect(find.text('PENDING'), findsOneWidget);

    // Orders by Status Pipeline (Active Only shows ORDER_CREATED, hides 0s)
    expect(find.text('Order Created'), findsOneWidget);
    expect(find.text('Payment Pending'), findsNothing);

    // Switching to All shows zero-count statuses as well
    await tester.ensureVisible(find.text('All (5)'));
    await tester.tap(find.text('All (5)'));
    await tester.pumpAndSettle();
    expect(find.text('Payment Pending'), findsOneWidget);

    // Tapping Customers KPI navigates to Customers
    await tester.ensureVisible(find.text('Customers'));
    await tester.tap(find.text('Customers'));
    expect(navigatedMenu, 'Customers');
  });

  testWidgets('renders error state with retry when dashboard fetch fails', (
    WidgetTester tester,
  ) async {
    var attempts = 0;

    await tester.pumpWidget(
      wrapScreen(
        loadDashboard: () async {
          attempts++;
          if (attempts == 1) {
            throw Exception('Network timeout');
          }
          return buildSampleDashboard();
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load dashboard metrics'), findsOneWidget);
    expect(find.text('Network timeout'), findsOneWidget);

    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();

    expect(find.text('Total Orders'), findsOneWidget);
    expect(attempts, 2);
  });
}
