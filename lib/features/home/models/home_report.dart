import 'package:flutter/material.dart';

/// Data laporan ringkas yang ditampilkan pada kartu Beranda.
class HomeReport {
  const HomeReport({
    required this.title,
    required this.description,
    required this.status,
    required this.image,
    required this.fallbackIcon,
    this.serverId,
    this.photoUrl,
    this.address,
    this.createdAt,
  });

  final String title;
  final String description;
  final String status;

  /// Path aset lokal untuk laporan contoh.
  final String image;

  final IconData fallbackIcon;
  final int? serverId;
  final String? photoUrl;
  final String? address;
  final DateTime? createdAt;

  factory HomeReport.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final rawDate = json['created_at'];
    final rawPhoto = json['foto'];

    return HomeReport(
      title: json['judul'] is String ? json['judul'] as String : '',
      description: json['deskripsi'] is String
          ? json['deskripsi'] as String
          : '',
      status: json['status'] is String ? json['status'] as String : 'Menunggu',
      image: '',
      fallbackIcon: Icons.description_outlined,
      serverId: rawId is num
          ? rawId.toInt()
          : int.tryParse(rawId?.toString() ?? ''),
      photoUrl: rawPhoto is String && rawPhoto.isNotEmpty ? rawPhoto : null,
      address: json['alamat_lokasi'] is String
          ? json['alamat_lokasi'] as String
          : null,
      createdAt: rawDate is String ? DateTime.tryParse(rawDate) : null,
    );
  }
}
