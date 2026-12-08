import '../models/demo_account.dart';
import 'auth_api_service.dart';
import 'auth_token_storage.dart';

class AuthRepository {
  final AuthApiService _apiService = AuthApiService();
  final AuthTokenStorage _tokenStorage = AuthTokenStorage();

  // Login menggunakan backend Node.js dan MySQL.
  Future<Map<String, dynamic>> loginWithApi(
    String phone,
    String password,
  ) async {
    final response = await _apiService.login(phone: phone, password: password);

    if (response['success'] != true) {
      throw Exception('Login tidak berhasil.');
    }

    final responseData = response['data'];

    if (responseData is! Map<String, dynamic>) {
      throw const FormatException('Data login tidak valid.');
    }

    final token = responseData['token'];

    if (token is! String || token.isEmpty) {
      throw const FormatException('Token login tidak ditemukan.');
    }

    // Simpan token JWT setelah login berhasil.
    await _tokenStorage.saveToken(token);

    // Perbarui data akun untuk kompatibilitas tampilan.
    final nama = responseData['nama'];
    final noTelepon = responseData['no_telepon'];
    final alamat = responseData['alamat'];
    final rt = responseData['rt'];

    if (nama is String && nama.trim().isNotEmpty) {
      DemoAccount.name = nama.trim();
    }

    if (noTelepon is String && noTelepon.trim().isNotEmpty) {
      DemoAccount.phone = noTelepon.trim();
    }

    DemoAccount.address = alamat is String ? alamat.trim() : '';
    DemoAccount.rt = rt is String ? rt.trim() : '';

    await _tokenStorage.saveProfile({
      'nama': DemoAccount.name,
      'no_telepon': DemoAccount.phone,
      'alamat': DemoAccount.address,
      'rt': DemoAccount.rt,
    });

    return response;
  }

  /// Memulihkan sesi hanya jika token masih diterima backend.
  Future<bool> restoreSession() async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) return false;

    try {
      final response = await _apiService.me(token: token);
      final data = response['data'];
      final profile = await _tokenStorage.getProfile();
      if (data is! Map<String, dynamic> ||
          data['role'] != 'warga' ||
          profile == null) {
        return false;
      }

      final nama = profile['nama'];
      final phone = profile['no_telepon'];
      final address = profile['alamat'];
      final rt = profile['rt'];
      if (nama is! String || phone is! String) return false;

      DemoAccount.name = nama;
      DemoAccount.phone = phone;
      DemoAccount.address = address is String ? address : '';
      DemoAccount.rt = rt is String ? rt : '';
      return true;
    } catch (_) {
      return false;
    }
  }

  // Login demo tetap tersedia untuk kompatibilitas.
  bool authenticate(String phone, String password) {
    return DemoAccount.authenticate(phone, password);
  }

  // Registrasi demo sementara.
  void register({
    required String name,
    required String phone,
    required String password,
    required String address,
    required String rt,
  }) {
    DemoAccount.register(
      name: name,
      phone: phone,
      password: password,
      address: address,
      rt: rt,
    );
  }

  // Registrasi akun warga melalui backend Node.js dan MySQL.

  Future<Map<String, dynamic>> registerWithApi({
    required String name,
    required String phone,
    required String password,
    required String confirmPassword,
    required String address,
    required String rt,
  }) async {
    return await _apiService.register(
      name: name,
      phone: phone,
      password: password,
      confirmPassword: confirmPassword,
      address: address,
      rt: rt,
    );
  }

  // Mempertahankan fungsi milik frontend baru.
  void deleteAccount() {
    DemoAccount.deleteAccount();
  }
}
