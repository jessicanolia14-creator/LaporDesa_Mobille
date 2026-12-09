import 'package:flutter/material.dart';

enum NotificationIconKind { standard, chat, completed }

class NotificationData {
  const NotificationData({
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    required this.iconColor,
    this.kind = NotificationIconKind.standard,
    this.id,
    this.isRead = true,
    this.createdAt,
  });

  final int? id;
  final String title;
  final String message;
  final String time;
  final IconData icon;
  final Color iconColor;
  final NotificationIconKind kind;
  final bool isRead;
  final DateTime? createdAt;

  NotificationData copyWith({bool? isRead}) {
    return NotificationData(
      id: id,
      title: title,
      message: message,
      time: time,
      icon: icon,
      iconColor: iconColor,
      kind: kind,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  factory NotificationData.fromJson(Map<String, dynamic> json) {
    final rawDate = json['created_at'];
    final date = rawDate is String ? DateTime.tryParse(rawDate) : null;
    final type = json['type']?.toString() ?? '';
    final message = json['message']?.toString() ?? '';
    final isCompleted = message.toLowerCase().contains('selesai');

    return NotificationData(
      id: _toInt(json['id']),
      title: json['title']?.toString() ?? '',
      message: message,
      time: date == null ? '' : _formatTime(date),
      icon: isCompleted
          ? Icons.check_rounded
          : type == 'status_laporan'
          ? Icons.hourglass_empty_rounded
          : Icons.description_outlined,
      iconColor: isCompleted
          ? const Color(0xFF08935B)
          : type == 'status_laporan'
          ? const Color(0xFFFFA000)
          : const Color(0xFF08935B),
      kind: isCompleted
          ? NotificationIconKind.completed
          : NotificationIconKind.standard,
      isRead: _toBool(json['is_read']),
      createdAt: date,
    );
  }

  static int? _toInt(Object? value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static bool _toBool(Object? value) {
    return value == true || value == 1 || value == '1';
  }

  static String _formatTime(DateTime date) {
    final difference = DateTime.now().difference(date.toLocal());

    if (difference.inMinutes < 1) return 'Baru saja';
    if (difference.inHours < 1) {
      return '${difference.inMinutes} menit yang lalu';
    }
    if (difference.inDays < 1) {
      return '${difference.inHours} jam yang lalu';
    }
    if (difference.inDays == 1) return '1 hari yang lalu';

    return '${difference.inDays} hari yang lalu';
  }
}
