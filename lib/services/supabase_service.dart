import 'dart:typed_data';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  // final SupabaseClient _client = Supabase.instance.client;

  // SupabaseClient get client => _client;

  // ==========================================
  // AUTHENTICATION
  // ==========================================

  Future<dynamic> signIn(String email, String password) async {
    // return await _client.auth.signInWithPassword(
    //   email: email,
    //   password: password,
    // );
    return null;
  }

  Future<void> signOut() async {
    // await _client.auth.signOut();
  }

  dynamic get currentSession => null; // _client.auth.currentSession;
  dynamic get currentUser => null; // _client.auth.currentUser;

  Future<String> registerUserCredentials(String email, String password) async {
    return "";
  }

  // ==========================================
  // CATEGORIES
  // ==========================================

  Future<List<Map<String, dynamic>>> getCategories() async {
    return [];
  }

  Future<Map<String, dynamic>> createCategory(Map<String, dynamic> data) async {
    return {};
  }

  Future<Map<String, dynamic>> updateCategory(
    String id,
    Map<String, dynamic> data,
  ) async {
    return {};
  }

  Future<void> deleteCategory(String id) async {}

  // ==========================================
  // CUSTOMERS
  // ==========================================

  Future<List<Map<String, dynamic>>> getCustomers() async {
    return [];
  }

  Future<Map<String, dynamic>> createCustomer(Map<String, dynamic> data) async {
    return {};
  }

  Future<Map<String, dynamic>> updateCustomer(
    String id,
    Map<String, dynamic> data,
  ) async {
    return {};
  }

  Future<void> deleteCustomer(String id) async {}

  // ==========================================
  // TAILORS
  // ==========================================

  Future<List<Map<String, dynamic>>> getTailors() async {
    return [];
  }

  Future<Map<String, dynamic>> createTailor(Map<String, dynamic> data) async {
    return {};
  }

  Future<Map<String, dynamic>> updateTailor(
    String id,
    Map<String, dynamic> data,
  ) async {
    return {};
  }

  Future<void> deleteTailor(String id) async {}

  // ==========================================
  // TAILOR REQUESTS
  // ==========================================

  Future<List<Map<String, dynamic>>> getTailorRequests() async {
    return [];
  }

  Future<Map<String, dynamic>> updateTailorRequestStatus(
    String id,
    String status,
  ) async {
    return {};
  }

  // ==========================================
  // DELIVERY PARTNERS
  // ==========================================

  Future<List<Map<String, dynamic>>> getDeliveryPartners() async {
    return [];
  }

  Future<Map<String, dynamic>> createDeliveryPartner(
    Map<String, dynamic> data,
  ) async {
    return {};
  }

  Future<Map<String, dynamic>> updateDeliveryPartner(
    String id,
    Map<String, dynamic> data,
  ) async {
    return {};
  }

  Future<void> deleteDeliveryPartner(String id) async {}

  // ==========================================
  // PRODUCTS
  // ==========================================

  Future<List<Map<String, dynamic>>> getProducts() async {
    return [];
  }

  Future<Map<String, dynamic>> createProduct(Map<String, dynamic> data) async {
    return {};
  }

  Future<Map<String, dynamic>> updateProduct(
    String id,
    Map<String, dynamic> data,
  ) async {
    return {};
  }

  Future<void> deleteProduct(String id) async {}

  // ==========================================
  // ORDERS
  // ==========================================

  Future<List<Map<String, dynamic>>> getOrders() async {
    return [];
  }

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data) async {
    return {};
  }

  Future<Map<String, dynamic>> updateOrder(
    String id,
    Map<String, dynamic> data,
  ) async {
    return {};
  }

  Future<void> deleteOrder(String id) async {}

  // ==========================================
  // TRANSACTIONS
  // ==========================================

  Future<List<Map<String, dynamic>>> getTransactions() async {
    return [];
  }

  Future<Map<String, dynamic>> createTransaction(
    Map<String, dynamic> data,
  ) async {
    return {};
  }

  // ==========================================
  // LOCATIONS
  // ==========================================

  Future<List<Map<String, dynamic>>> getLocations() async {
    return [];
  }

  Future<Map<String, dynamic>> createLocation(Map<String, dynamic> data) async {
    return {};
  }

  Future<Map<String, dynamic>> updateLocation(
    String id,
    Map<String, dynamic> data,
  ) async {
    return {};
  }

  Future<void> deleteLocation(String id) async {}

  // ==========================================
  // MEASUREMENT TEMPLATES
  // ==========================================

  Future<List<Map<String, dynamic>>> getMeasurementTemplates() async {
    return [];
  }

  Future<Map<String, dynamic>> createMeasurementTemplate(
    Map<String, dynamic> data,
  ) async {
    return {};
  }

  Future<Map<String, dynamic>> updateMeasurementTemplate(
    String id,
    Map<String, dynamic> data,
  ) async {
    return {};
  }

  Future<void> deleteMeasurementTemplate(String id) async {}

  // ==========================================
  // BANNERS (stored in measurement_templates)
  // ==========================================

  Future<List<String>> getBanners() async {
    return [];
  }

  Future<void> updateBanners(List<String> bannerUrls) async {}

  // ==========================================
  // STORAGE
  // ==========================================

  Future<String> uploadProductImage(String path, Uint8List fileBytes) async {
    return "";
  }

  Future<void> adminUpdateUserPassword(
    String userId,
    String newPassword,
  ) async {}
}
