import 'package:flutter_test/flutter_test.dart';
import 'package:lapordesa/features/laporan/utils/koordinat_lokasi.dart';

void main() {
  group('parseKoordinatLokasi', () {
    test('membaca pasangan latitude dan longitude', () {
      final point = parseKoordinatLokasi('-6.2088, 106.8456');

      expect(point?.latitude, -6.2088);
      expect(point?.longitude, 106.8456);
    });

    test('membaca koordinat dari URL Google Maps', () {
      final point = parseKoordinatLokasi(
        'https://www.google.com/maps/@-6.2088,106.8456,15z',
      );

      expect(point?.latitude, -6.2088);
      expect(point?.longitude, 106.8456);
    });

    test('membaca koordinat dari parameter q', () {
      final point = parseKoordinatLokasi(
        'https://www.google.com/maps?q=-6.2088%2C106.8456',
      );

      expect(point?.latitude, -6.2088);
      expect(point?.longitude, 106.8456);
    });

    test('menolak alamat biasa dan koordinat di luar rentang', () {
      expect(parseKoordinatLokasi('Jalan Melati nomor 12'), isNull);
      expect(parseKoordinatLokasi('91, 106.8'), isNull);
      expect(parseKoordinatLokasi('-6.2, 181'), isNull);
    });
  });
}
