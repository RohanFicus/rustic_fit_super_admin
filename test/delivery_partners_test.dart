import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ruscfit_super_admin/models/delivery_partner_model.dart';
import 'package:ruscfit_super_admin/screens/delivery_partners_screen.dart';
import 'package:ruscfit_super_admin/services/admin_service.dart';
import 'package:ruscfit_super_admin/widgets/admin_table_view.dart';

void main() {
  Map<String, dynamic> buildGetListJson() {
    return {
      'status': true,
      'message': 'Delivery partners fetched successfully.',
      'data': [
        {
          'id': '2494f067-d0b0-4b41-9137-4fb77bc47d56',
          'partnerCode': 'RFDP002',
          'userId': 'ac6ce790-125c-4864-86f4-66a019d0cf97',
          'firstName': 'Suraj',
          'lastName': 'Yadav',
          'email': 'deliverypartner01@rusticfil.com',
          'mobile': '9992530001',
          'countryCode': '+91',
          'profileImage': '',
          'vehicleType': 'Bike',
          'vehicleNumber': 'HR245080',
          'drivingLicenseNumber': 'HR0120250001234',
          'address': '12 MG Road',
          'city': 'Gurgugram',
          'state': 'Haryana',
          'pincode': '120007',
          'rating': '0.00',
          'completedDeliveries': 0,
          'totalEarnings': '0.00',
          'deliveryChargePerOrder': '0.00',
          'isAvailable': true,
          'isActive': true,
          'createdAt': '2026-12-09T05:46:37.608057Z',
          'updatedAt': '2026-12-09T08:56:56.717053Z',
        },
        {
          'id': 'a923119e-3ee8-4497-968f-70e5de0581a3',
          'partnerCode': 'RFDP001',
          'userId': '6eaf6d23-c927-41e6-97c8-5f093521b1d8',
          'firstName': 'Test-1',
          'lastName': 'Delivery',
          'email': 'test.delivery-staff@rusticfit.com',
          'mobile': '9876543221',
          'countryCode': '91',
          'profileImage': '',
          'vehicleType': '1',
          'vehicleNumber': 'HR56789090',
          'drivingLicenseNumber': '0',
          'address': 'House no 2',
          'city': 'Faridabad',
          'state': 'Haryana',
          'pincode': '1600068',
          'rating': '0.00',
          'completedDeliveries': 2,
          'totalEarnings': '100.00',
          'deliveryChargePerOrder': '1.00',
          'isAvailable': false,
          'isActive': true,
          'createdAt': '2026-08-16T16:59:20.283677Z',
          'updatedAt': '2026-08-22T12:19:20.875362Z',
        },
      ],
    };
  }

  Map<String, dynamic> buildCreateResponseJson() {
    return {
      'status': true,
      'message': 'Delivery partner created successfully.',
      'data': {
        'id': '17d070ee-7ab9-4e1b-81df-d570fc00d531',
        'partnerCode': 'RFDP003',
        'userId': '2ec36c0e-42d7-4589-a703-3795359e61f8',
        'firstName': 'Delivery Partner Fixture',
        'lastName': '',
        'email': 'delivery@ypmail.com',
        'mobile': '628325269',
        'countryCode': '+91',
        'profileImage': '',
        'address': 'Near By Mohali',
        'city': 'Mohali',
        'state': 'Punjab',
        'pincode': '140307',
        'rating': '0.00',
        'completedDeliveries': 0,
        'totalEarnings': '0.00',
        'deliveryChargePerOrder': '0',
        'isAvailable': true,
        'isActive': true,
        'createdAt': '2026-12-12T15:55:11.177270600+05:30',
        'updatedAt': '2026-12-12T15:55:11.177270600+05:30',
      },
    };
  }

  group('DeliveryPartner models & AdminService', () {
    test('parses GET /admin/delivery-partner list payload', () {
      final response = DeliveryPartnersResponse.fromJson(buildGetListJson());

      expect(response.status, isTrue);
      expect(response.data, hasLength(2));

      final first = response.data.first;
      expect(first.partnerCode, 'RFDP002');
      expect(first.fullName, 'Suraj Yadav');
      expect(first.formattedPhone, '+91 9992530001');
      expect(first.vehicleType, 'Bike');
      expect(first.vehicleNumber, 'HR245080');
      expect(first.drivingLicenseNumber, 'HR0120250001234');
      expect(first.isAvailable, isTrue);

      final second = response.data.last;
      expect(second.partnerCode, 'RFDP001');
      expect(second.formattedPhone, '+91 9876543221');
      expect(second.completedDeliveries, 2);
      expect(second.isAvailable, isFalse);
    });

    test('parses POST /admin/delivery-partner create response without optional fields', () {
      final response = DeliveryPartnerResponse.fromJson(buildCreateResponseJson());

      expect(response.status, isTrue);
      expect(response.data, isNotNull);
      final created = response.data!;
      expect(created.partnerCode, 'RFDP003');
      expect(created.fullName, 'Delivery Partner Fixture');
      expect(created.vehicleType, '');
      expect(created.vehicleNumber, '');
      expect(created.drivingLicenseNumber, '');
      expect(created.city, 'Mohali');
      expect(created.state, 'Punjab');
      expect(created.pincode, '140307');
    });

    test('getDeliveryPartners and createDeliveryPartner hit /admin/delivery-partner', () async {
      SharedPreferences.setMockInitialValues({});
      late String lastMethod;
      late String lastPath;
      late String multipartBody;

      final mockClient = MockClient((request) async {
        lastMethod = request.method;
        lastPath = request.url.path;
        if (request.method == 'GET') {
          return http.Response(jsonEncode(buildGetListJson()), 200);
        }
        multipartBody = request.body;
        return http.Response(jsonEncode(buildCreateResponseJson()), 201);
      });

      final service = AdminService(client: mockClient);
      final partners = await service.getDeliveryPartners();
      expect(lastMethod, 'GET');
      expect(lastPath, endsWith('/admin/delivery-partner'));
      expect(partners, hasLength(2));

      final created = await service.createDeliveryPartner(
        firstName: 'Delivery Partner Fixture',
        email: 'delivery@ypmail.com',
        mobile: '628325269',
        password: 'Secret123',
        countryCode: '+91',
        address: 'Near By Mohali',
        city: 'Mohali',
        state: 'Punjab',
        pincode: '140307',
      );

      expect(lastMethod, 'POST');
      expect(lastPath, endsWith('/admin/delivery-partner'));
      expect(multipartBody, contains('Delivery Partner Fixture'));
      expect(multipartBody, contains('delivery@ypmail.com'));
      expect(multipartBody, contains('140307'));
      expect(created.partnerCode, 'RFDP003');
    });

    test('getDeliveryPartners throws readable HTTP error on empty 404 body', () async {
      SharedPreferences.setMockInitialValues({});
      final mockClient = MockClient((_) async => http.Response('', 404));
      final service = AdminService(client: mockClient);

      await expectLater(
        service.getDeliveryPartners(),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('HTTP 404'),
          ),
        ),
      );
    });

    test('buildDeliveryPartnerByIdUri, updateDeliveryPartner, and deleteDeliveryPartner work cleanly', () async {
      SharedPreferences.setMockInitialValues({});
      const partnerId = '2494f067-d0b0-4b41-9137-4fb77bc47d56';
      expect(
        AdminService.buildDeliveryPartnerByIdUri(
          'https://example.com/api/v1',
          partnerId,
        ).toString(),
        'https://example.com/api/v1/admin/delivery-partner/$partnerId',
      );

      late String lastMethod;
      late String lastPath;
      late String lastBody;

      final mockClient = MockClient((request) async {
        lastMethod = request.method;
        lastPath = request.url.path;
        lastBody = request.body;
        if (request.method == 'PUT') {
          return http.Response(jsonEncode(buildCreateResponseJson()), 200);
        }
        return http.Response('', 204);
      });

      final service = AdminService(client: mockClient);
      final updated = await service.updateDeliveryPartner(
        deliveryPartnerId: partnerId,
        firstName: 'Suraj Updated',
        address: '15 MG Road',
        city: 'Gurugram',
        state: 'Haryana',
        pincode: '122001',
        vehicleNumber: 'HR26DK9999',
        isAvailable: false,
        isActive: true,
      );

      expect(lastMethod, 'PUT');
      expect(lastPath, endsWith('/admin/delivery-partner/$partnerId'));
      expect(lastBody, contains('Suraj Updated'));
      expect(lastBody, contains('HR26DK9999'));
      expect(lastBody, contains('false'));
      expect(updated.partnerCode, 'RFDP003');

      await service.deleteDeliveryPartner(partnerId);
      expect(lastMethod, 'DELETE');
      expect(lastPath, endsWith('/admin/delivery-partner/$partnerId'));
    });

    test('deleteDeliveryPartner throws readable HTTP error on 404', () async {
      SharedPreferences.setMockInitialValues({});
      final mockClient = MockClient((_) async => http.Response('', 404));
      final service = AdminService(client: mockClient);

      await expectLater(
        service.deleteDeliveryPartner('missing-id'),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('HTTP 404'),
          ),
        ),
      );
    });
  });

  group('DeliveryPartnersScreen widget behavior', () {
    Widget buildHarness({
      required Size size,
      required Future<List<DeliveryPartner>> Function() loadPartners,
      CreateDeliveryPartnerHandler? onCreatePartner,
      UpdateDeliveryPartnerHandler? onUpdatePartner,
      DeleteDeliveryPartnerHandler? onDeletePartner,
    }) {
      return MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: size),
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: DeliveryPartnersScreen(
                loadPartners: loadPartners,
                onCreatePartner: onCreatePartner,
                onUpdatePartner: onUpdatePartner,
                onDeletePartner: onDeletePartner,
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('renders desktop table, filters, details modal, and creates partner', (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final partners = DeliveryPartnersResponse.fromJson(buildGetListJson()).data;
      final createdPartner =
          DeliveryPartnerResponse.fromJson(buildCreateResponseJson()).data!;
      Map<String, dynamic>? capturedCreate;

      await tester.pumpWidget(
        buildHarness(
          size: const Size(1440, 1000),
          loadPartners: () async => partners,
          onCreatePartner: ({
            required String firstName,
            required String email,
            required String mobile,
            required String password,
            required String countryCode,
            required String address,
            required String city,
            required String state,
            required String pincode,
            String? lastName,
            String? vehicleType,
            String? vehicleNumber,
            String? drivingLicenseNumber,
            String? deliveryChargePerOrder,
            List<int>? profileImageBytes,
            String? profileImageFileName,
          }) async {
            capturedCreate = {
              'firstName': firstName,
              'email': email,
              'mobile': mobile,
              'password': password,
              'countryCode': countryCode,
              'address': address,
              'city': city,
              'state': state,
              'pincode': pincode,
            };
            partners.add(createdPartner);
            return createdPartner;
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Delivery Partners'), findsOneWidget);
      expect(find.text('Suraj Yadav'), findsOneWidget);
      expect(find.text('RFDP002'), findsOneWidget);
      expect(find.text('Test-1 Delivery'), findsOneWidget);

      // Filter by Available folder tab
      await tester.tap(
        find.descendant(
          of: find.byType(AdminFolderTabStrip),
          matching: find.text('Available'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Suraj Yadav'), findsOneWidget);
      expect(find.text('Test-1 Delivery'), findsNothing);

      // Reset to All folder tab
      await tester.tap(
        find.descendant(
          of: find.byType(AdminFolderTabStrip),
          matching: find.text('All'),
        ),
      );
      await tester.pumpAndSettle();

      // Open details modal via row overflow menu
      await tester.tap(find.byTooltip('Row actions').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Details'));
      await tester.pumpAndSettle();
      expect(find.text('Partner Code: RFDP002'), findsOneWidget);
      expect(find.text('HR0120250001234'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Close'));
      await tester.pumpAndSettle();

      // Open Add Delivery Partner dialog & submit
      await tester.tap(find.text('Add Delivery Partner'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'First Name *'),
        'Delivery Partner Fixture',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email *'),
        'delivery@ypmail.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password *'),
        'Secret123',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Mobile *'),
        '628325269',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Address *'),
        'Near By Mohali',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'City *'),
        'Mohali',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'State *'),
        'Punjab',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Pincode *'),
        '140307',
      );

      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Partner'));
      await tester.pumpAndSettle();

      expect(capturedCreate, isNotNull);
      expect(capturedCreate!['firstName'], 'Delivery Partner Fixture');
      expect(capturedCreate!['countryCode'], '+91');
      expect(capturedCreate!['pincode'], '140307');
      expect(find.text('RFDP003'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders cleanly without overflow on mobile viewport', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final partners = DeliveryPartnersResponse.fromJson(buildGetListJson()).data;

      await tester.pumpWidget(
        buildHarness(
          size: const Size(390, 844),
          loadPartners: () async => partners,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Suraj Yadav'), findsOneWidget);
      expect(find.text('Test-1 Delivery'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('edits and deletes a delivery partner', (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final partners = DeliveryPartnersResponse.fromJson(buildGetListJson()).data;
      String? deletedId;
      Map<String, dynamic>? updatedPayload;

      await tester.pumpWidget(
        buildHarness(
          size: const Size(1440, 1000),
          loadPartners: () async => List<DeliveryPartner>.from(partners),
          onUpdatePartner: ({
            required String deliveryPartnerId,
            required String firstName,
            required String address,
            required String city,
            required String state,
            required String pincode,
            String? lastName,
            String? vehicleType,
            String? vehicleNumber,
            String? drivingLicenseNumber,
            String? deliveryChargePerOrder,
            bool? isAvailable,
            bool? isActive,
            List<int>? profileImageBytes,
            String? profileImageFileName,
          }) async {
            updatedPayload = {
              'id': deliveryPartnerId,
              'firstName': firstName,
              'city': city,
              'isAvailable': isAvailable,
            };
            final idx = partners.indexWhere((p) => p.id == deliveryPartnerId);
            final old = partners[idx];
            final replacement = DeliveryPartner(
              id: old.id,
              partnerCode: old.partnerCode,
              userId: old.userId,
              firstName: firstName,
              lastName: lastName ?? old.lastName,
              email: old.email,
              mobile: old.mobile,
              countryCode: old.countryCode,
              profileImage: old.profileImage,
              vehicleType: vehicleType ?? old.vehicleType,
              vehicleNumber: vehicleNumber ?? old.vehicleNumber,
              drivingLicenseNumber:
                  drivingLicenseNumber ?? old.drivingLicenseNumber,
              address: address,
              city: city,
              state: state,
              pincode: pincode,
              rating: old.rating,
              completedDeliveries: old.completedDeliveries,
              totalEarnings: old.totalEarnings,
              deliveryChargePerOrder:
                  deliveryChargePerOrder ?? old.deliveryChargePerOrder,
              isAvailable: isAvailable ?? old.isAvailable,
              isActive: isActive ?? old.isActive,
              createdAt: old.createdAt,
              updatedAt: old.updatedAt,
            );
            partners[idx] = replacement;
            return replacement;
          },
          onDeletePartner: (id) async {
            deletedId = id;
            partners.removeWhere((p) => p.id == id);
          },
        ),
      );
      await tester.pumpAndSettle();

      // Edit first partner (Suraj Yadav) via row overflow menu
      final menuFinder = find.byTooltip('Row actions').first;
      await tester.ensureVisible(menuFinder);
      await tester.tap(menuFinder);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit Partner'));
      await tester.pumpAndSettle();

      expect(find.text('Update Delivery Partner'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'First Name *'),
        'Suraj Edited',
      );
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(updatedPayload?['id'], '2494f067-d0b0-4b41-9137-4fb77bc47d56');
      expect(updatedPayload?['firstName'], 'Suraj Edited');
      expect(find.text('Suraj Edited Yadav'), findsOneWidget);

      // Delete first partner via row overflow menu
      final deleteMenuFinder = find.byTooltip('Row actions').first;
      await tester.ensureVisible(deleteMenuFinder);
      await tester.tap(deleteMenuFinder);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete Partner'));
      await tester.pumpAndSettle();

      expect(find.text('Delete Delivery Partner?'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(deletedId, '2494f067-d0b0-4b41-9137-4fb77bc47d56');
      expect(find.text('Suraj Edited Yadav'), findsNothing);
      expect(find.text('Test-1 Delivery'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
