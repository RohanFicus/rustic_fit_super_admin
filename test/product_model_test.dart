import 'package:flutter_test/flutter_test.dart';
import 'package:ruscfit_super_admin/models/product_model.dart';
import 'package:ruscfit_super_admin/services/admin_service.dart';

void main() {
  group('ProductsResponse.fromJson', () {
    test('parses READY_MADE, banner, and STITCHING_SERVICE products with new fields', () {
      final sampleJson = <String, dynamic>{
        'status': true,
        'message': 'SUCCESS',
        'data': [
          {
            'id': '3eba2e5f-3018-429a-b62d-3346131beb00',
            'categoryId': 'cat-1',
            'categoryName': 'Mens',
            'subCategoryId': 'sub-1',
            'subCategoryName': 'Formal Shirts',
            'productType': 'READY_MADE',
            'productName': 'Premium Slim Fit Formal Shirt',
            'productCode': 'PSF000001',
            'productPrice': '1299.00',
            'productImage': 'http://example.com/1.png',
            'productImageGallery': [],
            'productSize': [
              {
                'id': 'ps-1',
                'productId': '3eba2e5f-3018-429a-b62d-3346131beb00',
                'sizeId': 's-1',
                'sizeCode': 'S',
                'sizeName': 'Small',
                'displayOrder': 1,
                'createdAt': '2026-12-05T13:17:27.305150Z',
                'updatedAt': '2026-12-05T13:17:27.305150Z',
              },
            ],
            'productMeasurements': [],
            'description': 'Slim fit formal shirt',
            'stitchingPrice': '0.00',
            'fabricDetails': 'Premium Cotton',
            'estimatedDeliveryDays': 3,
            'displayOrder': 10,
            'isCustomMeasurementRequired': true,
            'isActive': true,
            'advancePercentage': '0.00',
            'isTaxInclusive': true,
            'createdAt': '2026-12-05T13:17:27.275145Z',
            'updatedAt': '2026-12-05T13:17:27.275145Z',
            'isFeatured': true,
            'isBanner': false,
            'featuredDisplayOrder': 2,
            'bannerDisplayOrder': 0,
            'sellingPrice': '1299.00',
            'availability': true,
          },
          {
            'id': 'fe60892b-4baf-4b79-ace7-8f6fb8d6ab3c',
            'categoryId': 'cat-1',
            'categoryName': 'Mens',
            'subCategoryId': 'sub-1',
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
            'bannerImageUrl': 'http://example.com/banner.png',
            'bannerTitle': 'Royal Oxford Collection 1',
            'bannerSubtitle': 'Redefine Your Everyday Elegance',
            'sellingPrice': '1599.00',
            'availability': true,
          },
          {
            'id': '7324b623-212a-47e6-80e1-130cf72f20c7',
            'categoryId': 'cat-1',
            'categoryName': 'Mens',
            'subCategoryId': 'sub-1',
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
                'measurementId': 'meas-1',
                'measurementName': 'CHEST',
                'measurementUnit': 'CM',
                'isRequired': true,
              },
              {
                'id': 'm2',
                'measurementId': 'meas-2',
                'measurementName': 'HIP',
                'measurementUnit': 'INCH',
                'isRequired': false,
              },
            ],
            'description': 'Custom stitching',
            'stitchingPrice': '999.00',
            'fabricDetails': 'Customer Provided Fabric',
            'estimatedDeliveryDays': 6,
            'displayOrder': 8,
            'isCustomMeasurementRequired': true,
            'isActive': true,
            'advancePercentage': '30.00',
            'isTaxInclusive': true,
            'isFeatured': false,
            'isBanner': false,
            'featuredDisplayOrder': 1,
            'bannerDisplayOrder': 0,
            'sellingPrice': '999.00',
            'availability': false,
          },
        ],
      };

      final response = ProductsResponse.fromJson(sampleJson);
      expect(response.status, isTrue);
      expect(response.data.length, 3);

      final featured = response.data[0];
      expect(featured.isReadyMade, isTrue);
      expect(featured.isFeatured, isTrue);
      expect(featured.featuredDisplayOrder, 2);
      expect(featured.sellingPrice, '1299.00');
      expect(featured.isTaxInclusive, isTrue);
      expect(featured.availability, isTrue);
      expect(featured.bannerImageUrl, isNull);

      final banner = response.data[1];
      expect(banner.isBanner, isTrue);
      expect(banner.bannerDisplayOrder, 1);
      expect(banner.bannerImageUrl, 'http://example.com/banner.png');
      expect(banner.bannerTitle, 'Royal Oxford Collection 1');
      expect(banner.bannerSubtitle, 'Redefine Your Everyday Elegance');

      final stitching = response.data[2];
      expect(stitching.isReadyMade, isFalse);
      expect(stitching.advancePercentage, '30.00');
      expect(stitching.advancePercentValue, 30.0);
      expect(stitching.availability, isFalse);
      expect(stitching.productMeasurements.length, 2);
      expect(stitching.productMeasurements[0].isRequired, isTrue);
      expect(stitching.productMeasurements[1].isRequired, isFalse);
    });
  });

  group('AdminService.buildProductPromotionFields', () {
    test('serializes featured and banner fields and omits blank banner strings', () {
      final enabledFields = AdminService.buildProductPromotionFields(
        isFeatured: true,
        isBanner: true,
        featuredDisplayOrder: 2,
        bannerDisplayOrder: 1,
        bannerImageUrl: 'https://example.com/banner.png',
        bannerTitle: 'Seasonal collection',
        bannerSubtitle: 'Explore the collection',
      );

      expect(enabledFields, {
        'isFeatured': 'true',
        'featuredDisplayOrder': '2',
        'isBanner': 'true',
        'bannerDisplayOrder': '1',
        'bannerImageUrl': 'https://example.com/banner.png',
        'bannerTitle': 'Seasonal collection',
        'bannerSubtitle': 'Explore the collection',
      });

      final disabledFields = AdminService.buildProductPromotionFields(
        isFeatured: false,
        isBanner: false,
        featuredDisplayOrder: 0,
        bannerDisplayOrder: 0,
        bannerImageUrl: '   ',
        bannerTitle: '',
        bannerSubtitle: null,
      );

      expect(disabledFields, {
        'isFeatured': 'false',
        'featuredDisplayOrder': '0',
        'isBanner': 'false',
        'bannerDisplayOrder': '0',
      });
    });

    test('buildProductsUri appends banner=true and featured=true query params', () {
      const base = 'https://example.com/api/v1';
      expect(
        AdminService.buildProductsUri(base).toString(),
        'https://example.com/api/v1/admin/product',
      );
      expect(
        AdminService.buildProductsUri(base, banner: true).toString(),
        'https://example.com/api/v1/admin/product?banner=true',
      );
      expect(
        AdminService.buildProductsUri(base, banner: true, featured: false)
            .toString(),
        'https://example.com/api/v1/admin/product?banner=true&featured=false',
      );
    });

    test('buildProductBannerImageUri and buildBannerMetadataFields format banner upload request', () {
      const base = 'https://example.com/api/v1';
      expect(
        AdminService.buildProductBannerImageUri(base, 'prod-123').toString(),
        'https://example.com/api/v1/admin/product/prod-123/banner/image',
      );

      expect(
        AdminService.buildBannerMetadataFields(
          bannerDisplayOrder: 3,
          bannerTitle: 'New collection',
          bannerSubtitle: 'Explore the collection',
        ),
        {
          'bannerDisplayOrder': '3',
          'bannerTitle': 'New collection',
          'bannerSubtitle': 'Explore the collection',
        },
      );
    });
  });
}
