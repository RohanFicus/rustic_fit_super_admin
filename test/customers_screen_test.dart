import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruscfit_super_admin/models/customer_model.dart';
import 'package:ruscfit_super_admin/screens/customers_screen.dart';

void main() {
  List<Customer> buildSampleCustomers() {
    return CustomersResponse.fromJson({
      'status': true,
      'message': 'SUCCESS',
      'data': [
        {
          'id': 'c1',
          'userId': 'u1',
          'firstName': 'John',
          'lastName': 'Ceno',
          'email': 'akash@gmail.com',
          'mobile': '9992593104',
          'countryCode': '+91',
          'gender': 'male',
          'dateOfBirth': '',
          'profileImage': '',
          'totalOrders': 4,
          'totalSpend': '10284.56',
          'loyaltyPoints': 120,
          'isActive': true,
          'isDeleted': false,
          'createdAt': '2026-12-01T10:00:00Z',
          'updatedAt': '2026-12-01T10:00:00Z',
          'addresses': [
            {
              'id': 'a1',
              'customerId': 'c1',
              'addressType': 'HOME',
              'addressLine1': '12 MG Road',
              'addressLine2': '',
              'landmark': 'Near Metro',
              'city': 'Bengaluru',
              'state': 'KA',
              'pincode': '560001',
              'isDefault': true,
              'isActive': true,
              'isDeleted': false,
            },
          ],
        },
        {
          'id': 'c2',
          'userId': 'u2',
          'firstName': '',
          'lastName': '',
          'email': '',
          'mobile': '6283252698',
          'countryCode': '+91',
          'gender': '',
          'dateOfBirth': '',
          'profileImage': '',
          'totalOrders': 0,
          'totalSpend': '0.00',
          'loyaltyPoints': 0,
          'isActive': false,
          'isDeleted': false,
          'createdAt': '2026-12-02T10:00:00Z',
          'updatedAt': '2026-12-02T10:00:00Z',
          'addresses': [],
        },
      ],
    }).data;
  }

  Widget wrapScreen({
    required double width,
    required double height,
    required Future<List<Customer>> Function() loadCustomers,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: width,
          height: height,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: CustomersScreen(loadCustomers: loadCustomers),
          ),
        ),
      ),
    );
  }

  testWidgets('desktop renders summary cards, overflow-free dropdowns, table, and details modal', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      wrapScreen(
        width: 1400,
        height: 960,
        loadCustomers: () async => buildSampleCustomers(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Customer Directory'), findsOneWidget);
    expect(find.text('Total Customers'), findsOneWidget);
    expect(find.text('John Ceno'), findsOneWidget);
    expect(find.text('Unnamed Customer'), findsOneWidget);
    expect(find.byType(DataTable), findsOneWidget);

    // Change Sort By to Total Orders (regression test for 31px dropdown overflow)
    await tester.tap(find.text('Default'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Total Orders').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Filter by Status = Active Only
    await tester.tap(find.text('All Status'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Active Only').last);
    await tester.pumpAndSettle();

    expect(find.text('John Ceno'), findsOneWidget);
    expect(find.text('Unnamed Customer'), findsNothing);
    expect(find.text('Reset Filters'), findsOneWidget);

    // Open details modal and verify clean DOB omission when empty
    await tester.tap(find.byTooltip('View Customer Details').first);
    await tester.pumpAndSettle();

    expect(find.text('Gender: MALE'), findsOneWidget);
    expect(find.textContaining('DOB:'), findsNothing);
    expect(find.text('Saved Addresses (1)'), findsOneWidget);
    expect(find.text('DEFAULT'), findsOneWidget);
  });

  testWidgets('mobile renders stacked cards without horizontal overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      wrapScreen(
        width: 390,
        height: 844,
        loadCustomers: () async => buildSampleCustomers(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(DataTable), findsNothing);
    expect(find.text('John Ceno'), findsOneWidget);
    expect(find.text('Unnamed Customer'), findsOneWidget);

    await tester.ensureVisible(find.text('John Ceno'));
    await tester.tap(find.text('John Ceno'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Saved Addresses (1)'), findsOneWidget);
  });

  testWidgets('renders error state and retries on failure', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var attempts = 0;

    await tester.pumpWidget(
      wrapScreen(
        width: 1400,
        height: 960,
        loadCustomers: () async {
          attempts++;
          if (attempts == 1) {
            throw Exception('Connection failed');
          }
          return buildSampleCustomers();
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load customers'), findsOneWidget);
    expect(find.text('Connection failed'), findsOneWidget);

    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();

    expect(find.text('John Ceno'), findsOneWidget);
    expect(attempts, 2);
  });
}
