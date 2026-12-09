import '../models/notification_data.dart';
import '../repositories/notifikasi_repository.dart';

class NotifikasiViewModel {
  NotifikasiViewModel({NotifikasiRepository? repository})
    : _repository = repository ?? const NotifikasiRepository(),
      _today = NotifikasiRepository.today,
      _yesterday = NotifikasiRepository.yesterday;

  final NotifikasiRepository _repository;

  List<NotificationData> _today;
  List<NotificationData> _yesterday;
  List<NotificationData> _older = [];
  int _unreadCount = 0;

  List<NotificationData> get today =>
      List<NotificationData>.unmodifiable(_today);

  List<NotificationData> get yesterday =>
      List<NotificationData>.unmodifiable(_yesterday);

  List<NotificationData> get older =>
      List<NotificationData>.unmodifiable(_older);

  int get unreadCount => _unreadCount;

  Future<void> loadNotifications() async {
    final response = await _repository.fetchNotifications();
    final rawData = response['data'];

    if (rawData is! List) return;

    final notifications = rawData
        .whereType<Map>()
        .map((row) => NotificationData.fromJson(Map<String, dynamic>.from(row)))
        .toList();

    final now = DateTime.now();
    final yesterdayDate = now.subtract(const Duration(days: 1));

    bool sameDay(DateTime first, DateTime second) {
      return first.year == second.year &&
          first.month == second.month &&
          first.day == second.day;
    }

    _today = notifications.where((item) {
      final date = item.createdAt?.toLocal();
      return date != null && sameDay(date, now);
    }).toList();

    _yesterday = notifications.where((item) {
      final date = item.createdAt?.toLocal();
      return date != null && sameDay(date, yesterdayDate);
    }).toList();

    _older = notifications.where((item) {
      final date = item.createdAt?.toLocal();
      return date == null ||
          (!sameDay(date, now) && !sameDay(date, yesterdayDate));
    }).toList();

    final count = response['unreadCount'];
    _unreadCount = count is num ? count.toInt() : 0;
  }

  Future<void> markAsRead(NotificationData notification) async {
    final id = notification.id;
    if (id == null || notification.isRead) return;

    await _repository.markAsRead(id);

    _today = _markItemsRead(_today, id);
    _yesterday = _markItemsRead(_yesterday, id);
    _older = _markItemsRead(_older, id);

    if (_unreadCount > 0) {
      _unreadCount--;
    }
  }

  Future<void> markAllAsRead() async {
    await _repository.markAllAsRead();

    _today = _today.map((item) => item.copyWith(isRead: true)).toList();
    _yesterday = _yesterday.map((item) => item.copyWith(isRead: true)).toList();
    _older = _older.map((item) => item.copyWith(isRead: true)).toList();
    _unreadCount = 0;
  }

  List<NotificationData> _markItemsRead(
    List<NotificationData> items,
    int notificationId,
  ) {
    return items
        .map(
          (item) =>
              item.id == notificationId ? item.copyWith(isRead: true) : item,
        )
        .toList();
  }
}
