class KoordinatLokasi {
  const KoordinatLokasi({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

KoordinatLokasi? parseKoordinatLokasi(String value) {
  KoordinatLokasi? parsePair(String pair) {
    final match = RegExp(
      r'^\s*(-?\d{1,2}(?:\.\d+)?)\s*,\s*(-?\d{1,3}(?:\.\d+)?)\s*$',
    ).firstMatch(pair);
    if (match == null) return null;

    final latitude = double.tryParse(match.group(1)!);
    final longitude = double.tryParse(match.group(2)!);
    if (latitude == null || longitude == null ||
        latitude < -90 || latitude > 90 ||
        longitude < -180 || longitude > 180) {
      return null;
    }
    return KoordinatLokasi(latitude: latitude, longitude: longitude);
  }

  final uri = Uri.tryParse(value.trim());
  if (uri != null && uri.hasScheme) {
    final atCoordinates = RegExp(
      r'@(-?\d{1,2}(?:\.\d+)?),\s*(-?\d{1,3}(?:\.\d+)?)',
    ).firstMatch(value);
    if (atCoordinates != null) {
      final point = parsePair(
        '${atCoordinates.group(1)},${atCoordinates.group(2)}',
      );
      if (point != null) return point;
    }

    for (final key in ['q', 'query', 'll', 'center']) {
      final point = parsePair(uri.queryParameters[key] ?? '');
      if (point != null) return point;
    }

    final dataCoordinates = RegExp(
      r'!3d(-?\d{1,2}(?:\.\d+)?)!4d(-?\d{1,3}(?:\.\d+)?)',
    ).firstMatch(value);
    if (dataCoordinates != null) {
      return parsePair(
        '${dataCoordinates.group(1)},${dataCoordinates.group(2)}',
      );
    }
    return null;
  }

  return parsePair(value);
}
