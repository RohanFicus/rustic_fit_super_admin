import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruscfit_super_admin/models/category_model.dart';
import 'package:ruscfit_super_admin/models/product_model.dart';
import 'package:ruscfit_super_admin/models/sub_category_model.dart';
import 'package:ruscfit_super_admin/screens/products_screen.dart';

const _testProductBannerPng = <int>[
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
  List<Product> buildSampleProducts() {
    return ProductsResponse.fromJson({
      'status': true,
      'message': 'SUCCESS',
      'data': [
        {
          'id': 'p1',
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
          'productSize': [
            {
              'id': 'ps1',
              'productId': 'p1',
              'sizeId': 's1',
              'sizeCode': 'M',
              'sizeName': 'Medium',
              'displayOrder': 1,
            },
          ],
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
          'isBanner': false,
          'featuredDisplayOrder': 2,
          'bannerDisplayOrder': 0,
          'sellingPrice': '1299.00',
          'availability': true,
        },
        {
          'id': 'p2',
          'categoryId': 'c1',
          'categoryName': 'Mens',
          'subCategoryId': 'sc1',
          'subCategoryName': 'Formal Shirts',
          'productType': 'STITCHING_SERVICE',
          'productName': 'Executive Formal Shirt Stitching',
          'productCode': 'EFS000001',
          'productPrice': '0.00',
          'productImage': '',
          'productImageGallery': [],
          'productSize': [],
          'productMeasurements': [
            {
              'id': 'm1',
              'measurementId': 'meas1',
              'measurementName': 'CHEST',
              'measurementUnit': 'CM',
              'isRequired': true,
            },
          ],
          'description': 'Custom-fit shirt stitching',
          'stitchingPrice': '999.00',
          'fabricDetails': 'Customer Provided Fabric',
          'estimatedDeliveryDays': 6,
          'displayOrder': 8,
          'isCustomMeasurementRequired': true,
          'isActive': true,
          'advancePercentage': '30.00',
          'isTaxInclusive': false,
          'isFeatured': false,
          'isBanner': true,
          'featuredDisplayOrder': 0,
          'bannerDisplayOrder': 1,
          'bannerTitle': 'Executive Stitching Promo',
          'bannerSubtitle': 'Tailored to Perfection',
          'sellingPrice': '999.00',
          'availability': false,
        },
      ],
    }).data;
  }

  Widget wrapScreen(Future<List<Product>> Function() loadProducts) {
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 1400,
          height: 900,
          child: SingleChildScrollView(
            child: ProductsScreen(
              loadProducts: loadProducts,
              loadCategories: () async => [],
              loadSubCategories: () async => [],
              loadSizes: () async => [],
              loadMeasurements: () async => [],
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders sellingPrice, badges, filters, and product details modal', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      wrapScreen(() async => buildSampleProducts()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Product Catalog'), findsOneWidget);
    expect(find.text('Premium Slim Fit Formal Shirt'), findsOneWidget);
    expect(find.text('Executive Formal Shirt Stitching'), findsOneWidget);

    // Selling prices & tax/advance/featured/banner badges
    expect(find.text('₹1299.00'), findsOneWidget);
    expect(find.text('₹999.00'), findsOneWidget);
    expect(find.text('FEATURED #2'), findsOneWidget);
    expect(find.text('BANNER #1'), findsOneWidget);
    expect(find.text('Adv 30%'), findsOneWidget);
    expect(find.text('Incl. Tax'), findsOneWidget);
    expect(find.text('Excl. Tax'), findsOneWidget);

    // Filter by Stitching Service
    await tester.tap(find.widgetWithText(ChoiceChip, 'Stitching Service'));
    await tester.pumpAndSettle();

    expect(find.text('Premium Slim Fit Formal Shirt'), findsNothing);
    expect(find.text('Executive Formal Shirt Stitching'), findsOneWidget);

    // Tap product card to open details modal
    await tester.tap(find.text('Executive Formal Shirt Stitching'));
    await tester.pumpAndSettle();

    expect(find.text('Executive Stitching Promo'), findsOneWidget);
    expect(find.text('Tailored to Perfection'), findsOneWidget);
    expect(find.text('CHEST (CM)'), findsOneWidget);
    expect(find.text('REQUIRED'), findsOneWidget);
  });

  testWidgets('add dialog reveals featured/banner controls and edit submits them', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sampleProducts = buildSampleProducts();
    Map<String, dynamic>? capturedUpdate;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 1400,
            height: 900,
            child: SingleChildScrollView(
              child: ProductsScreen(
                loadProducts: () async => sampleProducts,
                loadCategories: () async => [
                  Category(
                    id: 'c1',
                    categoryName: 'Mens',
                    categoryImage: '',
                    displayOrder: 1,
                    isActive: true,
                    createdAt: '',
                    updatedAt: '',
                  ),
                ],
                loadSubCategories: () async => [
                  SubCategory(
                    id: 'sc1',
                    categoryId: 'c1',
                    categoryName: 'Mens',
                    subCategoryName: 'Formal Shirts',
                    subCategoryImage: '',
                    displayOrder: 1,
                    isActive: true,
                    createdAt: '',
                    updatedAt: '',
                  ),
                ],
                loadSizes: () async => [],
                loadMeasurements: () async => [],
                onUpdateProduct: ({
                  required productId,
                  required categoryId,
                  required subCategoryId,
                  required productName,
                  required description,
                  required productPrice,
                  required stitchingPrice,
                  required fabricDetails,
                  required estimatedDeliveryDays,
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
                  capturedUpdate = {
                    'productId': productId,
                    'isFeatured': isFeatured,
                    'isBanner': isBanner,
                    'featuredDisplayOrder': featuredDisplayOrder,
                    'bannerDisplayOrder': bannerDisplayOrder,
                    'bannerImageUrl': bannerImageUrl,
                    'bannerTitle': bannerTitle,
                    'bannerSubtitle': bannerSubtitle,
                  };
                  return sampleProducts.first;
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Open Add New Product dialog and toggle Featured + Banner switches
    await tester.tap(find.text('Add New Product'));
    await tester.pumpAndSettle();

    expect(find.text('Featured & Banner Settings'), findsOneWidget);
    expect(find.text('Featured Display Order'), findsNothing);
    expect(find.text('Banner Title'), findsNothing);

    await tester.ensureVisible(find.text('Mark as Featured'));
    await tester.tap(find.text('Mark as Featured'));
    await tester.pumpAndSettle();
    expect(find.text('Featured Display Order'), findsOneWidget);

    await tester.ensureVisible(find.text('Use as Banner'));
    await tester.tap(find.text('Use as Banner'));
    await tester.pumpAndSettle();
    expect(find.text('Banner Display Order'), findsOneWidget);
    expect(find.text('Banner Title'), findsOneWidget);
    expect(find.text('Banner Subtitle'), findsOneWidget);
    expect(find.text('Banner Image URL'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // 2. Open Edit dialog on first product (isFeatured=true, isBanner=false)
    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Catalog Product'), findsOneWidget);
    expect(find.text('Featured Display Order'), findsOneWidget);
    expect(find.text('Banner Title'), findsNothing);

    // Enable Banner on edit, enter banner details, and save
    await tester.ensureVisible(find.text('Use as Banner'));
    await tester.tap(find.text('Use as Banner'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'e.g. Seasonal collection'),
      'Seasonal collection',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'e.g. Explore the collection'),
      'Explore the collection',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'https://...'),
      'https://example.com/banner.png',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(capturedUpdate, isNotNull);
    expect(capturedUpdate!['productId'], 'p1');
    expect(capturedUpdate!['isFeatured'], isTrue);
    expect(capturedUpdate!['featuredDisplayOrder'], 2);
    expect(capturedUpdate!['isBanner'], isTrue);
    expect(capturedUpdate!['bannerDisplayOrder'], 0);
    expect(capturedUpdate!['bannerTitle'], 'Seasonal collection');
    expect(capturedUpdate!['bannerSubtitle'], 'Explore the collection');
    expect(
      capturedUpdate!['bannerImageUrl'],
      'https://example.com/banner.png',
    );
  });

  testWidgets('edit product uploads picked banner image file via onUploadBannerImage', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sampleProducts = buildSampleProducts();
    Map<String, dynamic>? capturedUpload;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 1400,
            height: 900,
            child: SingleChildScrollView(
              child: ProductsScreen(
                loadProducts: () async => sampleProducts,
                loadCategories: () async => [
                  Category(
                    id: 'c1',
                    categoryName: 'Mens',
                    categoryImage: '',
                    displayOrder: 1,
                    isActive: true,
                    createdAt: '',
                    updatedAt: '',
                  ),
                ],
                loadSubCategories: () async => [
                  SubCategory(
                    id: 'sc1',
                    categoryId: 'c1',
                    categoryName: 'Mens',
                    subCategoryName: 'Formal Shirts',
                    subCategoryImage: '',
                    displayOrder: 1,
                    isActive: true,
                    createdAt: '',
                    updatedAt: '',
                  ),
                ],
                loadSizes: () async => [],
                loadMeasurements: () async => [],
                pickBannerImage: () async => (
                  bytes: Uint8List.fromList(_testProductBannerPng),
                  fileName: 'product_banner.png',
                ),
                onUpdateProduct: ({
                  required productId,
                  required categoryId,
                  required subCategoryId,
                  required productName,
                  required description,
                  required productPrice,
                  required stitchingPrice,
                  required fabricDetails,
                  required estimatedDeliveryDays,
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
                }) async => sampleProducts.first,
                onUploadBannerImage: ({
                  required productId,
                  required bannerImageBytes,
                  required bannerImageFileName,
                  bannerDisplayOrder,
                  bannerTitle,
                  bannerSubtitle,
                }) async {
                  capturedUpload = {
                    'productId': productId,
                    'fileName': bannerImageFileName,
                    'bannerDisplayOrder': bannerDisplayOrder,
                    'bannerTitle': bannerTitle,
                  };
                  return sampleProducts.first;
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Use as Banner'));
    await tester.tap(find.text('Use as Banner'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Upload Banner Image'));
    await tester.tap(find.text('Upload Banner Image'));
    await tester.pumpAndSettle();

    expect(find.text('product_banner.png'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'e.g. Seasonal collection'),
      'New collection',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(capturedUpload, isNotNull);
    expect(capturedUpload!['productId'], 'p1');
    expect(capturedUpload!['fileName'], 'product_banner.png');
    expect(capturedUpload!['bannerTitle'], 'New collection');
  });
}
