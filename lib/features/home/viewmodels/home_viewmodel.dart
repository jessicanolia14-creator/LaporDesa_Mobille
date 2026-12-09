import 'package:flutter/foundation.dart';
import 'package:lapordesa/features/auth/repositories/mobile_api.dart';

import '../models/home_report.dart';
import '../repositories/home_repository.dart';

/// State navigasi dan data laporan pada Beranda.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({HomeRepository? repository})
    : _repository = repository ?? HomeRepository(),
      _reports = HomeRepository.reports;

  final HomeRepository _repository;

  int _selectedIndex = 0;
  int? _selectedReportIndex;
  List<HomeReport> _reports;
  Map<String, dynamic> _ringkasan = {};
  int _unreadCount = 0;

  int get selectedIndex => _selectedIndex;
  int? get selectedReportIndex => _selectedReportIndex;
  List<HomeReport> get reports => List<HomeReport>.unmodifiable(_reports);
  Map<String, dynamic> get ringkasan =>
      Map<String, dynamic>.unmodifiable(_ringkasan);
  int get unreadCount => _unreadCount;

  Future<void> loadMobileData() async {
    try {
      final data = await _repository.fetchHomeData();

      final rows = data['laporan_terbaru'];
      if (rows is List) {
        _reports = rows
            .whereType<Map>()
            .map((row) => HomeReport.fromJson(Map<String, dynamic>.from(row)))
            .toList();
      }

      final summary = data['ringkasan'];
      if (summary is Map) {
        _ringkasan = Map<String, dynamic>.from(summary);
      }

      notifyListeners();
    } on MobileApiException {
      // Pertahankan laporan contoh jika server belum bisa dimuat.
    }

    try {
      final response = await MobileApi.fetchMobileNotifications();
      final count = response['unreadCount'];

      if (count is num) {
        _unreadCount = count.toInt();
      }

      notifyListeners();
    } on MobileApiException {
      // Beranda tetap bisa digunakan jika notifikasi gagal dimuat.
    }
  }

  void selectTab(int index) {
    if (index < 0 || index > 3 || index == _selectedIndex) return;

    _selectedIndex = index;
    notifyListeners();
  }

  void selectReport(int index) {
    if (index < 0 || index >= reports.length || index == _selectedReportIndex) {
      return;
    }

    _selectedReportIndex = index;
    notifyListeners();
  }
}
