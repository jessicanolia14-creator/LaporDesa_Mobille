import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../config/api_config.dart';

class AuthApiService {
  Future<Map<String, dynamic>> me({required String token}) async {
    final response = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}/auth/me'),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 15));

    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Respons server tidak valid.');
    }
    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Sesi login tidak valid.');
    }
    return data;
  }

  // Login warga melalui backend Node.js.
  Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'no_telepon': phone, 'password': password}),
        )
        .timeout(const Duration(seconds: 15));

    final data = jsonDecode(response.body);

    if (data is! Map<String, dynamic>) {
      throw const FormatException('Respons server tidak valid.');
    }

    if (response.statusCode != 200) {
      throw Exception(data['message'] ?? 'Login gagal.');
    }

    return data;
  }

  // Register warga melalui backend Node.js dan MySQL.
  Future<Map<String, dynamic>> register({
    required String name,
    required String phone,
    required String password,
    required String confirmPassword,
    required String address,
    required String rt,
  }) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/auth/register'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'nama': name,
            'no_telepon': phone,
            'password': password,
            'konfirmasi_password': confirmPassword,
            'alamat': address,
            'rt': rt,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final data = jsonDecode(response.body);

    if (data is! Map<String, dynamic>) {
      throw const FormatException('Respons server tidak valid.');
    }

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(data['message'] ?? 'Registrasi gagal.');
    }

    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'Registrasi gagal.');
    }

    return data;
  }
}
