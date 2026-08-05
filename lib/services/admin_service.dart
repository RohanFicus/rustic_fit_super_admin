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
import 'package:ruscfit_super_admin/services/storage_service.dart';

class AdminService {
  static const String baseUrl =
      'https://gwen-postmycotic-overtrustfully.ngrok-free.dev/api/v1';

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

  // ==========================================
  // PRODUCTS
  // ==========================================

  Future<List<Product>> getProducts() async {
    final url = Uri.parse('$baseUrl/admin/products');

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
}
