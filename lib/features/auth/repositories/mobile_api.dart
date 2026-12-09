import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

import '../../akun/repositories/akun_repository.dart';
import '../models/demo_account.dart';

class MobileApiException implements Exception {
  const MobileApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class MobileApi {
  MobileApi._();

  // Android emulator default.
  // Bisa diganti saat menjalankan aplikasi dengan:
  // --dart-define=LAPORDESA_API_BASE_URL=http://<host>:5000/api
  static const String _baseUrl = String.fromEnvironment(
    'LAPORDESA_API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5000/api',
  );

  static const String _tokenKey = 'lapordesa_mobile_token';
  static const String _nameKey = 'lapordesa_mobile_name';
  static const String _phoneKey = 'lapordesa_mobile_phone';
  static const String _addressKey = 'lapordesa_mobile_address';
  static const String _rtKey = 'lapordesa_mobile_rt';
  static const String _photoUrlKey = 'lapordesa_mobile_photo_url';

  static Future<void> login(String phone, String password) async {
    final response = await _request(
      '/mobile/auth/login',
      method: 'POST',
      body: {'no_telepon': phone, 'password': password},
    );

    final data = response['data'];
    final token = data is Map ? data['token'] : null;

    if (token is! String || token.isEmpty) {
      throw const MobileApiException('Server tidak mengirim token login.');
    }

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_tokenKey, token);

    if (data is Map) {
      _applyProfile(
        name: data['nama'],
        phone: data['no_telepon'],
        address: data['alamat'],
        rt: data['rt'],
      );

      final name = data['nama'];
      final userPhone = data['no_telepon'];
      final address = data['alamat'];
      final rt = data['rt'];
      final photoUrl = data['foto_profil'];

      if (name is String) {
        await preferences.setString(_nameKey, name);
      }
      if (userPhone is String) {
        await preferences.setString(_phoneKey, userPhone);
      }
      if (address is String) {
        await preferences.setString(_addressKey, address);
      }
      if (rt is String) {
        await preferences.setString(_rtKey, rt);
      }
      if (photoUrl is String && photoUrl.isNotEmpty) {
        await preferences.setString(_photoUrlKey, photoUrl);
      }
    }
  }

  static Future<void> restoreProfile() async {
    final preferences = await SharedPreferences.getInstance();

    try {
      final response = await _request(
        '/mobile/auth/profile',
        method: 'GET',
        authenticated: true,
      );

      final data = response['data'];
      if (data is Map) {
        _applyProfile(
          name: data['nama'],
          phone: data['no_telepon'],
          address: data['alamat'],
          rt: data['rt'],
        );

        await _storeProfile(preferences, data);

        final photoUrl = data['foto_profil'];
        if (photoUrl is String && photoUrl.isNotEmpty) {
          await preferences.setString(_photoUrlKey, photoUrl);
          AkunRepository.instance.photoBytes = await _downloadImage(photoUrl);
        } else {
          await preferences.remove(_photoUrlKey);
          AkunRepository.instance.photoBytes = null;
        }
      }
    } on MobileApiException {
      // Gunakan profil tersimpan jika server belum dapat dihubungi.
      _applyProfile(
        name: preferences.getString(_nameKey),
        phone: preferences.getString(_phoneKey),
        address: preferences.getString(_addressKey),
        rt: preferences.getString(_rtKey),
      );
    }
  }

  static Future<void> _storeProfile(
    SharedPreferences preferences,
    Map data,
  ) async {
    final name = data['nama'];
    final phone = data['no_telepon'];
    final address = data['alamat'];
    final rt = data['rt'];

    if (name is String) {
      await preferences.setString(_nameKey, name);
    }
    if (phone is String) {
      await preferences.setString(_phoneKey, phone);
    }
    if (address is String) {
      await preferences.setString(_addressKey, address);
    }
    if (rt is String) {
      await preferences.setString(_rtKey, rt);
    }
  }

