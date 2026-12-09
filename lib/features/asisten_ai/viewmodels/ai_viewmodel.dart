import 'package:flutter/foundation.dart';

import '../models/chat_message.dart';
import '../repositories/ai_repository.dart';
import '../../bantuan/models/bantuan_faq.dart';
import '../../bantuan/repositories/bantuan_repository.dart';

class AiViewModel extends ChangeNotifier {
  AiViewModel({
    AiRepository? repository,
    BantuanRepository? bantuanRepository,
  }) : _repository = repository ?? const AiRepository(),
       _bantuanRepository = bantuanRepository ?? const BantuanRepository() {
    _messages.add(
      const ChatMessage(
        text: 'Halo! Saya Asisten LaporDesa. Ada yang bisa saya bantu mengenai penggunaan aplikasi?',
        role: ChatRole.assistant,
      ),
    );
  }

  static const List<String> _fallbackQuickQuestions = [
    'Bagaimana cara membuat laporan?',
    'Bagaimana cara menentukan lokasi laporan?',
    'Bagaimana cara menambahkan foto laporan?',
    'Bagaimana cara melihat riwayat laporan?',
    'Bagaimana cara mengubah data profil akun?',
  ];

  final AiRepository _repository;
  final BantuanRepository _bantuanRepository;
  final List<ChatMessage> _messages = [];
  List<String> _quickQuestions = _fallbackQuickQuestions;
  List<BantuanFaq> _faqs = const [];
  bool _isLoading = false;
  bool _hasSentMessage = false;
  bool _disposed = false;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  List<String> get quickQuestions => List.unmodifiable(_quickQuestions);
  bool get isLoading => _isLoading;
  bool get showQuickQuestions => !_hasSentMessage;

  Future<void> muatPertanyaanUmum() async {
    try {
      final BantuanData data = await _bantuanRepository.ambilData();
      if (_disposed || data.faq.isEmpty) return;
      _faqs = data.faq;
      _quickQuestions = data.faq.map((item) => item.pertanyaan).toList();
      notifyListeners();
    } catch (_) {
      // Pertanyaan bawaan tetap tersedia jika endpoint bantuan gagal.
    }
  }

  Future<void> sendMessage(String text) async {
    final question = text.trim();
    if (question.isEmpty || _isLoading || _disposed) return;
    _messages.add(ChatMessage(text: question, role: ChatRole.user));
    _hasSentMessage = true;
    _isLoading = true;
    notifyListeners();
    try {
      final faqAnswer = _findFaqAnswer(question);
      final answer = faqAnswer ?? await _repository.getResponse(question);
      if (_disposed) return;
      _messages.add(ChatMessage(text: answer, role: ChatRole.assistant));
    } catch (_) {
      if (_disposed) return;
      _messages.add(const ChatMessage(
        text: 'Maaf ya, chatbot belum bisa dihubungi. Pastikan server Flask aktif dan coba lagi. 😊',
        role: ChatRole.assistant,
      ));
    } finally {
      if (!_disposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  String? _findFaqAnswer(String question) {
    final normalizedQuestion = question.trim().toLowerCase();
    for (final faq in _faqs) {
      if (faq.pertanyaan.trim().toLowerCase() == normalizedQuestion &&
          faq.jawaban.trim().isNotEmpty) {
        return faq.jawaban;
      }
    }
    return null;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
