import 'package:flutter_test/flutter_test.dart';
import 'package:lapordesa/features/laporan/repositories/laporan_repository.dart';

void main() {
  group('LaporanRepository.muatRiwayatServer', () {
    test('memetakan item riwayat backend ke model laporan mobile', () async {
      final repository = LaporanRepository(
        fetchRiwayat: () async => [
          {
            'id': 42,
            'judul': 'Jalan berlubang',
            'deskripsi': 'Lubang besar di depan balai desa',
            'alamat_lokasi': 'Jl. Melati, RT 02, dekat pos ronda',
            'latitude': -6.2088,
            'longitude': 106.8456,
            'foto': 'https://res.cloudinary.com/demo/laporan.jpg',
            'status': 'Menunggu',
            'created_at': '2026-12-09T01:30:00.000Z',
          },
        ],
      );

      final reports = await repository.muatRiwayatServer();

      expect(reports, hasLength(1));
      final report = reports.single;
      expect(report.serverId, 42);
      expect(report.judul, 'Jalan berlubang');
      expect(report.deskripsi, 'Lubang besar di depan balai desa');
      expect(report.lokasi, 'Jl. Melati');
      expect(report.rt, 'RT 02');
      expect(report.patokan, 'dekat pos ronda');
      expect(report.latitude, -6.2088);
      expect(report.longitude, 106.8456);
      expect(report.fotoUrl, 'https://res.cloudinary.com/demo/laporan.jpg');
      expect(report.status, 'Menunggu');
      expect(report.dibuatPada, DateTime.parse('2026-12-09T01:30:00.000Z'));
    });

    test('mengembalikan daftar kosong bila backend tidak memiliki laporan', () async {
      final repository = LaporanRepository(fetchRiwayat: () async => []);

      expect(await repository.muatRiwayatServer(), isEmpty);
    });
  });
}
