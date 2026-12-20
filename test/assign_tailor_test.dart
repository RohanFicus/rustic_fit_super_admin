import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ruscfit_super_admin/models/order_model.dart';
import 'package:ruscfit_super_admin/models/tailor_model.dart';
import 'package:ruscfit_super_admin/screens/orders_screen.dart';
import 'package:ruscfit_super_admin/services/admin_service.dart';

void main() {
  Map<String, dynamic> buildAssignResponseJson({
    String orderStatus = 'TAILOR_ASSIGNED',
    Map<String, dynamic>? tailorJson,
  }) {
    return {
      'status': true,
      'message': 'Tailor assigned successfully.',
      'data': {
        'id': 'fc86fb3c-1637-4a55-afb3-e05012840118',
        'orderNumber': 'RF261211072753A46E',
        'customer': {
          'id': '13947432-e7ef-484a-afc7-e8a098d129ec',
          'userId': '28a68240-2250-4a9d-9a75-39fc591c5380',
          'firstName': 'Rohan',
          'lastName': 'Kumar',
          'mobile': '6283252695',
          'countryCode': '+91',
          'profileImage': '',
          'totalOrders': 0,
          'totalSpend': '0.00',
          'loyaltyPoints': 0,
          'isActive': true,
          'isDeleted': false,
          'createdAt': '2026-12-05T08:09:05.520231Z',
          'updatedAt': '2026-12-05T08:09:05.520231Z',
        },
        'customerAddress': {
          'id': '60052638-68df-4646-bf4c-f26a6ffed82f',
          'customerId': '13947432-e7ef-484a-afc7-e8a098d129ec',
          'addressType': 'HOME',
          'addressLine1': '1st floor',
          'addressLine2': '',
          'landmark': '',
          'city': 'Sirsa',
          'state': 'Haryana',
          'pincode': '121002',
          'latitude': '28.4089120',
          'longitude': '77.3177890',
          'isDefault': false,
          'isActive': true,
          'isDeleted': false,
          'createdAt': '2026-12-10T02:46:25.551952Z',
          'updatedAt': '2026-12-10T02:46:25.551952Z',
        },
        'sourceCartId': 'd4911dd7-860f-413d-b6ea-367e3bcf8b34',
        'serviceLocation': {
          'id': 'dc2027ef-b5ff-4edf-8fb8-f92c5daab801',
          'stateName': 'Haryana',
          'cityName': 'Faridabad',
          'pincode': '121002',
          'deliveryCharge': '0.00',
          'minimumOrderAmount': '0.00',
          'pickupAvailable': true,
          'homeVisitAvailable': true,
          'deliveryAvailable': true,
          'estimatedDeliveryDays': 2,
          'displayOrder': 1,
          'isActive': true,
          'createdAt': '2026-07-27T17:41:55.067169Z',
          'updatedAt': '2026-08-05T18:00:56.892020Z',
        },
        'tailor': tailorJson,
        'measurementSource': 'CUSTOMER',
        'paymentMethod': 'ONLINE',
        'paymentStatus': 'PAID',
        'orderStatus': orderStatus,
        'subtotal': '2198.00',
        'deliveryCharge': '0.00',
        'discountAmount': '0.00',
        'taxAmount': '335.29',
        'totalAmount': '2198.00',
        'createdAt': '2026-12-11T01:57:53.827650Z',
        'updatedAt': '2026-12-11T07:53:18.641501500+05:30',
        'paymentPlan': 'FULL',
      },
    };
  }

  group('assign-tailor URI & OrderResponse parsing', () {
    test('buildAssignTailorUri targets /admin/order/<orderId>/assign-tailor', () {
      const base = 'https://example.com/api/v1';
      expect(
        AdminService.buildAssignTailorUri(
          base,
          'fc86fb3c-1637-4a55-afb3-e05012840118',
        ).toString(),
        'https://example.com/api/v1/admin/order/fc86fb3c-1637-4a55-afb3-e05012840118/assign-tailor',
      );
    });

    test('OrderResponse.fromJson parses assign-tailor response payload', () {
      final response = OrderResponse.fromJson(buildAssignResponseJson());

      expect(response.status, isTrue);
      expect(response.message, 'Tailor assigned successfully.');
      expect(response.data, isNotNull);

      final order = response.data!;
      expect(order.id, 'fc86fb3c-1637-4a55-afb3-e05012840118');
      expect(order.orderNumber, 'RF261211072753A46E');
      expect(order.orderStatus, 'TAILOR_ASSIGNED');
      expect(order.paymentStatus, 'PAID');
      expect(order.paymentPlan, 'FULL');
      expect(order.sourceCartId, 'd4911dd7-860f-413d-b6ea-367e3bcf8b34');
      expect(order.customer?.fullName, 'Rohan Kumar');
      expect(order.customerAddress?.city, 'Sirsa');
      expect(order.serviceLocation?.cityName, 'Faridabad');
      expect(order.totalAmount, '2198.00');
    });

    test(
      'assignTailorToOrder sends PUT request and parses updated order',
      () async {
        SharedPreferences.setMockInitialValues({});
        late String capturedMethod;
        late String capturedPath;
        late Map<String, dynamic> capturedBody;

        final mockClient = MockClient((request) async {
          capturedMethod = request.method;
          capturedPath = request.url.path;
          capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(jsonEncode(buildAssignResponseJson()), 200);
        });

        final service = AdminService(client: mockClient);
        final order = await service.assignTailorToOrder(
          orderId: '95aed35e-0c77-4134-965b-5d7014e58b0f',
          tailorId: '03cbd1ba-3238-4bbe-ab11-19beb4efa6b2',
        );

        expect(capturedMethod, 'PUT');
        expect(
          capturedPath,
          endsWith(
            '/admin/order/95aed35e-0c77-4134-965b-5d7014e58b0f/assign-tailor',
          ),
        );
        expect(capturedBody, {
          'tailorId': '8e7df1d7-d943-4c1c-baa3-f17a57794987',
        });
        expect(order.orderStatus, 'TAILOR_ASSIGNED');
      },
    );

    test(
      'parseAssignTailorResponse throws descriptive HTTP error on empty 404 body',
      () {
        expect(
          () => AdminService.parseAssignTailorResponse(http.Response('', 404)),
          throwsA(
            isA<Exception>().having(
              (e) => e.toString(),
              'message',
              contains('HTTP 404'),
            ),
          ),
        );
      },
    );
  });

  group('OrdersScreen assign-tailor workflow', () {
    testWidgets(
      'assigns tailor via onAssignTailor and filters TAILOR_ASSIGNED under Assigned',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1440, 1000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final tailorJson = {
          'id': 'tailor-1',
          'tailorCode': 'TLR001',
          'userId': 'tu1',
          'firstName': 'Aarav',
          'lastName': 'Sharma',
          'email': 'aarav@ruscfit.com',
          'mobile': '9876543210',
          'countryCode': '+91',
          'profileImage': '',
          'experienceYears': 6,
          'specialization': 'Formal Shirts',
          'address': 'Sector 15',
          'city': 'Faridabad',
          'state': 'Haryana',
          'pincode': '121002',
          'rating': '4.8',
          'completedOrders': 42,
          'totalEarnings': '12000.00',
          'visitCharge': '100.00',
          'stitchingCommissionPercent': '15.0',
          'isAvailable': true,
          'isActive': true,
          'createdAt': '',
          'updatedAt': '',
        };

        var currentOrder = OrderData.fromJson(
          buildAssignResponseJson(orderStatus: 'ORDER_CREATED')['data']
              as Map<String, dynamic>,
        );

        String? capturedOrderId;
        String? capturedTailorId;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 1400,
                height: 960,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: OrdersScreen(
                    loadOrders: () async => [currentOrder],
                    loadTailors: () async => [Tailor.fromJson(tailorJson)],
                    onAssignTailor:
                        ({required orderId, required tailorId}) async {
                          capturedOrderId = orderId;
                          capturedTailorId = tailorId;
                          currentOrder = OrderData.fromJson(
                            buildAssignResponseJson(
                                  orderStatus: 'TAILOR_ASSIGNED',
                                  tailorJson: tailorJson,
                                )['data']
                                as Map<String, dynamic>,
                          );
                          return currentOrder;
                        },
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('RF261211072753A46E'), findsOneWidget);
        expect(find.text('Assign Now'), findsOneWidget);

        await tester.tap(find.text('Assign Now'));
        await tester.pumpAndSettle();

        expect(
          find.text('Assign Tailor for Order RF261211072753A46E'),
          findsOneWidget,
        );
        expect(find.text('Aarav Sharma'), findsOneWidget);

        await tester.tap(find.text('Aarav Sharma'));
        await tester.pumpAndSettle();

        expect(capturedOrderId, 'fc86fb3c-1637-4a55-afb3-e05012840118');
        expect(capturedTailorId, 'tailor-1');
        expect(find.text('Aarav Sharma'), findsOneWidget);
        expect(find.text('Assigned'), findsWidgets);

        // Verify Assigned filter includes TAILOR_ASSIGNED order
        await tester.tap(find.widgetWithText(FilterChip, 'Assigned'));
        await tester.pumpAndSettle();
        expect(find.text('RF261211072753A46E'), findsOneWidget);
      },
    );
  });
}
