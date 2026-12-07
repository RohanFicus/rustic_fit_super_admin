import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruscfit_super_admin/models/product_model.dart';
import 'package:ruscfit_super_admin/screens/banners_screen.dart';

const _testPngBytes = <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
  0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
  0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
];

void main() {
  List<Product> buildSampleBannerProducts() {
    return ProductsResponse.fromJson({
      'status': true,
      'message': 'SUCCESS',
      'data': [
        {
          'id': 'p2',
          'categoryId': 'c1',
          'categoryName': 'Mens',
          'subCategoryId': 'sc1',
          'subCategoryName': 'Formal Shirts',
          'productType': 'READY_MADE',
          'productName': 'Premium Slim Fit Formal Shirt',
          'productCode': 'PSF000001',
          'productPrice': '1299.00',
          'productImage': '',
          'productImageGallery': [],
          'productSize': [],
          'productMeasurements': [],
          'description': 'Slim fit shirt',
          'stitchingPrice': '0.00',
          'fabricDetails': 'Premium Cotton',
          'estimatedDeliveryDays': 3,
          'displayOrder': 10,
          'isCustomMeasurementRequired': true,
          'isActive': true,
          'advancePercentage': '0.00',
          'isTaxInclusive': true,
          'isFeatured': true,
          'isBanner': true,
          'featuredDisplayOrder': 2,
          'bannerDisplayOrder': 2,
          'bannerImageUrl': '',
          'bannerTitle': 'Seasional Collection',
          'bannerSubtitle': 'Check this out',
          'sellingPrice': '1299.00',
          'availability': true,
        },
        {
          'id': 'p1',
          'categoryId': 'c1',
          'categoryName': 'Mens',
          'subCategoryId': 'sc1',
          'subCategoryName': 'Formal Shirts',
          'productType': 'READY_MADE',
          'productName': 'Royal Oxford Formal Shirt',
          'productCode': 'ROF000001',
          'productPrice': '1599.00',
          'productImage': '',
          'productImageGallery': [],
          'productSize': [],
          'productMeasurements': [],
          'description': 'Oxford shirt',
          'stitchingPrice': '0.00',
          'fabricDetails': 'Premium Oxford Cotton',
          'estimatedDeliveryDays': 2,
          'displayOrder': 11,
          'isCustomMeasurementRequired': true,
          'isActive': true,
          'advancePercentage': '0.00',
          'isTaxInclusive': true,
          'isFeatured': false,
          'isBanner': true,
          'featuredDisplayOrder': 0,
          'bannerDisplayOrder': 1,
          'bannerImageUrl': '',
          'bannerTitle': 'Royal Oxford Collection 1',
          'bannerSubtitle': 'Redefine Your Everyday Elegance',
          'sellingPrice': '1599.00',
          'availability': true,
        },
      ],
    }).data;
  }

  List<Product> buildAllCatalogProducts() {
    final banners = buildSampleBannerProducts();
    final nonBanner = Product.fromJson({
      'id': 'p3',
      'categoryId': 'c1',
      'categoryName': 'Mens',
      'subCategoryId': 'sc1',
      'subCategoryName': 'Formal Shirts',
      'productType': 'READY_MADE',
      'productName': 'Executive Formal Shirt',
      'productCode': 'EFS000002',
      'productPrice': '1499.00',
      'productImage': '',
      'productImageGallery': [],
      'productSize': [],
      'productMeasurements': [],
      'description': 'Executive shirt',
      'stitchingPrice': '0.00',
      'fabricDetails': 'Premium Cotton',
      'estimatedDeliveryDays': 3,
      'displayOrder': 9,
      'isCustomMeasurementRequired': true,
      'isActive': true,
      'isFeatured': false,
      'isBanner': false,
      'featuredDisplayOrder': 1,
      'bannerDisplayOrder': 0,
      'sellingPrice': '1499.00',
      'availability': true,
    });
    return [...banners, nonBanner];
  }

  Widget wrapScreen({
    required Future<List<Product>> Function() loadBanners,
    Future<List<Product>> Function()? loadAll,
    BannerUpdateProductHandler? onUpdateProduct,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 1400,
          height: 900,
          child: SingleChildScrollView(
            child: BannersScreen(
              loadBannerProducts: loadBanners,
              loadAllProducts: loadAll,
              onUpdateProduct: onUpdateProduct,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders sorted banner cards and supports edit, add, and remove', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final updates = <Map<String, dynamic>>[];

    await tester.pumpWidget(
      wrapScreen(
        loadBanners: () async => buildSampleBannerProducts(),
        loadAll: () async => buildAllCatalogProducts(),
        onUpdateProduct: ({
          required productId,
          required categoryId,
          required subCategoryId,
          required productName,
          required description,
          required productPrice,
          required stitchingPrice,
          required fabricDetails,
          required int estimatedDeliveryDays,
          required productSizesJson,
          required productMeasurementsJson,
          required productType,
          productImageBytes,
          productImageFileName,
          galleryImagesBytes,
          galleryImagesFileNames,
          isActive,
          isFeatured,
          isBanner,
          featuredDisplayOrder,
          bannerDisplayOrder,
          bannerImageUrl,
          bannerTitle,
          bannerSubtitle,
        }) async {
          updates.add({
            'productId': productId,
            'isBanner': isBanner,
            'bannerDisplayOrder': bannerDisplayOrder,
            'bannerTitle': bannerTitle,
            'bannerSubtitle': bannerSubtitle,
            'bannerImageUrl': bannerImageUrl,
            'isFeatured': isFeatured,
          });
          return buildSampleBannerProducts().first;
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home Slider Banners'), findsOneWidget);
    expect(find.text('2 active banner products configured'), findsOneWidget);
    expect(find.text('Royal Oxford Collection 1'), findsOneWidget);
    expect(find.text('Seasional Collection'), findsOneWidget);
    expect(find.text('ORDER #1'), findsOneWidget);
    expect(find.text('ORDER #2'), findsOneWidget);
    expect(find.text('FEATURED #2'), findsOneWidget);

    // 1. Edit first sorted banner (p1, ORDER #1)
    await tester.tap(find.byTooltip('Edit Banner').first);
    await tester.pumpAndSettle();

    expect(find.text('Edit Banner Settings'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'e.g. Royal Oxford Collection 1'),
      'Updated Royal Oxford',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(updates.length, 1);
    expect(updates.last['productId'], 'p1');
    expect(updates.last['isBanner'], true);
    expect(updates.last['bannerTitle'], 'Updated Royal Oxford');

    // 2. Add Banner promotes non-banner product p3
    await tester.tap(find.text('Add Banner'));
    await tester.pumpAndSettle();

    expect(find.text('Add Product Banner'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'e.g. Royal Oxford Collection 1'),
      'Executive Promo',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Add Banner'));
    await tester.pumpAndSettle();

    expect(updates.length, 2);
    expect(updates.last['productId'], 'p3');
    expect(updates.last['isBanner'], true);
    expect(updates.last['bannerTitle'], 'Executive Promo');

    // 3. Remove Banner sets isBanner=false
    await tester.tap(find.byTooltip('Remove Banner').first);
    await tester.pumpAndSettle();
    expect(find.text('Remove Banner?'), findsOneWidget);
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(updates.length, 3);
    expect(updates.last['productId'], 'p1');
    expect(updates.last['isBanner'], false);
    expect(updates.last['bannerDisplayOrder'], 0);
  });

  testWidgets('renders error state and retries on failure', (
    WidgetTester tester,
  ) async {
    var attempts = 0;

    await tester.pumpWidget(
      wrapScreen(
        loadBanners: () async {
          attempts++;
          if (attempts == 1) {
            throw Exception('Unable to reach server');
          }
          return buildSampleBannerProducts();
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load banners'), findsOneWidget);
    expect(find.text('Unable to reach server'), findsOneWidget);

    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();

    expect(find.text('Royal Oxford Collection 1'), findsOneWidget);
    expect(attempts, 2);
  });

  testWidgets('uploads picked banner image via onUploadBannerImage on edit', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Map<String, dynamic>? uploadedBanner;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 1400,
            height: 900,
            child: SingleChildScrollView(
              child: BannersScreen(
                loadBannerProducts: () async => buildSampleBannerProducts(),
                pickBannerImage: () async => (
                  bytes: Uint8List.fromList(_testPngBytes),
                  fileName: 'hero_banner.png',
                ),
                onUploadBannerImage: ({
                  required productId,
                  required bannerImageBytes,
                  required bannerImageFileName,
                  bannerDisplayOrder,
                  bannerTitle,
                  bannerSubtitle,
                }) async {
                  uploadedBanner = {
                    'productId': productId,
                    'fileName': bannerImageFileName,
                    'byteLength': bannerImageBytes.length,
                    'bannerDisplayOrder': bannerDisplayOrder,
                    'bannerTitle': bannerTitle,
                    'bannerSubtitle': bannerSubtitle,
                  };
                  return buildSampleBannerProducts().first;
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit Banner').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Upload Banner Image'));
    await tester.pumpAndSettle();

    expect(find.text('hero_banner.png'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'e.g. Royal Oxford Collection 1'),
      'New collection',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(uploadedBanner, isNotNull);
    expect(uploadedBanner!['productId'], 'p1');
    expect(uploadedBanner!['fileName'], 'hero_banner.png');
    expect(uploadedBanner!['byteLength'], _testPngBytes.length);
    expect(uploadedBanner!['bannerTitle'], 'New collection');
    expect(uploadedBanner!['bannerDisplayOrder'], 1);
  });
}
