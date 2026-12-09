import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:lapordesa/features/akun/views/akun.dart';
import 'package:lapordesa/features/akun/views/edit_profil_page.dart';
import 'package:lapordesa/features/auth/models/demo_account.dart';
import 'package:lapordesa/features/auth/repositories/mobile_api.dart';
import 'package:lapordesa/features/bantuan/views/bantuan_page.dart';
import 'package:lapordesa/features/home/models/home_report.dart';
import 'package:lapordesa/features/home/viewmodels/home_viewmodel.dart';
import 'package:lapordesa/features/home/views/home_detail_page.dart';
import 'package:lapordesa/features/laporan/models/laporan_lokal.dart';
import 'package:lapordesa/features/laporan/views/buat_laporan.dart';
import 'package:lapordesa/features/laporan/views/detail_bantuan_banjir.dart';
import 'package:lapordesa/features/laporan/views/detail_lampu_jalan.dart';
import 'package:lapordesa/features/laporan/views/detail_riwayat_page.dart';
import 'package:lapordesa/features/laporan/views/detail_saluran_air.dart';
import 'package:lapordesa/features/laporan/views/riwayat_laporan.dart';
import 'package:lapordesa/features/notifikasi/views/notifikasi_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color green = Color(0xFF08935B);
  static const Color darkGreen = Color(0xFF00865B);
  static const Color mint = Color(0xFFD3F7E9);
  static const Color ink = Color(0xFF12192B);
  static const Color muted = Color(0xFF68717B);
  static const Color neutral = Color(0xFF506788);

  static const Color cardGrey = Color(0xFFEDF0F3);
  static const Color cardBorder = Color(0xFFD1D6DD);
  static const Color selectedCard = Color(0xFF62A68D);

  final HomeViewModel _viewModel = HomeViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_refresh);

    // Memuat data warga dari backend.
    _viewModel.loadMobileData();

    // Memuat ulang profil yang tersimpan di backend.
    _restoreSignedInProfile();
  }

  Future<void> _restoreSignedInProfile() async {
    try {
      await MobileApi.restoreProfile();

      if (mounted) {
        setState(() {});
      }
    } catch (_) {
      // Sapaan tetap memakai nama akun lokal jika profil gagal dimuat.
    }
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _viewModel.removeListener(_refresh);
    _viewModel.dispose();
    super.dispose();
  }

  TextStyle _textStyle({
    required double size,
    Color color = ink,
    FontWeight weight = FontWeight.w400,
    double height = 1.3,
  }) {
    return GoogleFonts.poppins(
      fontSize: size,
      color: color,
      fontWeight: weight,
      height: height,
    );
  }

  Widget _fallbackReportImage(IconData icon, double scale) {
    return Container(
      color: mint,
      alignment: Alignment.center,
      child: Icon(icon, size: 30 * scale, color: darkGreen),
    );
  }

  void _selectReport(int index) {
    _viewModel.selectReport(index);
  }

  Future<void> _showAccount() async {
    final int? selectedTab = await Navigator.of(context)
        .push<int>(MaterialPageRoute<int>(builder: (_) => const AkunPage()));

    if (!mounted) return;

    if (selectedTab != null) {
      _viewModel.selectTab(selectedTab);
    }
  }

  Future<void> _showReport(int index) async {
    if (index < 0 || index >= _viewModel.reports.length) return;

    _selectReport(index);
    final HomeReport report = _viewModel.reports[index];

    final Widget detailPage;
    if (report.serverId != null) {
      // Laporan dari backend memakai halaman detail riwayat yang sudah ada.
      detailPage = DetailRiwayatPage(
        laporan: LaporanLokal(
          judul: report.title,
          deskripsi: report.description,
          foto: const [],
          lokasi: report.address ?? '',
          rt: DemoAccount.rt,
          patokan: '',
          dibuatPada: report.createdAt ?? DateTime.now(),
          fotoUrl: report.photoUrl,
          serverId: report.serverId,
          status: report.status,
        ),
      );
    } else {
      // Pertahankan detail lokal untuk kartu contoh yang lama.
      switch (index) {
        case 0:
          detailPage = const ReportDetailPage();
          break;
        case 1:
          detailPage = const DetailLampuJalanPage();
          break;
        case 2:
          detailPage = const DetailSaluranAirPage();
          break;
        case 3:
          detailPage = const DetailBantuanBanjirPage();
          break;
        default:
          detailPage = const ReportDetailPage();
      }
    }

    final int? selectedTab = await Navigator.of(context)
        .push<int>(MaterialPageRoute<int>(builder: (_) => detailPage));

    if (!mounted) return;

    if (selectedTab != null) {
      _viewModel.selectTab(selectedTab);
    }
  }

  Widget _headerAction({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required double scale,
    bool showDot = false,
    bool showProfilePhoto = false,
  }) {
    final photoBytes = EditProfilPage.photoBytes;

    Widget defaultIcon() {
      return Icon(icon, color: darkGreen, size: 28 * scale);
    }

    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 4 * scale,
            vertical: 4 * scale,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  Container(
                    width: 38 * scale,
                    height: 38 * scale,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: mint,
                      shape: BoxShape.circle,
                    ),
                    child: showProfilePhoto && photoBytes != null
                        ? ClipOval(
                            child: Image.memory(
                              photoBytes,
                              width: 38 * scale,
                              height: 38 * scale,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                              filterQuality: FilterQuality.high,
                              errorBuilder: (context, error, stackTrace) {
                                return defaultIcon();
                              },
                            ),
                          )
                        : defaultIcon(),
                  ),
                  if (showDot)
                    Positioned(
                      top: 7 * scale,
                      right: 6 * scale,
                      child: Container(
                        width: 6 * scale,
                        height: 6 * scale,
                        decoration: const BoxDecoration(
                          color: green,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 4 * scale),
              Text(
                label,
                style: _textStyle(size: 12 * scale, color: Colors.black),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(double scale) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20 * scale,
        16 * scale,
        20 * scale,
        12 * scale,
      ),
      child: Row(
        children: [
          _headerAction(
            label: 'Akun',
            icon: Icons.person,
            onTap: _showAccount,
            scale: scale,
            showProfilePhoto: true,
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  width: 42 * scale,
                  height: 42 * scale,
                  fit: BoxFit.contain,
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text.rich(
                      const TextSpan(
                        children: [
                          TextSpan(
                            text: 'Lapor',
                            style: TextStyle(color: ink),
                          ),
                          TextSpan(
                            text: 'Desa',
                            style: TextStyle(color: green),
                          ),
                        ],
                      ),
                      style: _textStyle(
                        size: 28 * scale,
                        weight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          _headerAction(
            label: 'Notifikasi',
            icon: Icons.notifications_none_outlined,
            scale: scale,
            showDot: _viewModel.unreadCount > 0,
            onTap: () async {
              final int? selectedTab = await NotifikasiPage.open(context);

              // Perbarui jumlah notifikasi belum dibaca setelah kembali.
              await _viewModel.loadMobileData();

              if (!mounted) return;

              if (selectedTab != null) {
                _viewModel.selectTab(selectedTab);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status, double scale) {
    final Color background;
    final Color foreground;

    switch (status) {
      case 'Ditangani':
      case 'Ditolak':
        background = const Color(0xFFFFE5E7);
        foreground = const Color(0xFFE94853);
        break;

      case 'Selesai':
        background = const Color(0xFFA5D3C0);
        foreground = const Color(0xFF186D50);
        break;

      default:
        background = const Color(0xFFFFF0D4);
        foreground = const Color(0xFFD98200);
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9 * scale, vertical: 3 * scale),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4 * scale),
      ),
      child: Text(
        status,
        style: _textStyle(
          size: 12 * scale,
          color: foreground,
          weight: FontWeight.w500,
          height: 1.2,
        ),
      ),
    );
  }

  Widget _reportCard(int index, double scale) {
    final HomeReport report = _viewModel.reports[index];
    final bool isSelected = _viewModel.selectedReportIndex == index;

    final Color titleColor = isSelected
        ? const Color(0xFF092F24)
        : Colors.black;
    final Color descriptionColor = isSelected ? const Color(0xFF123D30) : muted;
    final BorderRadius radius = BorderRadius.circular(15 * scale);

    return Padding(
      padding: EdgeInsets.only(bottom: 12 * scale),
      child: Semantics(
        button: true,
        selected: isSelected,
        label: report.title,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: isSelected ? selectedCard : cardGrey,
            borderRadius: radius,
            border: Border.all(color: isSelected ? selectedCard : cardBorder),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                _showReport(index);
              },
              borderRadius: radius,
              child: Padding(
                padding: EdgeInsets.all(10 * scale),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 74 * scale,
                      height: 74 * scale,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6 * scale),
                        border: Border.all(color: const Color(0xFFCDD4D9)),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: report.photoUrl != null
                          ? Image.network(
                              report.photoUrl!,
                              fit: BoxFit.cover,
                              alignment: Alignment.center,
                              errorBuilder: (context, error, stackTrace) {
                                return _fallbackReportImage(
                                  report.fallbackIcon,
                                  scale,
                                );
                              },
                            )
                          : Image.asset(
                              report.image,
                              fit: BoxFit.cover,
                              alignment: Alignment.center,
                              errorBuilder: (context, error, stackTrace) {
                                return _fallbackReportImage(
                                  report.fallbackIcon,
                                  scale,
                                );
                              },
                            ),
                    ),
                    SizedBox(width: 9 * scale),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            report.title,
                            style: _textStyle(
                              size: 15 * scale,
                              color: titleColor,
                              weight: FontWeight.w600,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 5 * scale),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  report.description,
                                  style: _textStyle(
                                    size: 11.5 * scale,
                                    color: descriptionColor,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                              SizedBox(width: 6 * scale),
                              _statusBadge(report.status, scale),
                              SizedBox(width: 2 * scale),
                              SizedBox(
                                width: 23 * scale,
                                child: IconButton(
                                  tooltip: 'Lihat detail laporan',
                                  onPressed: () => _showReport(index),
                                  padding: EdgeInsets.zero,
                                  constraints: BoxConstraints(
                                    minWidth: 23 * scale,
                                    minHeight: 48,
                                  ),
                                  icon: Icon(
                                    Icons.chevron_right,
                                    color: titleColor,
                                    size: 25 * scale,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHome(double scale) {
    final String name = DemoAccount.name.trim();
    final String displayName = name.isEmpty ? 'Warga' : name;

    return ListView(
      key: const PageStorageKey<String>('home-scroll'),
      padding: EdgeInsets.zero,
      children: [
        _buildHeader(scale),
        Image.asset(
          'assets/images/village.png',
          width: double.infinity,
          fit: BoxFit.contain,
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            20 * scale,
            22 * scale,
            20 * scale,
            16 * scale,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, $displayName',
                style: _textStyle(
                  size: 29 * scale,
                  weight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              SizedBox(height: 8 * scale),
              Text(
                'Ada masalah di lingkunganmu?\n'
                'Yuk, buat laporan sekarang!',
                style: _textStyle(
                  size: 15 * scale,
                  color: Colors.black,
                  height: 1.35,
                ),
              ),
              SizedBox(height: 20 * scale),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Laporan Terbaru',
                      style: _textStyle(
                        size: 18 * scale,
                        color: Colors.black,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      _viewModel.selectTab(2);
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: ink,
                      padding: EdgeInsets.symmetric(
                        horizontal: 2 * scale,
                        vertical: 8 * scale,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Lihat Semua  ›',
                      style: _textStyle(size: 13 * scale, color: Colors.black),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14 * scale),
              ...List.generate(
                _viewModel.reports.length,
                (index) => _reportCard(index, scale),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHistory(double scale) {
    return RiwayatLaporanPage(
      showBottomNavigation: false,
      onBack: () {
        _viewModel.selectTab(0);
      },
      onNavigationChanged: (index) {
        _viewModel.selectTab(index);
      },
    );
  }

  Widget _buildSelectedPage(double scale) {
    switch (_viewModel.selectedIndex) {
      case 1:
        return CreateReportPage(
          showBottomNavigation: false,
          onBack: () {
            _viewModel.selectTab(0);
          },
          onNavigationChanged: (index) {
            _viewModel.selectTab(index);
          },
        );

      case 2:
        return _buildHistory(scale);

      case 3:
        return BantuanPage(
          showBottomNavigation: false,
          onBack: () {
            _viewModel.selectTab(0);
          },
          onNavigationChanged: (index) {
            _viewModel.selectTab(index);
          },
        );

      default:
        return _buildHome(scale);
    }
  }

  Widget _navigationItem({
    required int index,
    required String label,
    required IconData icon,
    required IconData selectedIcon,
    required double scale,
  }) {
    final bool isSelected = _viewModel.selectedIndex == index;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: InkWell(
          onTap: () {
            _viewModel.selectTab(index);
          },
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8 * scale),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isSelected ? selectedIcon : icon,
                  size: 34 * scale,
                  color: isSelected ? darkGreen : neutral,
                ),
                SizedBox(height: 4 * scale),
                Text(
                  label,
                  style: _textStyle(
                    size: 13 * scale,
                    color: isSelected ? darkGreen : Colors.black,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation(double scale) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _navigationItem(
              index: 0,
              label: 'Beranda',
              icon: Icons.home_outlined,
              selectedIcon: Icons.home_rounded,
              scale: scale,
            ),
            _navigationItem(
              index: 1,
              label: 'Lapor',
              icon: Icons.description_outlined,
              selectedIcon: Icons.description,
              scale: scale,
            ),
            _navigationItem(
              index: 2,
              label: 'Riwayat',
              icon: Icons.access_time,
              selectedIcon: Icons.access_time_filled,
              scale: scale,
            ),
            _navigationItem(
              index: 3,
              label: 'Bantuan',
              icon: Icons.headset_mic_outlined,
              selectedIcon: Icons.headset_mic_outlined,
              scale: scale,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double contentWidth = screenWidth > 480 ? 480.0 : screenWidth;
    final double scale = contentWidth / 390.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: SizedBox(
            width: contentWidth,
            child: _buildSelectedPage(scale),
          ),
        ),
      ),
      bottomNavigationBar: Center(
        heightFactor: 1,
        child: SizedBox(
          width: contentWidth,
          child: _buildBottomNavigation(scale),
        ),
      ),
    );
  }
}
