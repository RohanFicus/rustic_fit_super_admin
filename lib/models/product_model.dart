int _parseInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

bool _parseBool(dynamic value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is String) {
    final lower = value.toLowerCase();
    if (lower == 'true') return true;
    if (lower == 'false') return false;
  }
  return fallback;
}

class ProductsResponse {
  final bool status;
  final String message;
  final List<Product> data;

  ProductsResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ProductsResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'];
    final items = <Product>[];
    if (rawList is List) {
      for (final e in rawList) {
        if (e is Map<String, dynamic>) {
          items.add(Product.fromJson(e));
        } else if (e is Map) {
          items.add(Product.fromJson(Map<String, dynamic>.from(e)));
        }
      }
    }

    return ProductsResponse(
      status: _parseBool(json['status']),
      message: json['message']?.toString() ?? '',
      data: items,
    );
  }
}

class ProductResponse {
  final bool status;
  final String message;
  final Product? data;

  ProductResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return ProductResponse(
      status: _parseBool(json['status']),
      message: json['message']?.toString() ?? '',
      data: rawData is Map<String, dynamic>
          ? Product.fromJson(rawData)
          : (rawData is Map
                ? Product.fromJson(Map<String, dynamic>.from(rawData))
                : null),
    );
  }
}

class Product {
  final String id;
  final String categoryId;
  final String categoryName;
  final String subCategoryId;
  final String subCategoryName;
  final String productType;
  final String productName;
  final String productCode;
  final String productPrice;
  final String sellingPrice;
  final String productImage;
  final List<ProductImageGalleryItem> productImageGallery;
  final List<ProductSizeItem> productSize;
  final List<ProductMeasurementItem> productMeasurements;
  final String description;
  final String stitchingPrice;
  final String fabricDetails;
  final int estimatedDeliveryDays;
  final int displayOrder;
  final bool isCustomMeasurementRequired;
  final bool isActive;
  final String advancePercentage;
  final bool isTaxInclusive;
  final bool isFeatured;
  final bool isBanner;
  final int featuredDisplayOrder;
  final int bannerDisplayOrder;
  final String? bannerImageUrl;
  final String? bannerTitle;
  final String? bannerSubtitle;
  final bool availability;
  final String createdAt;
  final String updatedAt;

