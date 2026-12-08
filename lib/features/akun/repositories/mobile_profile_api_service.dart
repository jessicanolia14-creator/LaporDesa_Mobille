import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../config/api_config.dart';
import '../../auth/repositories/auth_token_storage.dart';

/// Mobile profile API exposed by the backend at PUT /auth/profile.
class MobileProfileApiService {
  MobileProfileApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  final AuthTokenStorage _tokenStorage = AuthTokenStorage();

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String address,
    required String rt,
  }) async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Sesi login berakhir. Silakan login kembali.');
    }

    final response = await _client
        .put(
          Uri.parse('${ApiConfig.baseUrl}/auth/profile'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'nama': name.trim(),
            'no_telepon': phone.trim(),
            'alamat': address.trim(),
            'rt': rt,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const FormatException('Respons server tidak valid.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Respons server tidak valid.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300 ||
        decoded['success'] != true) {
      throw Exception(decoded['message'] ?? 'Gagal memperbarui profil.');
    }
  }
}