  static void _applyProfile({
    Object? name,
    Object? phone,
    Object? address,
    Object? rt,
  }) {
    if (name is String && name.trim().isNotEmpty) {
      DemoAccount.name = name.trim();
    }
    if (phone is String && phone.trim().isNotEmpty) {
      DemoAccount.phone = phone.trim();
    }
    if (address is String && address.trim().isNotEmpty) {
      DemoAccount.address = address.trim();
    }
    if (rt is String && rt.trim().isNotEmpty) {
      DemoAccount.rt = rt.trim();
    }
  }

  static Future<void> register({
    required String name,
    required String phone,
    required String password,
    required String address,
    required String rt,
  }) async {
    await _request(
      '/mobile/auth/register',
      method: 'POST',
      body: {
        'nama': name,
        'no_telepon': phone,
        'password': password,
        'konfirmasi_password': password,
        'alamat': address,
        'rt': rt,
      },
    );
  }

  /// Mengambil data beranda warga yang sedang login.
  static Future<Map<String, dynamic>> fetchMobileHome() async {
    final response = await _request(
      '/mobile/beranda',
      method: 'GET',
      authenticated: true,
    );

    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const MobileApiException('Format data beranda tidak valid.');
    }

    return data;
  }

  /// Mengambil daftar notifikasi dan jumlah yang belum dibaca.
  static Future<Map<String, dynamic>> fetchMobileNotifications() async {
    final response = await _request(
      '/mobile/notifikasi',
      method: 'GET',
      authenticated: true,
    );

    if (response['data'] is! List) {
      throw const MobileApiException(
        'Format daftar notifikasi dari server tidak valid.',
      );
    }

    return response;
  }

  /// Menandai satu notifikasi sebagai sudah dibaca.
  static Future<void> markNotificationAsRead(int notificationId) async {
    await _request(
      '/mobile/notifikasi/$notificationId/read',
      method: 'PATCH',
      authenticated: true,
    );
  }

  /// Menandai semua notifikasi sebagai sudah dibaca.
  static Future<void> markAllNotificationsAsRead() async {
    await _request(
      '/mobile/notifikasi/read-all',
      method: 'PATCH',
      authenticated: true,
    );
  }

  static Future<Map<String, dynamic>> fetchMobileHelp() async {
    final response = await _request('/mobile/bantuan', method: 'GET');

    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const MobileApiException(
        'Format data bantuan dari server tidak valid.',
      );
    }

    return data;
  }

  static Future<String> uploadReportPhoto(Uint8List bytes) async {
    if (bytes.isEmpty || bytes.length > 5 * 1024 * 1024) {
      throw const MobileApiException('Ukuran foto maksimal 5 MB.');
    }

    final mimeType = _imageMimeType(bytes);
    final dataUrl = 'data:$mimeType;base64,${base64Encode(bytes)}';

    final response = await _request(
      '/mobile/laporan/upload-foto',
      method: 'POST',
      body: {'foto': dataUrl},
      authenticated: true,
    );

    final data = response['data'];
    final url = data is Map ? data['url'] : null;

    if (url is! String || url.isEmpty) {
      throw const MobileApiException('Server tidak mengirim URL foto.');
    }

    return url;
  }

  static Future<void> createReport({
    required String title,
    required String description,
    required String address,
    required String photoUrl,
    double? latitude,
    double? longitude,
  }) async {
    await _request(
      '/mobile/laporan',
      method: 'POST',
      body: {
        'judul': title,
        'deskripsi': description,
        'alamat_lokasi': address,
        'foto': photoUrl,
        if (latitude != null && longitude != null) 'latitude': latitude,
        if (latitude != null && longitude != null) 'longitude': longitude,
      },
      authenticated: true,
    );
  }

  static Future<List<Map<String, dynamic>>> fetchReportHistory({
    int limit = 50,
  }) async {
    final reports = <Map<String, dynamic>>[];
    var page = 1;
    var totalPages = 1;

    do {
      final response = await _request(
        '/mobile/laporan/riwayat?page=$page&limit=$limit',
        method: 'GET',
        authenticated: true,
      );

      final data = response['data'];
      final pagination = response['pagination'];

      if (data is! List || pagination is! Map) {
        throw const MobileApiException(
          'Format riwayat dari server tidak valid.',
        );
      }

      for (final report in data) {
        if (report is Map<String, dynamic>) {
          reports.add(report);
        }
      }

      final value = pagination['totalPages'];
      totalPages = value is num ? value.toInt() : page;
      page++;
    } while (page <= totalPages);

    return reports;
  }

  static Future<void> updateProfilePhoto(Uint8List bytes) async {
    if (bytes.isEmpty || bytes.length > 5 * 1024 * 1024) {
      throw const MobileApiException('Ukuran foto maksimal 5 MB.');
    }

    final mimeType = _imageMimeType(bytes);
    final response = await _request(
      '/mobile/auth/profile/photo',
      method: 'POST',
      body: {'foto': 'data:$mimeType;base64,${base64Encode(bytes)}'},
      authenticated: true,
    );

    final data = response['data'];
    final photoUrl = data is Map ? data['foto_profil'] : null;

    if (photoUrl is! String || photoUrl.isEmpty) {
      throw const MobileApiException('Server tidak mengirim URL foto profil.');
    }

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_photoUrlKey, photoUrl);
  }

  static Future<Uint8List> _downloadImage(String url) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20);

    try {
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close().timeout(
        const Duration(seconds: 60),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw const MobileApiException('Foto profil tidak bisa dimuat.');
      }

      final bytes = await response.fold<List<int>>(<int>[], (all, chunk) {
        all.addAll(chunk);
        return all;
      });

      return Uint8List.fromList(bytes);
    } on MobileApiException {
      rethrow;
    } on SocketException {
      throw const MobileApiException('Foto profil tidak bisa dimuat.');
    } on HttpException {
      throw const MobileApiException('Foto profil tidak bisa dimuat.');
    } finally {
      client.close(force: true);
    }
  }

  static String _imageMimeType(Uint8List bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xff &&
        bytes[1] == 0xd8 &&
        bytes[2] == 0xff) {
      return 'image/jpeg';
    }

    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4e &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0d &&
        bytes[5] == 0x0a &&
        bytes[6] == 0x1a &&
        bytes[7] == 0x0a) {
      return 'image/png';
    }

    if (bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      return 'image/webp';
    }

    throw const MobileApiException('Format foto harus JPG, PNG, atau WebP.');
  }

  static Future<Map<String, dynamic>> _request(
    String path, {
    required String method,
    Map<String, Object?>? body,
    bool authenticated = false,
  }) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20);

    try {
      final request = await client.openUrl(method, Uri.parse('$_baseUrl$path'));

      request.headers.contentType = ContentType.json;

      if (authenticated) {
        final preferences = await SharedPreferences.getInstance();
        final token = preferences.getString(_tokenKey);

        if (token == null || token.isEmpty) {
          throw const MobileApiException(
            'Silakan login kembali untuk melanjutkan.',
          );
        }

        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }

      if (body != null) {
        request.write(jsonEncode(body));
      }

      final response = await request.close().timeout(
        const Duration(seconds: 60),
      );
      final responseText = await utf8.decoder.bind(response).join();
      final decoded = responseText.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(responseText);

      if (decoded is! Map<String, dynamic>) {
        throw const MobileApiException('Format respons server tidak valid.');
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded['success'] != true) {
        final message = decoded['message'];
        throw MobileApiException(
          message is String ? message : 'Permintaan ke server gagal.',
        );
      }

      return decoded;
    } on MobileApiException {
      rethrow;
    } on SocketException {
      throw const MobileApiException(
        'Server belum bisa dihubungi. Periksa koneksi dan alamat server.',
      );
    } on HttpException {
      throw const MobileApiException(
        'Koneksi ke server terputus. Silakan coba lagi.',
      );
    } on FormatException {
      throw const MobileApiException(
        'Server mengirim respons yang tidak bisa dibaca.',
      );
    } catch (_) {
      throw const MobileApiException('Permintaan gagal. Silakan coba lagi.');
    } finally {
      client.close(force: true);
    }
  }
}
