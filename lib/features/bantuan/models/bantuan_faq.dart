/// Hasil tanya-jawab panduan Bantuan LaporDesa.
class BantuanFaq {
  const BantuanFaq({
    required this.pertanyaan,
    required this.jawaban,
    this.id,
  });

  final String? id;
  final String pertanyaan;
  final String jawaban;

  factory BantuanFaq.fromJson(Map<String, dynamic> json) {
    return BantuanFaq(
      id: json['id']?.toString(),
      pertanyaan: json['pertanyaan'] is String
          ? json['pertanyaan'] as String
          : '',
      jawaban: json['jawaban'] is String ? json['jawaban'] as String : '',
    );
  }
}

class BantuanKontak {
  const BantuanKontak({
    required this.tipe,
    required this.label,
    required this.nilai,
  });

  final String tipe;
  final String label;
  final String nilai;

  factory BantuanKontak.fromJson(Map<String, dynamic> json) {
    return BantuanKontak(
      tipe: json['tipe'] is String ? json['tipe'] as String : '',
      label: json['label'] is String ? json['label'] as String : '',
      nilai: json['nilai'] is String ? json['nilai'] as String : '',
    );
  }
}

class BantuanData {
  const BantuanData({
    required this.faq,
    required this.saluranKontak,
    this.jamOperasional,
  });

  final List<BantuanFaq> faq;
  final List<BantuanKontak> saluranKontak;
  final String? jamOperasional;

  factory BantuanData.fromJson(Map<String, dynamic> json) {
    final rawFaq = json['faq'];
    final rawContact = json['kontak'];
    final contact = rawContact is Map<String, dynamic>
        ? rawContact
        : const <String, dynamic>{};
    final rawChannels = contact['saluran'];

    return BantuanData(
      faq: rawFaq is List
          ? rawFaq
                .whereType<Map<String, dynamic>>()
                .map(BantuanFaq.fromJson)
                .where((item) => item.pertanyaan.isNotEmpty)
                .toList()
          : const [],
      saluranKontak: rawChannels is List
          ? rawChannels
                .whereType<Map<String, dynamic>>()
                .map(BantuanKontak.fromJson)
                .where((item) => item.nilai.isNotEmpty)
                .toList()
          : const [],
      jamOperasional: contact['jam_operasional'] is String
          ? contact['jam_operasional'] as String
          : null,
    );
  }
}
