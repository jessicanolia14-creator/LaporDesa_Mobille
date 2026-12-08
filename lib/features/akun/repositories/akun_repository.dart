import 'dart:typed_data';

import 'package:lapordesa/features/auth/models/demo_account.dart';
import 'package:lapordesa/features/auth/repositories/auth_token_storage.dart';
import 'package:lapordesa/features/akun/models/akun_model.dart';
import 'mobile_profile_api_service.dart';

/// Penyimpanan sementara. Data mengikuti DemoAccount, belum persisten.
class AkunRepository {
  AkunRepository._();

  static final AkunRepository instance = AkunRepository._();

  final MobileProfileApiService _profileApi = MobileProfileApiService();
  final AuthTokenStorage _tokenStorage = AuthTokenStorage();

  Uint8List? photoBytes;

  AkunModel get profile => AkunModel(
    name: DemoAccount.name,
    phone: DemoAccount.phone,
    address: DemoAccount.address,
    rt: DemoAccount.rt,
    photoBytes: photoBytes,
  );

  void updateAddress(String address) {
    DemoAccount.address = address;
  }

  Future<void> saveProfile({
    required String name,
    required String phone,
    required String address,
    required String rt,
    Uint8List? photoBytes,
  }) async {
    await _profileApi.updateProfile(
      name: name,
      phone: phone,
      address: address,
      rt: rt,
    );
    DemoAccount.name = name.trim();
    DemoAccount.phone = phone.trim();
    DemoAccount.address = address.trim();
    DemoAccount.rt = rt;
    this.photoBytes = photoBytes;
    await _tokenStorage.saveProfile({
      'nama': DemoAccount.name,
      'no_telepon': DemoAccount.phone,
      'alamat': DemoAccount.address,
      'rt': DemoAccount.rt,
    });
  }

  bool matchesPassword(String password) {
    return DemoAccount.password == password;
  }

  void changePassword(String password) {
    DemoAccount.password = password;
  }

  // Hapus data akun dan foto profil.
  void deleteAccount() {
    DemoAccount.deleteAccount();
    photoBytes = null;
  }
}
