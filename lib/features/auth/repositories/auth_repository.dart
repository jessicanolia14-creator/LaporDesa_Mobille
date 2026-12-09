import '../models/demo_account.dart';
import 'mobile_api.dart';

/// Adapter untuk autentikasi akun demo dan akun backend mobile.
class AuthRepository {
  /// Autentikasi lokal untuk akun demo yang sudah dipakai aplikasi.
  bool authenticate(String phone, String password) {
    return DemoAccount.authenticate(phone, password);
  }

  /// Login ke backend mobile dan menyimpan token warga.
  Future<void> authenticateMobile(String phone, String password) {
    return MobileApi.login(phone, password);
  }

  /// Registrasi lokal untuk akun demo.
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

  /// Registrasi akun warga melalui backend mobile.
  Future<void> registerMobile({
    required String name,
    required String phone,
    required String password,
    required String address,
    required String rt,
  }) {
    return MobileApi.register(
      name: name,
      phone: phone,
      password: password,
      address: address,
      rt: rt,
    );
  }

  /// Menghapus akun demo yang sedang tersimpan.
  void deleteAccount() {
    DemoAccount.deleteAccount();
  }
}
