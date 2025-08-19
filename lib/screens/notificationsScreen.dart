import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'dart:convert';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ApiService api = ApiService();
  bool isLoading = true;
  List<Map<String, dynamic>> notifications = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { isLoading = true; });
    try {
      final data = await api.fetchNotifications(unreadOnly: false);
      final list = data.map<Map<String, dynamic>>((n) => n as Map<String, dynamic>).toList();
      setState(() {
        notifications = list;
        isLoading = false;
      });
    } catch (e) {
      setState(() { isLoading = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de chargement: $e')),
      );
    }
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'facture':
        return Icons.receipt_long;
      case 'rendez_vous':
        return Icons.event;
      case 'document':
        return Icons.description;
      case 'AUDIENCE':
        return Icons.gavel;
      case 'ETAPE':
        return Icons.timeline;
      default:
        return Icons.notifications;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    if (difference.inDays > 0) {
      return 'Il y a ${difference.inDays} jour(s)';
    } else if (difference.inHours > 0) {
      return 'Il y a ${difference.inHours} heure(s)';
    } else {
      return 'À l\'instant';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Notifications'),
        backgroundColor: Colors.blue[700],
        elevation: 0,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : (notifications.isEmpty
              ? Center(child: Text('Aucune notification'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    separatorBuilder: (context, index) => SizedBox(height: 12),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notif = notifications[index];
                      final bool isRead = notif['is_read'] == true || notif['read_at'] != null;
                      final String type = (notif['type'] ?? '').toString();
                      final String title = (notif['title'] ?? '').toString();
                      final String message = (notif['message'] ?? '').toString();
                      final DateTime createdAt = DateTime.tryParse((notif['created_at'] ?? '').toString()) ?? DateTime.now();

                      return Material(
                        color: Colors.transparent,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isRead ? Colors.white : Colors.blue[50],
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ListTile(
                            contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                            leading: CircleAvatar(
                              radius: 28,
                              backgroundColor: isRead ? Colors.grey[200] : Colors.blue[100],
                              child: Icon(
                                _getNotificationIcon(type),
                                color: isRead ? Colors.grey[600] : Colors.blue[700],
                                size: 32,
                              ),
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    title,
                                    style: TextStyle(
                                      fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                                      fontSize: 17,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                                if (!isRead)
                                  Container(
                                    margin: EdgeInsets.only(left: 8),
                                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.blue[700],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Nouveau',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 6),
                                Text(
                                  message,
                                  style: TextStyle(fontSize: 15, color: Colors.grey[800]),
                                ),
                                SizedBox(height: 10),
                                Text(
                                  _formatDate(createdAt),
                                  style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                                ),
                              ],
                            ),
                            onTap: () async {
                              try {
                                await api.markNotificationRead((notif['id'] as int?) ?? int.tryParse(notif['id'].toString()) ?? -1);
                                setState(() { notifications[index]['is_read'] = true; notifications[index]['read_at'] = DateTime.now().toIso8601String(); });
                              } catch (_) {}
                              // Deep-link local si présent
                              final deepLink = notif['deep_link'];
                              if (deepLink is Map && deepLink['route'] != null) {
                                Navigator.pushNamed(context, '/${deepLink['route']}', arguments: deepLink['params']);
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
                )),
    );
  }
} 