import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:ruscfit_super_admin/services/config.dart';
import 'package:ruscfit_super_admin/services/storage_service.dart';

class AuthService {
  final String baseUrl = ApiConfig.baseUrl;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/auth/login');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      },
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);

      // Save Token and User Data
      if (data['status'] == true) {
        final accessToken = data['meta']['token']['accessToken'];
        final userData = data['data'];

        await StorageService().saveToken(accessToken);
        await StorageService().saveUserData(userData);
      }

      return data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to login');
    }
  }
}
