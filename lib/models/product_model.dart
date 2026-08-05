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
    return ProductsResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List?)
              ?.map((e) => Product.fromJson(e))
              .toList() ??
          [],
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
    return ProductResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? Product.fromJson(json['data']) : null,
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
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      categoryId: json['categoryId'] ?? '',
      categoryName: json['categoryName'] ?? '',
      subCategoryId: json['subCategoryId'] ?? '',
      subCategoryName: json['subCategoryName'] ?? '',
      productType: json['productType'] ?? 'STITCHING_SERVICE',
      productName: json['productName'] ?? '',
      productCode: json['productCode'] ?? '',
      productPrice: json['productPrice']?.toString() ?? '0.00',
      productImage: json['productImage'] ?? '',
      productImageGallery: (json['productImageGallery'] as List?)
              ?.map((e) => ProductImageGalleryItem.fromJson(e))
              .toList() ??
          [],
      productSize: (json['productSize'] as List?)
              ?.map((e) => ProductSizeItem.fromJson(e))
              .toList() ??
          [],
      productMeasurements: (json['productMeasurements'] as List?)
              ?.map((e) => ProductMeasurementItem.fromJson(e))
              .toList() ??
          [],
      description: json['description'] ?? '',
      stitchingPrice: json['stitchingPrice']?.toString() ?? '0.00',
      fabricDetails: json['fabricDetails'] ?? '',
      estimatedDeliveryDays: json['estimatedDeliveryDays'] ?? 0,
      displayOrder: json['displayOrder'] ?? 0,
      isCustomMeasurementRequired: json['isCustomMeasurementRequired'] ?? false,
      isActive: json['isActive'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }
}

class ProductImageGalleryItem {
  final String id;
  final String productId;
  final String imageUrl;
  final int displayOrder;
  final bool isActive;

  ProductImageGalleryItem({
    required this.id,
    required this.productId,
    required this.imageUrl,
    required this.displayOrder,
    required this.isActive,
  });

  factory ProductImageGalleryItem.fromJson(Map<String, dynamic> json) {
    return ProductImageGalleryItem(
      id: json['id'] ?? '',
      productId: json['productId'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      displayOrder: json['displayOrder'] ?? 0,
      isActive: json['isActive'] ?? false,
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

  ProductSizeItem({
    required this.id,
    required this.productId,
    required this.sizeId,
    required this.sizeCode,
    required this.sizeName,
    required this.displayOrder,
  });

  factory ProductSizeItem.fromJson(Map<String, dynamic> json) {
    return ProductSizeItem(
      id: json['id'] ?? '',
      productId: json['productId'] ?? '',
      sizeId: json['sizeId'] ?? '',
      sizeCode: json['sizeCode'] ?? '',
      sizeName: json['sizeName'] ?? '',
      displayOrder: json['displayOrder'] ?? 0,
    );
  }
}

class ProductMeasurementItem {
  final String id;
  final String measurementId;
  final String measurementName;
  final String measurementUnit;

  ProductMeasurementItem({
    required this.id,
    required this.measurementId,
    required this.measurementName,
    required this.measurementUnit,
  });

  factory ProductMeasurementItem.fromJson(Map<String, dynamic> json) {
    return ProductMeasurementItem(
      id: json['id'] ?? '',
      measurementId: json['measurementId'] ?? '',
      measurementName: json['measurementName'] ?? '',
      measurementUnit: json['measurementUnit'] ?? '',
    );
  }
}
