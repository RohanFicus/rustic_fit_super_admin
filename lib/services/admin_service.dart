import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:ruscfit_super_admin/models/category_model.dart';
import 'package:ruscfit_super_admin/models/measurement_model.dart';
import 'package:ruscfit_super_admin/models/size_model.dart';
import 'package:ruscfit_super_admin/models/sub_category_model.dart';
import 'package:ruscfit_super_admin/models/service_location_model.dart';
import 'package:ruscfit_super_admin/models/product_model.dart';
import 'package:ruscfit_super_admin/models/customer_model.dart';
import 'package:ruscfit_super_admin/models/tailor_model.dart';
import 'package:ruscfit_super_admin/models/delivery_partner_model.dart';
import 'package:ruscfit_super_admin/models/order_model.dart';
import 'package:ruscfit_super_admin/models/dashboard_model.dart';
import 'package:ruscfit_super_admin/models/payment_attempt_model.dart';
import 'package:ruscfit_super_admin/services/storage_service.dart';
import 'package:ruscfit_super_admin/services/config.dart';

class AdminService {
  final String baseUrl = ApiConfig.baseUrl;
  final http.Client? _client;

  AdminService({http.Client? client}) : _client = client;

  Future<Map<String, String>> _getHeaders({bool isMultipart = false}) async {
    final token = await StorageService().getToken();
    return {
      if (!isMultipart) 'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ==========================================
  // CATEGORIES
  // ==========================================

  Future<List<Category>> getCategories() async {
    final url = Uri.parse('$baseUrl/admin/categories');

    final response = await http.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final categoryResponse = CategoryResponse.fromJson(jsonResponse);
      return categoryResponse.data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to fetch categories');
    }
  }

  Future<Category> createCategory({
    required String categoryName,
    required List<int> imageBytes,
    required String fileName,
  }) async {
    final url = Uri.parse('$baseUrl/admin/categories');
    final request = http.MultipartRequest('POST', url);

    request.headers.addAll(await _getHeaders(isMultipart: true));
    request.fields['categoryName'] = categoryName;

    request.files.add(
      http.MultipartFile.fromBytes(
        'categoryImage',
        imageBytes,
        filename: fileName,
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonResponse = jsonDecode(response.body);
      return Category.fromJson(jsonResponse['data']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to create category');
    }
  }

  Future<Category> updateCategory({
    required String categoryId,
    required String categoryName,
    List<int>? imageBytes,
    String? fileName,
    bool? isActive,
  }) async {
    final url = Uri.parse('$baseUrl/admin/categories/$categoryId');
    final request = http.MultipartRequest('PUT', url);

    request.headers.addAll(await _getHeaders(isMultipart: true));
    request.fields['categoryName'] = categoryName;
    if (isActive != null) {
      request.fields['isActive'] = isActive.toString();
    }

    if (imageBytes != null && fileName != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'categoryImage',
          imageBytes,
          filename: fileName,
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonResponse = jsonDecode(response.body);
      return Category.fromJson(jsonResponse['data']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to update category');
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    final url = Uri.parse('$baseUrl/admin/categories/$categoryId');

    final response = await http.delete(url, headers: await _getHeaders());

    if (response.statusCode != 200 && response.statusCode != 204) {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to delete category');
    }
  }

  // ==========================================
  // SUB-CATEGORIES
  // ==========================================

  Future<List<SubCategory>> getSubCategories() async {
    final url = Uri.parse('$baseUrl/admin/sub-categories');

    final response = await http.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final subCategoryResponse = SubCategoryResponse.fromJson(jsonResponse);
      return subCategoryResponse.data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to fetch sub-categories');
    }
  }

  Future<SubCategory> createSubCategory({
    required String categoryId,
    required String subCategoryName,
    required List<int> imageBytes,
    required String fileName,
  }) async {
    final url = Uri.parse('$baseUrl/admin/sub-categories');
    final request = http.MultipartRequest('POST', url);

    request.headers.addAll(await _getHeaders(isMultipart: true));
    request.fields['categoryId'] = categoryId;
    request.fields['subCategoryName'] = subCategoryName;

    request.files.add(
      http.MultipartFile.fromBytes(
        'subCategoryImage',
        imageBytes,
        filename: fileName,
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonResponse = jsonDecode(response.body);
      return SubCategory.fromJson(jsonResponse['data']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to create sub-category');
    }
  }

  Future<SubCategory> updateSubCategory({
    required String subCategoryId,
    required String categoryId,
    required String subCategoryName,
    List<int>? imageBytes,
    String? fileName,
    bool? isActive,
  }) async {
    final url = Uri.parse('$baseUrl/admin/sub-categories/$subCategoryId');
    final request = http.MultipartRequest('PUT', url);

    request.headers.addAll(await _getHeaders(isMultipart: true));
    request.fields['categoryId'] = categoryId;
    request.fields['subCategoryName'] = subCategoryName;
    if (isActive != null) {
      request.fields['isActive'] = isActive.toString();
    }

    if (imageBytes != null && fileName != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'subCategoryImage',
          imageBytes,
          filename: fileName,
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonResponse = jsonDecode(response.body);
      return SubCategory.fromJson(jsonResponse['data']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to update sub-category');
    }
  }

  Future<void> deleteSubCategory(String subCategoryId) async {
    final url = Uri.parse('$baseUrl/admin/sub-categories/$subCategoryId');

    final response = await http.delete(url, headers: await _getHeaders());

    if (response.statusCode != 200 && response.statusCode != 204) {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to delete sub-category');
    }
  }

  // ==========================================
  // MEASUREMENTS
  // ==========================================

  Future<List<Measurement>> getMeasurements() async {
    final url = Uri.parse('$baseUrl/admin/measurements');

    final response = await http.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final measurementResponse = MeasurementResponse.fromJson(jsonResponse);
      return measurementResponse.data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to fetch measurements');
    }
  }

  Future<Measurement> createMeasurement({
    required String measurementName,
    required String measurementUnit,
  }) async {
    final url = Uri.parse('$baseUrl/admin/measurements');
    final response = await http.post(
      url,
      headers: await _getHeaders(),
      body: jsonEncode({
        'measurementName': measurementName,
        'measurementUnit': measurementUnit,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonResponse = jsonDecode(response.body);
      return Measurement.fromJson(jsonResponse['data']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to create measurement');
    }
  }

  Future<Measurement> updateMeasurement({
    required String measurementId,
    required String measurementName,
    required String measurementUnit,
    required bool isActive,
  }) async {
    final url = Uri.parse('$baseUrl/admin/measurements/$measurementId');
    final response = await http.put(
      url,
      headers: await _getHeaders(),
      body: jsonEncode({
        'measurementName': measurementName,
        'measurementUnit': measurementUnit,
        'isActive': isActive,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonResponse = jsonDecode(response.body);
      return Measurement.fromJson(jsonResponse['data']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to update measurement');
    }
  }

  Future<void> deleteMeasurement(String measurementId) async {
    final url = Uri.parse('$baseUrl/admin/measurements/$measurementId');

    final response = await http.delete(url, headers: await _getHeaders());

    if (response.statusCode != 200 && response.statusCode != 204) {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to delete measurement');
    }
  }

  // ==========================================
  // SIZES
  // ==========================================

  Future<List<SizeData>> getSizes() async {
    final url = Uri.parse('$baseUrl/admin/sizes');

    final response = await http.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final sizesResponse = SizesResponse.fromJson(jsonResponse);
      return sizesResponse.data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to fetch sizes');
    }
  }

  Future<SizeData?> getSizeById(String sizeId) async {
    final url = Uri.parse('$baseUrl/admin/sizes/$sizeId');

    final response = await http.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final sizeResponse = SizeResponse.fromJson(jsonResponse);
      return sizeResponse.data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to fetch size');
    }
  }

  Future<SizeData> createSize({
    required String sizeCode,
    required String sizeName,
    bool isActive = true,
  }) async {
    final url = Uri.parse('$baseUrl/admin/sizes');
    final response = await http.post(
      url,
      headers: await _getHeaders(),
      body: jsonEncode({
        'sizeCode': sizeCode,
        'sizeName': sizeName,
        'isActive': isActive,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonResponse = jsonDecode(response.body);
      return SizeData.fromJson(jsonResponse['data']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to create size');
    }
  }

  Future<SizeData> updateSize({
    required String sizeId,
    required String sizeCode,
    required String sizeName,
    required bool isActive,
  }) async {
    final url = Uri.parse('$baseUrl/admin/sizes/$sizeId');
    final response = await http.put(
      url,
      headers: await _getHeaders(),
      body: jsonEncode({
        'sizeCode': sizeCode,
        'sizeName': sizeName,
        'isActive': isActive,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonResponse = jsonDecode(response.body);
      return SizeData.fromJson(jsonResponse['data']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to update size');
    }
  }

  Future<void> deleteSize(String sizeId) async {
    final url = Uri.parse('$baseUrl/admin/sizes/$sizeId');

    final response = await http.delete(url, headers: await _getHeaders());

    if (response.statusCode != 200 && response.statusCode != 204) {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to delete size');
    }
  }

  // ==========================================
  // SERVICE LOCATIONS
  // ==========================================

  Future<List<ServiceLocation>> getServiceLocations() async {
    final url = Uri.parse('$baseUrl/admin/service-locations');

    final response = await http.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final serviceLocationsResponse = ServiceLocationsResponse.fromJson(jsonResponse);
      return serviceLocationsResponse.data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to fetch service locations');
    }
  }

  Future<ServiceLocation> createServiceLocation({
    required String stateName,
    required String cityName,
    required String pincode,
    required double deliveryCharge,
    required double minimumOrderAmount,
    required bool pickupAvailable,
    required bool homeVisitAvailable,
    required bool deliveryAvailable,
    required int estimatedDeliveryDays,
    required int displayOrder,
    bool isActive = true,
  }) async {
    final url = Uri.parse('$baseUrl/admin/service-locations');
    final response = await http.post(
      url,
      headers: await _getHeaders(),
      body: jsonEncode({
        'stateName': stateName,
        'cityName': cityName,
        'pincode': pincode,
        'deliveryCharge': deliveryCharge.toStringAsFixed(2),
        'minimumOrderAmount': minimumOrderAmount.toStringAsFixed(2),
        'pickupAvailable': pickupAvailable,
        'homeVisitAvailable': homeVisitAvailable,
        'deliveryAvailable': deliveryAvailable,
        'estimatedDeliveryDays': estimatedDeliveryDays,
        'displayOrder': displayOrder,
        'isActive': isActive,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonResponse = jsonDecode(response.body);
      return ServiceLocation.fromJson(jsonResponse['data']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to create service location');
    }
  }

  Future<ServiceLocation> updateServiceLocation({
    required String serviceLocationId,
    required String stateName,
    required String cityName,
    required String pincode,
    required double deliveryCharge,
    required double minimumOrderAmount,
    required bool pickupAvailable,
    required bool homeVisitAvailable,
    required bool deliveryAvailable,
    required int estimatedDeliveryDays,
    required bool isActive,
  }) async {
    final url = Uri.parse('$baseUrl/admin/service-locations/$serviceLocationId');
    final response = await http.put(
      url,
      headers: await _getHeaders(),
      body: jsonEncode({
        'stateName': stateName,
        'cityName': cityName,
        'pincode': pincode,
        'deliveryCharge': deliveryCharge.toStringAsFixed(2),
        'minimumOrderAmount': minimumOrderAmount.toStringAsFixed(2),
        'pickupAvailable': pickupAvailable,
        'homeVisitAvailable': homeVisitAvailable,
        'deliveryAvailable': deliveryAvailable,
        'estimatedDeliveryDays': estimatedDeliveryDays,
        'isActive': isActive,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonResponse = jsonDecode(response.body);
      return ServiceLocation.fromJson(jsonResponse['data']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to update service location');
    }
  }

  Future<void> deleteServiceLocation(String serviceLocationId) async {
    final url = Uri.parse('$baseUrl/admin/service-locations/$serviceLocationId');

    final response = await http.delete(url, headers: await _getHeaders());

    if (response.statusCode != 200 && response.statusCode != 204) {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to delete service location');
    }
  }

  // ==========================================
  // PRODUCTS
  // ==========================================

  static Uri buildProductsUri(
    String baseUrl, {
    bool? banner,
    bool? featured,
  }) {
    final queryParams = <String, String>{};
    if (banner != null) queryParams['banner'] = banner.toString();
    if (featured != null) queryParams['featured'] = featured.toString();

    final baseUri = Uri.parse('$baseUrl/admin/product');
    return queryParams.isEmpty
        ? baseUri
        : baseUri.replace(
            queryParameters: {
              ...baseUri.queryParameters,
              ...queryParams,
            },
          );
  }

  Future<List<Product>> getProducts({bool? banner, bool? featured}) async {
    final url = buildProductsUri(baseUrl, banner: banner, featured: featured);

    final response = await http.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final productsResponse = ProductsResponse.fromJson(jsonResponse);
      return productsResponse.data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to fetch products');
    }
  }

  Future<List<Product>> getBannerProducts() => getProducts(banner: true);

  static Uri buildProductBannerImageUri(String baseUrl, String productId) {
    return Uri.parse('$baseUrl/admin/product/$productId/banner/image');
  }

  /// Builds optional banner metadata form-data fields (`bannerTitle`,
  /// `bannerSubtitle`, `bannerDisplayOrder`).
  static Map<String, String> buildBannerMetadataFields({
    int? bannerDisplayOrder,
    String? bannerTitle,
    String? bannerSubtitle,
  }) {
    final fields = <String, String>{};
    if (bannerDisplayOrder != null) {
      fields['bannerDisplayOrder'] = bannerDisplayOrder.toString();
    }
    final trimmedTitle = bannerTitle?.trim();
    if (trimmedTitle != null && trimmedTitle.isNotEmpty) {
      fields['bannerTitle'] = trimmedTitle;
    }
    final trimmedSubtitle = bannerSubtitle?.trim();
    if (trimmedSubtitle != null && trimmedSubtitle.isNotEmpty) {
      fields['bannerSubtitle'] = trimmedSubtitle;
    }
    return fields;
  }

  /// Builds multipart form-data fields for product featured & banner settings.
  static Map<String, String> buildProductPromotionFields({
    bool? isFeatured,
    bool? isBanner,
    int? featuredDisplayOrder,
    int? bannerDisplayOrder,
    String? bannerImageUrl,
    String? bannerTitle,
    String? bannerSubtitle,
  }) {
    final fields = <String, String>{};
    if (isFeatured != null) {
      fields['isFeatured'] = isFeatured.toString();
    }
    if (featuredDisplayOrder != null) {
      fields['featuredDisplayOrder'] = featuredDisplayOrder.toString();
    }
    if (isBanner != null) {
      fields['isBanner'] = isBanner.toString();
    }
    fields.addAll(
      buildBannerMetadataFields(
        bannerDisplayOrder: bannerDisplayOrder,
        bannerTitle: bannerTitle,
        bannerSubtitle: bannerSubtitle,
      ),
    );
    final trimmedImageUrl = bannerImageUrl?.trim();
    if (trimmedImageUrl != null && trimmedImageUrl.isNotEmpty) {
      fields['bannerImageUrl'] = trimmedImageUrl;
    }
    return fields;
  }

  Future<Product> createProduct({
    required String categoryId,
    required String subCategoryId,
    required String productName,
    required String description,
    required double productPrice,
    required double stitchingPrice,
    required String fabricDetails,
    required int estimatedDeliveryDays,
    required String productSizesJson,
    required String productMeasurementsJson,
    required String productType,
    required List<int> productImageBytes,
    required String productImageFileName,
    required List<List<int>> galleryImagesBytes,
    required List<String> galleryImagesFileNames,
    bool? isFeatured,
    bool? isBanner,
    int? featuredDisplayOrder,
    int? bannerDisplayOrder,
    String? bannerImageUrl,
    String? bannerTitle,
    String? bannerSubtitle,
  }) async {
    final url = Uri.parse('$baseUrl/admin/products');
    final request = http.MultipartRequest('POST', url);

    request.headers.addAll(await _getHeaders(isMultipart: true));
    request.fields['categoryId'] = categoryId;
    request.fields['subCategoryId'] = subCategoryId;
    request.fields['productType'] = productType;
    request.fields['productName'] = productName;
    request.fields['description'] = description;
    request.fields['productPrice'] = productPrice.toString();
    request.fields['stitchingPrice'] = stitchingPrice.toString();
    request.fields['fabricDetails'] = fabricDetails;
    request.fields['estimatedDeliveryDays'] = estimatedDeliveryDays.toString();
    request.fields['productSizes'] = productSizesJson;
    request.fields['productMeasurements'] = productMeasurementsJson;
    request.fields.addAll(
      buildProductPromotionFields(
        isFeatured: isFeatured,
        isBanner: isBanner,
        featuredDisplayOrder: featuredDisplayOrder,
        bannerDisplayOrder: bannerDisplayOrder,
        bannerImageUrl: bannerImageUrl,
        bannerTitle: bannerTitle,
        bannerSubtitle: bannerSubtitle,
      ),
    );

    request.files.add(
      http.MultipartFile.fromBytes(
        'productImage',
        productImageBytes,
        filename: productImageFileName,
      ),
    );

    for (int i = 0; i < galleryImagesBytes.length; i++) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'galleryImages',
          galleryImagesBytes[i],
          filename: galleryImagesFileNames[i],
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonResponse = jsonDecode(response.body);
      return Product.fromJson(jsonResponse['data']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to create product');
    }
  }

  Future<Product> updateProduct({
    required String productId,
    required String categoryId,
    required String subCategoryId,
    required String productName,
    required String description,
    required double productPrice,
    required double stitchingPrice,
    required String fabricDetails,
    required int estimatedDeliveryDays,
    required String productSizesJson,
    required String productMeasurementsJson,
    required String productType,
    List<int>? productImageBytes,
    String? productImageFileName,
    List<List<int>>? galleryImagesBytes,
    List<String>? galleryImagesFileNames,
    bool? isActive,
    bool? isFeatured,
    bool? isBanner,
    int? featuredDisplayOrder,
    int? bannerDisplayOrder,
    String? bannerImageUrl,
    String? bannerTitle,
    String? bannerSubtitle,
  }) async {
    final url = Uri.parse('$baseUrl/admin/products/$productId');
    final request = http.MultipartRequest('PUT', url);

    request.headers.addAll(await _getHeaders(isMultipart: true));
    request.fields['categoryId'] = categoryId;
    request.fields['subCategoryId'] = subCategoryId;
    request.fields['productType'] = productType;
    request.fields['productName'] = productName;
    request.fields['description'] = description;
    request.fields['productPrice'] = productPrice.toString();
    request.fields['stitchingPrice'] = stitchingPrice.toString();
    request.fields['fabricDetails'] = fabricDetails;
    request.fields['estimatedDeliveryDays'] = estimatedDeliveryDays.toString();
    request.fields['productSizes'] = productSizesJson;
    request.fields['productMeasurements'] = productMeasurementsJson;
    if (isActive != null) {
      request.fields['isActive'] = isActive.toString();
    }
    request.fields.addAll(
      buildProductPromotionFields(
        isFeatured: isFeatured,
        isBanner: isBanner,
        featuredDisplayOrder: featuredDisplayOrder,
        bannerDisplayOrder: bannerDisplayOrder,
        bannerImageUrl: bannerImageUrl,
        bannerTitle: bannerTitle,
        bannerSubtitle: bannerSubtitle,
      ),
    );

    if (productImageBytes != null && productImageFileName != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'productImage',
          productImageBytes,
          filename: productImageFileName,
        ),
      );
    }

    if (galleryImagesBytes != null && galleryImagesFileNames != null) {
      for (int i = 0; i < galleryImagesBytes.length; i++) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'galleryImages',
            galleryImagesBytes[i],
            filename: galleryImagesFileNames[i],
          ),
        );
      }
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonResponse = jsonDecode(response.body);
      return Product.fromJson(jsonResponse['data']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to update product');
    }
  }

  Future<Product?> updateProductBannerImage({
    required String productId,
    required List<int> bannerImageBytes,
    required String bannerImageFileName,
    int? bannerDisplayOrder,
    String? bannerTitle,
    String? bannerSubtitle,
  }) async {
    final url = buildProductBannerImageUri(baseUrl, productId);
    final request = http.MultipartRequest('PUT', url);

    request.headers.addAll(await _getHeaders(isMultipart: true));
    request.fields.addAll(
      buildBannerMetadataFields(
        bannerDisplayOrder: bannerDisplayOrder,
        bannerTitle: bannerTitle,
        bannerSubtitle: bannerSubtitle,
      ),
    );
    request.files.add(
      http.MultipartFile.fromBytes(
        'bannerImage',
        bannerImageBytes,
        filename: bannerImageFileName,
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonResponse = jsonDecode(response.body);
      final rawData = jsonResponse['data'];
      if (rawData is Map<String, dynamic>) {
        return Product.fromJson(rawData);
      }
      if (rawData is Map) {
        return Product.fromJson(Map<String, dynamic>.from(rawData));
      }
      return null;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(
        errorData['message'] ?? 'Failed to update product banner image',
      );
    }
  }

  Future<void> deleteProduct(String productId) async {
    final url = Uri.parse('$baseUrl/admin/products/$productId');

    final response = await http.delete(url, headers: await _getHeaders());

    if (response.statusCode != 200 && response.statusCode != 204) {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to delete product');
    }
  }

  // ==========================================
  // CUSTOMERS
  // ==========================================

  Future<List<Customer>> getCustomers() async {
    final url = Uri.parse('$baseUrl/admin/customers');

    final response = await http.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final customersResponse = CustomersResponse.fromJson(jsonResponse);
      return customersResponse.data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to fetch customers');
    }
  }

  Future<Customer?> getCustomerById(String customerId) async {
    final url = Uri.parse('$baseUrl/admin/customers/$customerId');

    final response = await http.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final customerResponse = CustomerResponse.fromJson(jsonResponse);
      return customerResponse.data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to fetch customer');
    }
  }

  Future<List<CustomerAddress>> getCustomerAddresses(String customerId) async {
    final url = Uri.parse('$baseUrl/admin/customers/$customerId/addresses');

    final response = await http.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final addressesResponse = CustomerAddressesResponse.fromJson(jsonResponse);
      return addressesResponse.data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to fetch customer addresses');
    }
  }

  Future<CustomerAddress?> getCustomerAddressById(String addressId) async {
    final url = Uri.parse('$baseUrl/admin/customers/address/$addressId');

    final response = await http.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final addressResponse = CustomerAddressResponse.fromJson(jsonResponse);
      return addressResponse.data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to fetch address');
    }
  }

  Future<Customer?> getCustomerByUserId(String userId) async {
    final url = Uri.parse('$baseUrl/admin/customers/user/$userId');

    final response = await http.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final customerResponse = CustomerResponse.fromJson(jsonResponse);
      return customerResponse.data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to fetch customer by user ID');
    }
  }

  // ==========================================
  // TAILORS
  // ==========================================

  Future<List<Tailor>> getTailors() async {
    final url = Uri.parse('$baseUrl/admin/tailors');

    final response = await http.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final tailorsResponse = TailorsResponse.fromJson(jsonResponse);
      return tailorsResponse.data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to fetch tailors');
    }
  }

  Future<Tailor> createTailor({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String mobile,
    required String countryCode,
    required int experienceYears,
    required String specialization,
    required String address,
    required String city,
    required String state,
    required String pincode,
    required double visitCharge,
    required double stitchingCommissionPercent,
    List<int>? profileImageBytes,
    String? profileImageFileName,
  }) async {
    final url = Uri.parse('$baseUrl/admin/tailors');
    final request = http.MultipartRequest('POST', url);

    request.headers.addAll(await _getHeaders(isMultipart: true));
    request.fields['firstName'] = firstName;
    request.fields['lastName'] = lastName;
    request.fields['email'] = email;
    request.fields['password'] = password;
    request.fields['mobile'] = mobile;
    request.fields['countryCode'] = countryCode;
    request.fields['experienceYears'] = experienceYears.toString();
    request.fields['specialization'] = specialization;
    request.fields['address'] = address;
    request.fields['city'] = city;
    request.fields['state'] = state;
    request.fields['pincode'] = pincode;
    request.fields['visitCharge'] = visitCharge.toString();
    request.fields['stitchingCommissionPercent'] = stitchingCommissionPercent.toString();

    if (profileImageBytes != null && profileImageFileName != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'profileImage',
          profileImageBytes,
          filename: profileImageFileName,
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonResponse = jsonDecode(response.body);
      return Tailor.fromJson(jsonResponse['data']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to create tailor');
    }
  }

  Future<Tailor> updateTailor({
    required String tailorId,
    required String firstName,
    required String lastName,
    required int experienceYears,
    required String specialization,
    required String address,
    required String city,
    required String state,
    required String pincode,
    required double visitCharge,
    required double stitchingCommissionPercent,
    List<int>? profileImageBytes,
    String? profileImageFileName,
    bool? isAvailable,
    bool? isActive,
  }) async {
    final url = Uri.parse('$baseUrl/admin/tailors/$tailorId');
    final request = http.MultipartRequest('PUT', url);

    request.headers.addAll(await _getHeaders(isMultipart: true));
    request.fields['firstName'] = firstName;
    request.fields['lastName'] = lastName;
    request.fields['experienceYears'] = experienceYears.toString();
    request.fields['specialization'] = specialization;
    request.fields['address'] = address;
    request.fields['city'] = city;
    request.fields['state'] = state;
    request.fields['pincode'] = pincode;
    request.fields['visitCharge'] = visitCharge.toString();
    request.fields['stitchingCommissionPercent'] = stitchingCommissionPercent.toString();
    if (isAvailable != null) {
      request.fields['isAvailable'] = isAvailable.toString();
    }
    if (isActive != null) {
      request.fields['isActive'] = isActive.toString();
    }

    if (profileImageBytes != null && profileImageFileName != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'profileImage',
          profileImageBytes,
          filename: profileImageFileName,
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonResponse = jsonDecode(response.body);
      return Tailor.fromJson(jsonResponse['data']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to update tailor');
    }
  }

  // ==========================================
  // ORDERS
  // ==========================================

  Future<List<OrderData>> getOrders() async {
    final url = Uri.parse('$baseUrl/admin/order');
    final response = await http.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final ordersResponse = OrdersResponse.fromJson(jsonResponse);
      return ordersResponse.data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to fetch orders');
    }
  }

  Future<OrderData> updateOrder(String orderId, Map<String, dynamic> body) async {
    final url = Uri.parse('$baseUrl/admin/order/$orderId');
    final response = await http.put(
      url,
      headers: await _getHeaders(),
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      return OrderData.fromJson(jsonResponse['data']);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to update order');
    }
  }

  static Uri buildAssignTailorUri(String baseUrl, String orderId) {
    return Uri.parse('$baseUrl/admin/order/$orderId/assign-tailor');
  }

  static Map<String, dynamic>? _tryDecodeJsonMap(String body) {
    if (body.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  /// Parses the response from `PUT /admin/order/<orderId>/assign-tailor`,
  /// safely handling empty (`Content-Length: 0`) or non-JSON error bodies.
  static OrderData parseAssignTailorResponse(http.Response response) {
    final jsonResponse = _tryDecodeJsonMap(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      if (jsonResponse != null) {
        final orderResponse = OrderResponse.fromJson(jsonResponse);
        if (orderResponse.data != null) {
          return orderResponse.data!;
        }
        if (orderResponse.message.isNotEmpty) {
          throw Exception(orderResponse.message);
        }
      }
      throw Exception('Assign tailor response contained no order data');
    }

    final serverMessage = jsonResponse?['message']?.toString();
    throw Exception(
      (serverMessage != null && serverMessage.isNotEmpty)
          ? serverMessage
          : 'Failed to assign tailor to order (HTTP ${response.statusCode})',
    );
  }

  Future<OrderData> assignTailorToOrder({
    required String orderId,
    required String tailorId,
  }) async {
    final url = buildAssignTailorUri(baseUrl, orderId);
    final headers = await _getHeaders();
    final body = jsonEncode({'tailorId': tailorId});
    final response = _client != null
        ? await _client.put(url, headers: headers, body: body)
        : await http.put(url, headers: headers, body: body);

    return parseAssignTailorResponse(response);
  }

  // ==========================================
  // DASHBOARD
  // ==========================================

  Future<DashboardData> getDashboard() async {
    final url = Uri.parse('$baseUrl/admin/dashboard');
    final response = await http.get(url, headers: await _getHeaders());

    final jsonResponse = jsonDecode(response.body);
    if (response.statusCode == 200) {
      final dashboardResponse = DashboardResponse.fromJson(jsonResponse);
      if (dashboardResponse.data != null) {
        return dashboardResponse.data!;
      }
      throw Exception(
        dashboardResponse.message.isNotEmpty
            ? dashboardResponse.message
            : 'Dashboard response contained no data',
      );
    } else {
      throw Exception(
        jsonResponse['message'] ?? 'Failed to fetch dashboard data',
      );
    }
  }

  // ==========================================
  // TRANSACTIONS / PAYMENT ATTEMPTS
  // ==========================================

  Future<List<PaymentAttempt>> getPaymentAttempts() async {
    final url = Uri.parse('$baseUrl/admin/payment/attempts');
    final response = await http.get(url, headers: await _getHeaders());

    final jsonResponse = _tryDecodeJsonMap(response.body);
    if (response.statusCode == 200) {
      final attemptsResponse = PaymentAttemptsResponse.fromJson(jsonResponse ?? {});
      return attemptsResponse.data;
    } else {
      throw Exception(
        _extractErrorMessage(
          jsonResponse,
          response.statusCode,
          'Failed to fetch payment attempts',
        ),
      );
    }
  }

  // ==========================================
  // DELIVERY PARTNERS
  // ==========================================

  static Uri buildDeliveryPartnerUri(String baseUrl) {
    return Uri.parse('$baseUrl/admin/delivery-partner');
  }

  static Uri buildDeliveryPartnerByIdUri(
    String baseUrl,
    String deliveryPartnerId,
  ) {
    return Uri.parse('$baseUrl/admin/delivery-partner/$deliveryPartnerId');
  }

  static String _extractErrorMessage(
    Map<String, dynamic>? jsonResponse,
    int statusCode,
    String fallback,
  ) {
    final serverMessage = jsonResponse?['message']?.toString().trim();
    if (serverMessage != null && serverMessage.isNotEmpty) {
      return serverMessage;
    }
    return '$fallback (HTTP $statusCode)';
  }

  void _populateOptionalDeliveryPartnerFields(
    http.MultipartRequest request, {
    String? lastName,
    String? vehicleType,
    String? vehicleNumber,
    String? drivingLicenseNumber,
    String? deliveryChargePerOrder,
    bool? isAvailable,
    bool? isActive,
    List<int>? profileImageBytes,
    String? profileImageFileName,
  }) {
    final optionalFields = <String, String?>{
      'lastName': lastName,
      'vehicleType': vehicleType,
      'vehicleNumber': vehicleNumber,
      'drivingLicenseNumber': drivingLicenseNumber,
      'deliveryChargePerOrder': deliveryChargePerOrder,
      if (isAvailable != null) 'isAvailable': isAvailable.toString(),
      if (isActive != null) 'isActive': isActive.toString(),
    };
    for (final entry in optionalFields.entries) {
      final value = entry.value?.trim();
      if (value != null && value.isNotEmpty) {
        request.fields[entry.key] = value;
      }
    }

    if (profileImageBytes != null &&
        profileImageBytes.isNotEmpty &&
        profileImageFileName != null &&
        profileImageFileName.trim().isNotEmpty) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'profileImage',
          profileImageBytes,
          filename: profileImageFileName.trim(),
        ),
      );
    }
  }

  DeliveryPartner _parseDeliveryPartnerSingleResponse(
    http.Response response, {
    required String emptyDataError,
    required String failureFallback,
  }) {
    final jsonResponse = _tryDecodeJsonMap(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      if (jsonResponse != null) {
        final partnerResponse = DeliveryPartnerResponse.fromJson(jsonResponse);
        if (partnerResponse.data != null) {
          return partnerResponse.data!;
        }
        if (partnerResponse.message.isNotEmpty) {
          throw Exception(partnerResponse.message);
        }
      }
      throw Exception(emptyDataError);
    }

    throw Exception(
      _extractErrorMessage(jsonResponse, response.statusCode, failureFallback),
    );
  }

  /// Fetches all delivery partners from `GET /admin/delivery-partner`.
  Future<List<DeliveryPartner>> getDeliveryPartners() async {
    final url = buildDeliveryPartnerUri(baseUrl);
    final headers = await _getHeaders();
    final response = _client != null
        ? await _client.get(url, headers: headers)
        : await http.get(url, headers: headers);

    final jsonResponse = _tryDecodeJsonMap(response.body);
    if (response.statusCode == 200 && jsonResponse != null) {
      return DeliveryPartnersResponse.fromJson(jsonResponse).data;
    }
    throw Exception(
      _extractErrorMessage(
        jsonResponse,
        response.statusCode,
        'Failed to fetch delivery partners',
      ),
    );
  }

  /// Creates a delivery partner via `POST /admin/delivery-partner` multipart form-data.
  Future<DeliveryPartner> createDeliveryPartner({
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
    final url = buildDeliveryPartnerUri(baseUrl);
    final request = http.MultipartRequest('POST', url);
    request.headers.addAll(await _getHeaders(isMultipart: true));

    request.fields['firstName'] = firstName.trim();
    request.fields['email'] = email.trim();
    request.fields['mobile'] = mobile.trim();
    request.fields['password'] = password;
    request.fields['countryCode'] = countryCode.trim();
    request.fields['address'] = address.trim();
    request.fields['city'] = city.trim();
    request.fields['state'] = state.trim();
    request.fields['pincode'] = pincode.trim();

    _populateOptionalDeliveryPartnerFields(
      request,
      lastName: lastName,
      vehicleType: vehicleType,
      vehicleNumber: vehicleNumber,
      drivingLicenseNumber: drivingLicenseNumber,
      deliveryChargePerOrder: deliveryChargePerOrder,
      profileImageBytes: profileImageBytes,
      profileImageFileName: profileImageFileName,
    );

    final streamedResponse = _client != null
        ? await _client.send(request)
        : await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return _parseDeliveryPartnerSingleResponse(
      response,
      emptyDataError: 'Create delivery partner response contained no data',
      failureFallback: 'Failed to create delivery partner',
    );
  }

  /// Updates an existing delivery partner via `PUT /admin/delivery-partner/<id>`.
  Future<DeliveryPartner> updateDeliveryPartner({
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
    final url = buildDeliveryPartnerByIdUri(baseUrl, deliveryPartnerId);
    final request = http.MultipartRequest('PUT', url);
    request.headers.addAll(await _getHeaders(isMultipart: true));

    request.fields['firstName'] = firstName.trim();
    request.fields['address'] = address.trim();
    request.fields['city'] = city.trim();
    request.fields['state'] = state.trim();
    request.fields['pincode'] = pincode.trim();

    _populateOptionalDeliveryPartnerFields(
      request,
      lastName: lastName,
      vehicleType: vehicleType,
      vehicleNumber: vehicleNumber,
      drivingLicenseNumber: drivingLicenseNumber,
      deliveryChargePerOrder: deliveryChargePerOrder,
      isAvailable: isAvailable,
      isActive: isActive,
      profileImageBytes: profileImageBytes,
      profileImageFileName: profileImageFileName,
    );

    final streamedResponse = _client != null
        ? await _client.send(request)
        : await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return _parseDeliveryPartnerSingleResponse(
      response,
      emptyDataError: 'Update delivery partner response contained no data',
      failureFallback: 'Failed to update delivery partner',
    );
  }

  /// Deletes a delivery partner via `DELETE /admin/delivery-partner/<id>`.
  Future<void> deleteDeliveryPartner(String deliveryPartnerId) async {
    final url = buildDeliveryPartnerByIdUri(baseUrl, deliveryPartnerId);
    final headers = await _getHeaders();
    final response = _client != null
        ? await _client.delete(url, headers: headers)
        : await http.delete(url, headers: headers);

    if (response.statusCode == 200 ||
        response.statusCode == 202 ||
        response.statusCode == 204) {
      return;
    }
    final jsonResponse = _tryDecodeJsonMap(response.body);
    throw Exception(
      _extractErrorMessage(
        jsonResponse,
        response.statusCode,
        'Failed to delete delivery partner',
      ),
    );
  }
}

