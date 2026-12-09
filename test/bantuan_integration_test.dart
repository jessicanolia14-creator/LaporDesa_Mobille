import 'package:flutter_test/flutter_test.dart';
import 'package:lapordesa/features/asisten_ai/repositories/ai_repository.dart';
import 'package:lapordesa/features/asisten_ai/viewmodels/ai_viewmodel.dart';
import 'package:lapordesa/features/bantuan/repositories/bantuan_repository.dart';

void main() {
  const Map<String, dynamic> helpResponse = {
    'faq': [
      {
        'id': 17,
        'pertanyaan': 'Bagaimana cara membuat laporan?',
        'jawaban': 'Isi detail laporan, lampirkan foto, lalu kirim.',
      },
    ],
    'kontak': {
      'saluran': [
        {
          'tipe': 'whatsapp',
          'label': 'WhatsApp',
          'nilai': 'https://wa.me/628123456789',
        },
        {
          'tipe': 'telepon',
          'label': 'Telepon',
          'nilai': '08123456789',
        },
        {
          'tipe': 'email',
          'label': 'Email',
          'nilai': 'bantuan@example.id',
        },
      ],
      'jam_operasional': '08.00-17.00 WIB',
    },
  };

  test('repository memetakan FAQ dan kanal kontak dari respons backend', () async {
    final repository = BantuanRepository(fetchData: () async => helpResponse);

    final data = await repository.ambilData();

    expect(data.faq, hasLength(1));
    expect(data.faq.single.id, '17');
    expect(data.faq.single.pertanyaan, 'Bagaimana cara membuat laporan?');
    expect(data.faq.single.jawaban, contains('lampirkan foto'));
    expect(data.saluranKontak, hasLength(3));
    expect(data.saluranKontak.first.tipe, 'whatsapp');
    expect(data.saluranKontak.first.nilai, 'https://wa.me/628123456789');
    expect(data.jamOperasional, '08.00-17.00 WIB');
  });

  test('chat memakai pertanyaan dan jawaban FAQ backend', () async {
    final aiRepository = _FakeAiRepository();
    final bantuanRepository = BantuanRepository(
      fetchData: () async => helpResponse,
    );
    final viewModel = AiViewModel(
      repository: aiRepository,
      bantuanRepository: bantuanRepository,
    );
    addTearDown(viewModel.dispose);

    await viewModel.muatPertanyaanUmum();
    expect(viewModel.quickQuestions, ['Bagaimana cara membuat laporan?']);

    await viewModel.sendMessage('Bagaimana cara membuat laporan?');

    expect(viewModel.messages.last.text, 'Isi detail laporan, lampirkan foto, lalu kirim.');
    expect(aiRepository.requestCount, 0);
  });
}

class _FakeAiRepository extends AiRepository {
  int requestCount = 0;

  @override
  Future<String> getResponse(String question) async {
    requestCount++;
    return 'Jawaban AI';
  }
}