  Product({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.subCategoryId,
    required this.subCategoryName,
    required this.productType,
    required this.productName,
    required this.productCode,
    required this.productPrice,
    this.sellingPrice = '0.00',
    required this.productImage,
    required this.productImageGallery,
    required this.productSize,
    required this.productMeasurements,
    required this.description,
    required this.stitchingPrice,
    required this.fabricDetails,
    required this.estimatedDeliveryDays,
    required this.displayOrder,
    required this.isCustomMeasurementRequired,
    required this.isActive,
    this.advancePercentage = '0.00',
    this.isTaxInclusive = false,
    this.isFeatured = false,
    this.isBanner = false,
    this.featuredDisplayOrder = 0,
    this.bannerDisplayOrder = 0,
    this.bannerImageUrl,
    this.bannerTitle,
    this.bannerSubtitle,
    this.availability = true,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isReadyMade => productType.toUpperCase() == 'READY_MADE';

  double get sellingPriceValue =>
      double.tryParse(sellingPrice) ??
      (isReadyMade
          ? (double.tryParse(productPrice) ?? 0.0)
          : (double.tryParse(stitchingPrice) ?? 0.0));

  double get advancePercentValue => double.tryParse(advancePercentage) ?? 0.0;

  String get displayPrice {
    final parsedSelling = double.tryParse(sellingPrice);
    if (parsedSelling != null && parsedSelling > 0) {
      return sellingPrice;
    }
    return isReadyMade ? productPrice : stitchingPrice;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final productType = json['productType']?.toString() ?? 'STITCHING_SERVICE';
    final productPrice = json['productPrice']?.toString() ?? '0.00';
    final stitchingPrice = json['stitchingPrice']?.toString() ?? '0.00';
    final fallbackSelling =
        productType.toUpperCase() == 'READY_MADE' ? productPrice : stitchingPrice;

    final rawBannerImageUrl = json['bannerImageUrl']?.toString().trim();
    final rawBannerTitle = json['bannerTitle']?.toString().trim();
    final rawBannerSubtitle = json['bannerSubtitle']?.toString().trim();

    return Product(
      id: json['id']?.toString() ?? '',
      categoryId: json['categoryId']?.toString() ?? '',
      categoryName: json['categoryName']?.toString() ?? '',
      subCategoryId: json['subCategoryId']?.toString() ?? '',
      subCategoryName: json['subCategoryName']?.toString() ?? '',
      productType: productType,
      productName: json['productName']?.toString() ?? '',
      productCode: json['productCode']?.toString() ?? '',
      productPrice: productPrice,
      sellingPrice: json['sellingPrice']?.toString() ?? fallbackSelling,
      productImage: json['productImage']?.toString() ?? '',
      productImageGallery: (json['productImageGallery'] as List?)
              ?.whereType<Map>()
              .map(
                (e) => ProductImageGalleryItem.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList() ??
          [],
      productSize: (json['productSize'] as List?)
              ?.whereType<Map>()
              .map(
                (e) => ProductSizeItem.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList() ??
          [],
      productMeasurements: (json['productMeasurements'] as List?)
              ?.whereType<Map>()
              .map(
                (e) => ProductMeasurementItem.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList() ??
          [],
      description: json['description']?.toString() ?? '',
      stitchingPrice: stitchingPrice,
      fabricDetails: json['fabricDetails']?.toString() ?? '',
      estimatedDeliveryDays: _parseInt(json['estimatedDeliveryDays']),
      displayOrder: _parseInt(json['displayOrder']),
      isCustomMeasurementRequired:
          _parseBool(json['isCustomMeasurementRequired']),
      isActive: _parseBool(json['isActive']),
      advancePercentage: json['advancePercentage']?.toString() ?? '0.00',
      isTaxInclusive: _parseBool(json['isTaxInclusive']),
      isFeatured: _parseBool(json['isFeatured']),
      isBanner: _parseBool(json['isBanner']),
      featuredDisplayOrder: _parseInt(json['featuredDisplayOrder']),
      bannerDisplayOrder: _parseInt(json['bannerDisplayOrder']),
      bannerImageUrl:
          rawBannerImageUrl != null && rawBannerImageUrl.isNotEmpty
              ? rawBannerImageUrl
              : null,
      bannerTitle: rawBannerTitle != null && rawBannerTitle.isNotEmpty
          ? rawBannerTitle
          : null,
      bannerSubtitle:
          rawBannerSubtitle != null && rawBannerSubtitle.isNotEmpty
              ? rawBannerSubtitle
              : null,
      availability: _parseBool(json['availability'], fallback: true),
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
    );
  }
}

class ProductImageGalleryItem {
  final String id;
  final String productId;
  final String imageUrl;
  final int displayOrder;
  final bool isActive;
  final String? createdAt;
  final String? updatedAt;

  ProductImageGalleryItem({
    required this.id,
    required this.productId,
    required this.imageUrl,
    required this.displayOrder,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory ProductImageGalleryItem.fromJson(Map<String, dynamic> json) {
    return ProductImageGalleryItem(
      id: json['id']?.toString() ?? '',
      productId: json['productId']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? '',
      displayOrder: _parseInt(json['displayOrder']),
      isActive: _parseBool(json['isActive']),
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
    );
  }
}

class ProductSizeItem {
  final String id;
  final String productId;
  final String sizeId;
  final String sizeCode;
  final String sizeName;
  final int displayOrder;
  final String? createdAt;
  final String? updatedAt;

  ProductSizeItem({
    required this.id,
    required this.productId,
    required this.sizeId,
    required this.sizeCode,
    required this.sizeName,
    required this.displayOrder,
    this.createdAt,
    this.updatedAt,
  });

  factory ProductSizeItem.fromJson(Map<String, dynamic> json) {
    return ProductSizeItem(
      id: json['id']?.toString() ?? '',
      productId: json['productId']?.toString() ?? '',
      sizeId: json['sizeId']?.toString() ?? '',
      sizeCode: json['sizeCode']?.toString() ?? '',
      sizeName: json['sizeName']?.toString() ?? '',
      displayOrder: _parseInt(json['displayOrder']),
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
    );
  }
}

class ProductMeasurementItem {
  final String id;
  final String measurementId;
  final String measurementName;
  final String measurementUnit;
  final bool isRequired;

  ProductMeasurementItem({
    required this.id,
    required this.measurementId,
    required this.measurementName,
    required this.measurementUnit,
    this.isRequired = false,
  });

  factory ProductMeasurementItem.fromJson(Map<String, dynamic> json) {
    return ProductMeasurementItem(
      id: json['id']?.toString() ?? '',
      measurementId: json['measurementId']?.toString() ?? '',
      measurementName: json['measurementName']?.toString() ?? '',
      measurementUnit: json['measurementUnit']?.toString() ?? '',
      isRequired: _parseBool(json['isRequired']),
    );
  }
}
