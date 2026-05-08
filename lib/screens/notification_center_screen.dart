import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../services/language_service.dart';

class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({super.key});
  @override
  State<NotificationCenterScreen> createState() => _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  List<NotificationItem> _notifications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await NotificationService.getAll();
    if (mounted) setState(() { _notifications = all; _loading = false; });
  }

  Future<void> _markAllRead() async {
    await NotificationService.markAllRead();
    _load();
  }

  String get _lang => LanguageService.current;
  String _t(String k) => LanguageService.t(k);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F8F3),
      body: Stack(children: [
        // Header bg
        Positioned(
          top: 0, left: 0, right: 0, height: 140,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0E3320), Color(0xFF1A5C36)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
            ),
          ),
        ),
        SafeArea(child: Column(children: [
          // Top bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Row(children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(child: Text(_t('notifications'),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white))),
              if (_notifications.any((n) => !n.isRead))
                TextButton(
                  onPressed: _markAllRead,
                  child: Text(_t('mark_read'),
                      style: const TextStyle(color: Color(0xFFFFD875), fontWeight: FontWeight.w700)),
                ),
            ]),
          ),
          Expanded(child: _loading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF1A5C36)))
              : _notifications.isEmpty
                  ? _buildEmpty()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _notifications.length,
                      itemBuilder: (_, i) => _buildCard(_notifications[i]),
                    )),
        ])),
      ]),
    );
  }

  Widget _buildEmpty() {
    return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('🔔', style: TextStyle(fontSize: 52)),
      const SizedBox(height: 16),
      Text(_t('no_notifications'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF3A5C48))),
      const SizedBox(height: 8),
      Text(_t('all_read'),
          style: TextStyle(fontSize: 14, color: Colors.grey[500])),
    ]));
  }

  Widget _buildCard(NotificationItem n) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: n.isRead ? Colors.white : const Color(0xFFEBF7EF),
        borderRadius: BorderRadius.circular(18),
        border: n.isRead ? null : Border.all(color: const Color(0xFF1A5C36).withValues(alpha: 0.3)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Row(children: [
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(
            color: const Color(0xFF1A5C36).withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Center(child: Text('🎉', style: TextStyle(fontSize: 22))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(n.title(_lang),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A2B22)))),
            if (!n.isRead)
              Container(width: 8, height: 8,
                  decoration: const BoxDecoration(color: Color(0xFF1A5C36), shape: BoxShape.circle)),
          ]),
          const SizedBox(height: 4),
          Text(n.body(_lang),
              style: TextStyle(fontSize: 13, color: Colors.grey[600], fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          Text(_formatTime(n.timestamp),
              style: TextStyle(fontSize: 11, color: Colors.grey[400])),
        ])),
      ]),
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
