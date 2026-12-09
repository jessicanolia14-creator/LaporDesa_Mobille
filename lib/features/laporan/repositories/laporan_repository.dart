import 'package:flutter/foundation.dart';

import '../models/laporan_lokal.dart';
import '../../auth/repositories/mobile_api.dart';

/// Akses penyimpanan laporan lokal yang sudah dipakai aplikasi.
class LaporanRepository {
  LaporanRepository({
    Future<List<Map<String, dynamic>>> Function()? fetchRiwayat,
  }) : _fetchRiwayat = fetchRiwayat ?? MobileApi.fetchReportHistory;

  final Future<List<Map<String, dynamic>>> Function() _fetchRiwayat;

  ValueListenable<int> get perubahan => LaporanLokal.perubahan;

  Future<void> muat() => LaporanLokal.muat();

  Future<List<LaporanLokal>> muatRiwayatServer() async {
    final rows = await _fetchRiwayat();
    return rows.map((row) {
      final createdAt = DateTime.tryParse('${row['created_at'] ?? ''}') ?? DateTime.now();
      final photo = row['foto'];
      final id = row['id'];
      final latitude = row['latitude'];
      final longitude = row['longitude'];
      final address = row['alamat_lokasi'] is String
          ? row['alamat_lokasi'] as String
          : '';
      final addressParts = address.split(', ');
      final rtIndex = addressParts.indexWhere(
        (part) => RegExp(r'^RT\s*0?[12]$', caseSensitive: false).hasMatch(part),
      );
      final rt = rtIndex >= 0 ? addressParts[rtIndex] : '';
      final location = rtIndex > 0
          ? addressParts.take(rtIndex).join(', ')
          : address;
      final landmark = rtIndex >= 0 && rtIndex + 1 < addressParts.length
          ? addressParts.skip(rtIndex + 1).join(', ')
          : '';
      return LaporanLokal(
        judul: row['judul'] is String ? row['judul'] as String : 'Laporan',
        deskripsi: row['deskripsi'] is String ? row['deskripsi'] as String : '',
        foto: const [],
        lokasi: location,
        rt: rt,
        patokan: landmark,
        dibuatPada: createdAt,
        latitude: latitude is num ? latitude.toDouble() : null,
        longitude: longitude is num ? longitude.toDouble() : null,
        fotoUrl: photo is String && photo.isNotEmpty ? photo : null,
        serverId: id is num ? id.toInt() : null,
        status: row['status'] is String ? row['status'] as String : 'Menunggu',
      );
    }).toList();
  }

  List<LaporanLokal> get daftar =>
      List<LaporanLokal>.unmodifiable(LaporanLokal.daftar);

  Future<void> simpan(LaporanLokal laporan) async {
    if (laporan.foto.length != 1) {
      throw const MobileApiException('Foto wajib ada. Lampirkan tepat satu foto.');
    }

    final List<String> alamatParts = [
      laporan.lokasi.trim(),
      laporan.rt.trim(),
      if (laporan.patokan.trim().isNotEmpty) laporan.patokan.trim(),
    ];
    final String photoUrl = await MobileApi.uploadReportPhoto(laporan.foto.single);
    await MobileApi.createReport(
      title: laporan.judul,
      description: laporan.deskripsi,
      address: alamatParts.join(', '),
      photoUrl: photoUrl,
      latitude: laporan.latitude,
      longitude: laporan.longitude,
    );

    // Simpan salinan lokal supaya halaman riwayat yang sudah ada tetap bekerja.
    await LaporanLokal.tambah(
      LaporanLokal(
        judul: laporan.judul,
        deskripsi: laporan.deskripsi,
        foto: laporan.foto,
        lokasi: laporan.lokasi,
        rt: laporan.rt,
        patokan: laporan.patokan,
        dibuatPada: laporan.dibuatPada,
        latitude: laporan.latitude,
        longitude: laporan.longitude,
        status: 'Menunggu',
      ),
    );
  }
}
