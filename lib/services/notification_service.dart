import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationItem {
  final String id;
  final String titleEn;
  final String titleHi;
  final String bodyEn;
  final String bodyHi;
  final String type; // 'match'
  final DateTime timestamp;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.titleEn,
    required this.titleHi,
    required this.bodyEn,
    required this.bodyHi,
    required this.type,
    required this.timestamp,
    this.isRead = false,
  });

  String title(String lang) => lang == 'hi' ? titleHi : titleEn;
  String body(String lang) => lang == 'hi' ? bodyHi : bodyEn;

  Map<String, dynamic> toJson() => {
        'id': id,
        'titleEn': titleEn,
        'titleHi': titleHi,
        'bodyEn': bodyEn,
        'bodyHi': bodyHi,
        'type': type,
        'timestamp': timestamp.toIso8601String(),
        'isRead': isRead,
      };

  factory NotificationItem.fromJson(Map<String, dynamic> j) => NotificationItem(
        id: j['id'] as String,
        titleEn: j['titleEn'] as String,
        titleHi: j['titleHi'] as String,
        bodyEn: j['bodyEn'] as String,
        bodyHi: j['bodyHi'] as String,
        type: j['type'] as String,
        timestamp: DateTime.parse(j['timestamp'] as String),
        isRead: j['isRead'] as bool? ?? false,
      );
}

class NotificationService {
  static const _key = 'notifications_list';

  static Future<List<NotificationItem>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => NotificationItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<void> add(NotificationItem item) async {
    final all = await getAll();
    all.insert(0, item);
    // Keep max 50 notifications
    final trimmed = all.take(50).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(trimmed.map((n) => n.toJson()).toList()));
  }

  static Future<void> markAllRead() async {
    final all = await getAll();
    for (final n in all) { n.isRead = true; }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(all.map((n) => n.toJson()).toList()));
  }

  static Future<int> unreadCount() async {
    final all = await getAll();
    return all.where((n) => !n.isRead).length;
  }

  /// Call from dashboard after computing matches.
  /// Returns excellent matches count, adds notification if > 0.
  static Future<int> notifyMatchesFound({
    required int excellentCount,
    required String role,
  }) async {
    if (excellentCount == 0) return 0;
    await add(NotificationItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      titleEn: '🎉 New Match Found!',
      titleHi: '🎉 नया मिलान मिला!',
      bodyEn: 'You have $excellentCount excellent match${excellentCount > 1 ? 'es' : ''} waiting.',
      bodyHi: 'आपके लिए $excellentCount उत्कृष्ट मिलान उपलब्ध हैं।',
      type: 'match',
      timestamp: DateTime.now(),
    ));
    return excellentCount;
  }
}
