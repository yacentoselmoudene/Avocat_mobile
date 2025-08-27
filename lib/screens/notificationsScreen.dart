import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../l10n/app_localizations.dart';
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
  String selectedFilter = 'Toutes'; // Filtre par type (will show localized labels)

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
        SnackBar(content: Text('${AppLocalizations.of(context)!.error}: $e')),
      );
    }
  }

  IconData _getNotificationIcon(String type) {
    switch (type.toUpperCase()) {
      case 'FACTURE':
        return Icons.receipt_long;
      case 'RDV':
      case 'RENDEZ_VOUS':
        return Icons.event;
      case 'DOCUMENT':
        return Icons.description;
      case 'AUDIENCE':
        return Icons.gavel;
      case 'ETAPE':
        return Icons.timeline;
      case 'CONTRAT':
        return Icons.description;
      case 'AFFAIRE':
        return Icons.folder;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor(String type, bool isRead) {
    if (isRead) return Colors.grey[400]!;
    
    switch (type.toUpperCase()) {
      case 'FACTURE':
        return Colors.green[600]!;
      case 'RDV':
      case 'RENDEZ_VOUS':
        return Colors.orange[600]!;
      case 'DOCUMENT':
        return Colors.blue[600]!;
      case 'AUDIENCE':
        return Colors.purple[600]!;
      case 'ETAPE':
        return Colors.indigo[600]!;
      case 'CONTRAT':
        return Colors.brown[600]!;
      case 'AFFAIRE':
        return Colors.teal[600]!;
      default:
        return Colors.blue[600]!;
    }
  }

  String _getNotificationTypeLabel(String type) {
    switch (type.toUpperCase()) {
      case 'FACTURE':
        return AppLocalizations.of(context)!.invoices;
      case 'RDV':
      case 'RENDEZ_VOUS':
        return AppLocalizations.of(context)!.rdvGeneric;
      case 'DOCUMENT':
        return AppLocalizations.of(context)!.documentSingle;
      case 'AUDIENCE':
        return AppLocalizations.of(context)!.rdvAudience;
      case 'ETAPE':
        return 'Étape';
      case 'CONTRAT':
        return AppLocalizations.of(context)!.contract;
      case 'AFFAIRE':
        return AppLocalizations.of(context)!.cases;
      default:
        return AppLocalizations.of(context)!.notifications;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 7) {
      return '${date.day}/${date.month}/${date.year}';
    } else if (difference.inDays > 0) {
      return AppLocalizations.of(context)!.agoDays(difference.inDays);
    } else if (difference.inHours > 0) {
      return AppLocalizations.of(context)!.agoHours(difference.inHours);
    } else if (difference.inMinutes > 0) {
      return AppLocalizations.of(context)!.agoMinutes(difference.inMinutes);
    } else {
      return AppLocalizations.of(context)!.justNow;
    }
  }

  List<Map<String, dynamic>> get filteredNotifications {
    if (selectedFilter == AppLocalizations.of(context)!.all || selectedFilter == 'Toutes') return notifications;
    return notifications.where((n) => 
      _getNotificationTypeLabel(n['type'] ?? '') == selectedFilter
    ).toList();
  }

  List<String> get availableFilters {
    final types = notifications.map((n) => _getNotificationTypeLabel(n['type'] ?? '')).toSet().toList();
    return [AppLocalizations.of(context)!.all, ...types];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.notifications),
        titleTextStyle: TextStyle(
          color: Color(0xFFF59E0B),
          fontWeight: FontWeight.bold,
          fontSize: 20
        ),
        automaticallyImplyLeading: true,
        iconTheme: IconThemeData(color: Color(0xFFF59E0B)),
        backgroundColor: Colors.blue[50],
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Color(0xFFF59E0B)),
            onPressed: _load,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filtres
            if (availableFilters.length > 1)
              Container(
                height: 60,
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: availableFilters.map((filter) {
                      final isSelected = filter == selectedFilter;
                      
                      return Container(
                        margin: EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(
                            filter,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.grey[700],
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 12,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              selectedFilter = filter;
                            });
                          },
                          backgroundColor: Colors.white,
                          selectedColor: Color(0xFFF59E0B),
                          checkmarkColor: Colors.white,
                          elevation: isSelected ? 2 : 1,
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            
            // Liste des notifications
            Expanded(
              child: isLoading
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: Color(0xFFF59E0B)),
                          SizedBox(height: 16),
                          Text(AppLocalizations.of(context)!.loading),
                        ],
                      ),
                    )
                  : filteredNotifications.isEmpty
                      ? Center(
                          child: Padding(
                            padding: EdgeInsets.all(32),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.notifications_none,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                SizedBox(height: 16),
                                Text(
                                  selectedFilter == AppLocalizations.of(context)!.all || selectedFilter == 'Toutes' 
                                      ? AppLocalizations.of(context)!.noNotifications
                                      : '${AppLocalizations.of(context)!.notifications} - $selectedFilter',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  AppLocalizations.of(context)!.notificationsHint,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[500],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                    separatorBuilder: (context, index) => SizedBox(height: 12),
                    itemCount: filteredNotifications.length,
                    itemBuilder: (context, index) {
                      try {
                        final notif = filteredNotifications[index];
                      final bool isRead = notif['is_read'] == true || notif['read_at'] != null;
                      final String type = (notif['type'] ?? '').toString();
                      final String title = (notif['title'] ?? '').toString();
                      final String message = (notif['message'] ?? '').toString();
                      final DateTime createdAt = DateTime.tryParse((notif['created_at'] ?? '').toString()) ?? DateTime.now();
                      final String typeLabel = _getNotificationTypeLabel(type);
                      final Color notificationColor = _getNotificationColor(type, isRead);

                      return _buildNotificationCard(
                        notif: notif,
                        isRead: isRead,
                        type: type,
                        typeLabel: typeLabel,
                        title: title,
                        message: message,
                        createdAt: createdAt,
                        notificationColor: notificationColor,
                      );
                      } catch (e) {
                                // En cas d'erreur, afficher une carte d'erreur
                        return Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.red[200]!),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline, color: Colors.red[600]),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  AppLocalizations.of(context)!.notificationRenderError,
                                  style: TextStyle(color: Colors.red[700]),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      },
                  ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard({
    required Map<String, dynamic> notif,
    required bool isRead,
    required String type,
    required String typeLabel,
    required String title,
    required String message,
    required DateTime createdAt,
    required Color notificationColor,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          try {
            await api.markNotificationRead((notif['id'] as int?) ?? int.tryParse(notif['id'].toString()) ?? -1);
            setState(() { 
              notif['is_read'] = true; 
              notif['read_at'] = DateTime.now().toIso8601String(); 
            });
          } catch (_) {}
          
          // Deep-link local si présent
          final deepLink = notif['deep_link'];
          if (deepLink is Map && deepLink['route'] != null) {
            Navigator.pushNamed(context, '/${deepLink['route']}', arguments: deepLink['params']);
          }
        },
        child: Container(
          decoration: BoxDecoration(
            color: isRead ? Colors.white : Colors.white.withOpacity(0.95),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isRead ? Colors.grey[200]! : notificationColor.withOpacity(0.3),
              width: isRead ? 1 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color: isRead ? Colors.black.withOpacity(0.05) : notificationColor.withOpacity(0.1),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // En-tête avec icône et titre
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icône
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: notificationColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                              child: Icon(
                                _getNotificationIcon(type),
                        color: notificationColor,
                        size: 24,
                      ),
                    ),
                    
                    SizedBox(width: 12),
                    
                    // Titre et badge
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    title,
                                    style: TextStyle(
                                    fontWeight: isRead ? FontWeight.w500 : FontWeight.bold,
                                    fontSize: 16,
                                    color: isRead ? Colors.grey[700] : Colors.black87,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (!isRead)
                                  Container(
                                    margin: EdgeInsets.only(left: 8),
                                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                    color: notificationColor,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Nouveau',
                                      style: TextStyle(
                                        color: Colors.white,
                                      fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          
                          SizedBox(height: 4),
                          
                          // Badge de type
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: notificationColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              typeLabel,
                              style: TextStyle(
                                fontSize: 10,
                                color: notificationColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                SizedBox(height: 12),
                
                // Message
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 14,
                    color: isRead ? Colors.grey[600] : Colors.grey[800],
                    height: 1.3,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                
                SizedBox(height: 12),
                
                // Pied de carte avec date et actions
                Row(
                  children: [
                    // Date
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 12,
                          color: Colors.grey[500],
                        ),
                        SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            _formatDate(createdAt),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    
                    Spacer(),
                    
                    // Bouton marquer comme lu
                    if (!isRead)
                      Flexible(
                        child: TextButton(
                          onPressed: () async {
                              try {
                                await api.markNotificationRead((notif['id'] as int?) ?? int.tryParse(notif['id'].toString()) ?? -1);
                              setState(() { 
                                notif['is_read'] = true; 
                                notif['read_at'] = DateTime.now().toIso8601String(); 
                              });
                              } catch (_) {}
                          },
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'Marquer comme lu',
                            style: TextStyle(
                              fontSize: 11,
                              color: notificationColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
} 