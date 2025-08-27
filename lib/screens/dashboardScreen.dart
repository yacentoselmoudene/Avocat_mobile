import 'package:avocat/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'navBar.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService api = ApiService();
  int nbAffaires = 0;
  int nbFactures = 0;
  int nbDocuments = 0;
  Map<String, dynamic>? prochaineAudience;
  int unreadNotifCount = 0;

  bool isLoading = true;
  List<Map<String, dynamic>> notifications = [];
  List<Map<String, dynamic>> rendezVous = [];
  Map<String, dynamic>? clientProfile;
  bool isProfileLoading = true;
  List<Map<String, dynamic>> recentDocuments = [];


  @override
  void initState() {
    super.initState();
    loadData();
    loadNotifications();
    loadClientProfile();
    _refreshUnreadNotifications();
  }

  Future<void> loadClientProfile() async {
    try {
      final profile = await api.fetchClientProfile();
      setState(() {
        clientProfile = profile;
        isProfileLoading = false;
      });
      // Charger événements à venir (audiences du client) et documents récents une fois le profil disponible
      if (profile != null && profile['idclient'] != null) {
        await loadRendezVousFromApi(profile['idclient'] as int);
        await _loadRecentDocuments();
      }
    } catch (e) {
      setState(() {
        isProfileLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppLocalizations.of(context)!.error}: $e')),
      );
    }
  }

  Future<void> loadData() async {
    try {
      // Charger directement les statistiques backend
      final stats = await api.fetchClientStatistics();

      setState(() {
        nbAffaires = (stats['affaires']?['count'] ?? 0) as int;
        nbFactures = (stats['factures']?['count'] ?? 0) as int;
        nbDocuments = (stats['documents']?['count'] ?? 0) as int;
        prochaineAudience = stats['prochaine_audience'] as Map<String, dynamic>?;
        isLoading = false;
      });
    } catch (e) {
      print('Erreur lors du chargement: $e');
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppLocalizations.of(context)!.error}: $e')),
      );
    }
  }

  Future<void> loadNotifications() async {
    // locals pour test
    setState(() {
      notifications = [
        {
          'id': 1,
          'titre': 'Nouvelle facture disponible',
          'message': 'La facture #F2024-001 est prête',
          'date': DateTime.now().subtract(Duration(hours: 2)),
          'type': 'facture',
          'lu': false,
        },
        {
          'id': 2,
          'titre': 'Rendez-vous confirmé',
          'message': 'Votre rendez-vous du 15/12/2024 est confirmé',
          'date': DateTime.now().subtract(Duration(days: 1)),
          'type': 'rendez_vous',
          'lu': true,
        },
        {
          'id': 3,
          'titre': 'Document mis à jour',
          'message': 'Le contrat de votre affaire a été mis à jour',
          'date': DateTime.now().subtract(Duration(days: 2)),
          'type': 'document',
          'lu': false,
        },
      ];
    });
  }

  Future<void> _refreshUnreadNotifications() async {
    try {
      final count = await api.fetchUnreadNotificationCount();
      if (mounted) {
        setState(() { unreadNotifCount = count; });
      }
    } catch (_) {}
  }

  Future<void> loadRendezVousFromApi(int clientId) async {
    try {
      final audiences = await api.fetchAudiencesPourClient(clientId, futureOnly: true);
      final now = DateTime.now();
      final mapped = audiences
          .where((a) => a['dateaudience'] != null)
          .map<Map<String, dynamic>>((a) {
        final String dateStr = a['dateaudience'].toString();
        DateTime date;
        try {
          date = DateTime.parse(dateStr);
        } catch (_) {
          date = now;
        }
        final String heure = (a['heureaudience'] ?? '').toString();
        
        //use nouveaux champs
        final String type = a['type_rendez_vous'] ?? 'AUDIENCE';
        final String titre = a['titre'] ?? _getDefaultTitre(type);

        // Lieu: priorité au champ "lieu" sinon fallback sur idtribunal {nom/adresse}
        String lieu = (a['lieu'] ?? '').toString().trim();
        if (lieu.isEmpty) {
          final tribunal = a['idtribunal'];
          final String tribunalName = (tribunal is Map && tribunal['nomtribunal'] != null)
              ? tribunal['nomtribunal'].toString()
              : '';
          final String tribunalAddress = (tribunal is Map && tribunal['adressetribunal'] != null)
              ? tribunal['adressetribunal'].toString()
              : '';
          final String composed = [tribunalName, tribunalAddress]
              .where((s) => s.trim().isNotEmpty)
              .join(' - ');
          if (composed.isNotEmpty) lieu = composed;
        }

        final String statut = a['statut'] ?? 'PLANIFIE';
        
        return {
          'id': a['idaudience'] ?? a['id'] ?? dateStr.hashCode,
          'titre': titre,
          'date': date,
          'heure': heure,
          'duree': '',
          'type': type.toLowerCase(),
          'lieu': lieu,
          'statut': statut,
        };
      }).where((e) => (e['date'] as DateTime).isAfter(now)).toList();

      mapped.sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));
      setState(() {
        rendezVous = mapped;
      });
    } catch (e) {
      // En cas d'erreur vide
    }
  }

  String _getDefaultTitre(String type) {
    switch (type) {
      case 'AUDIENCE': return AppLocalizations.of(context)!.rdvAudience;
      case 'CONSULTATION': return AppLocalizations.of(context)!.rdvConsultation;
      case 'REUNION': return AppLocalizations.of(context)!.rdvReunion;
      case 'SIGNATURE': return AppLocalizations.of(context)!.rdvSignature;
      default: return AppLocalizations.of(context)!.rdvGeneric;
    }
  }


  Future<void> logout() async {
    await AuthService.logout();
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return navBar(
      currentIndex: 0,
      child: Scaffold(
        backgroundColor: Colors.blue[50],
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.blue[50],
          elevation: 0,
          toolbarHeight: 0,
        ),
        body: isLoading
            ? Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: loadData,
                child: SingleChildScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      _buildGreetingHeader(),
                      _buildStatistics(),
                      _buildQuickActions(),
                      _buildUpcomingEvents(),
                      _buildRecentDocuments(),
                      SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
      ),
    );
  }



  Widget _buildStatistics() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.insights, color: Colors.blue[700]),
              ),
              SizedBox(width: 12),
              Text(
                AppLocalizations.of(context)!.stats,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  AppLocalizations.of(context)!.cases,
                  nbAffaires.toString(),
                  Icons.folder,
                  Colors.blue,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  AppLocalizations.of(context)!.invoices,
                  nbFactures.toString(),
                  Icons.receipt_long,
                  Colors.green,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  AppLocalizations.of(context)!.nextAppointment,
                  _formatProchaineAudience(),
                  Icons.event,
                  Colors.orange,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  AppLocalizations.of(context)!.documents,
                  nbDocuments.toString(),
                  Icons.description,
                  Colors.indigo,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    final bool isAppointment = title == AppLocalizations.of(context)!.nextAppointment && value != 'Aucun';
    return Container(
      margin: EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.06),
            color.withOpacity(0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: color.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            SizedBox(width: 12),
            Expanded(
              child: isAppointment
                  ? _buildAppointmentValue(value, color)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          value,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentValue(String value, Color color) {
    final parts = value.split('\n');
    final type = parts[0];
    final dateHeure = parts.length > 1 ? parts[1] : '';
    final lieu = parts.length > 2 ? parts[2] : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          type,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        if (dateHeure.isNotEmpty) ...[
          SizedBox(height: 2),
          Text(
            dateHeure,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
        ],
        if (lieu.isNotEmpty) ...[
          SizedBox(height: 2),
          Text(
            lieu,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
            ),
          ),
        ],
        SizedBox(height: 4),
        Text(
          AppLocalizations.of(context)!.nextAppointment,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[500],
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.flash_on, color: Colors.amber[700]),
              ),
              SizedBox(width: 12),
              Text(
                AppLocalizations.of(context)!.quickActions,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildActionButton(
                AppLocalizations.of(context)!.quickAudiences,
                Icons.gavel,
                Colors.deepPurple,
                () => Navigator.pushNamed(context, '/audiences'),
              ),
              _buildActionButton(
                AppLocalizations.of(context)!.quickJudicialSteps,
                Icons.timeline,
                Colors.indigo,
                () => Navigator.pushNamed(context, '/etapes'),
              ),
              _buildActionButton(
                AppLocalizations.of(context)!.documents,
                Icons.description,
                Colors.teal,
                () => Navigator.pushNamed(context, '/documents'),
              ),
              if (!isProfileLoading && clientProfile != null && clientProfile!['contrat'] != null)
                _buildActionButton(
                  AppLocalizations.of(context)!.contract,
                  Icons.description_outlined,
                  Colors.brown,
                  () => Navigator.pushNamed(context, '/contrats'),
                ),
            ],
          ),
        ],
      ),
    );
  }

// ------------- wigdet des actions-------------

  Widget _buildActionButton(String title, IconData icon, Color color, VoidCallback onTap) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 16 * 2 - 12) / 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.10), color.withOpacity(0.04)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: color.withOpacity(0.18)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
                child: Icon(icon, color: color),
              ),
              SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey[800]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

//-------------evenements --------

  Widget _buildUpcomingEvents() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.event, color: Colors.orange[700]),
              ),
              SizedBox(width: 12),
              Text(
                AppLocalizations.of(context)!.upcomingEvents,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          if (rendezVous.isEmpty)
            Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  AppLocalizations.of(context)!.noEvents,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
            )
          else
            ...rendezVous.take(3).map((rdv) => _buildEventCard(rdv)),
        ],
      ),
    );
  }
// ------------- cartes des evenements ------------
  Widget _buildEventCard(Map<String, dynamic> event) {
    final String type = event['type'] ?? 'audience';
    final String lieu = event['lieu'] ?? '';
    final String statut = event['statut'] ?? 'PLANIFIE';
    
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _getEventColor(type).withOpacity(0.18)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _getEventColor(type).withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(_getEventIcon(type), color: _getEventColor(type)),
        ),
        title: Text(
          event['titre'],
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 2),
            Text('${event['date'].day}/${event['date'].month}/${event['date'].year} • ${event['heure']}'),
            if (lieu.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 2),
                child: Text('📍 $lieu', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ),
          ],
        ),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getStatutColor(statut).withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            statut,
            style: TextStyle(color: _getStatutColor(statut), fontSize: 10, fontWeight: FontWeight.w700),
          ),
        ),
        onTap: () => _showEventDetails(event),
      ),
    );
  }

  IconData _getEventIcon(String type) {
    switch (type) {
      case 'audience': return Icons.gavel;
      case 'consultation': return Icons.people;
      case 'reunion': return Icons.meeting_room;
      case 'signature': return Icons.edit;
      default: return Icons.event;
    }
  }

  Color _getEventColor(String type) {
    switch (type) {
      case 'audience': return Colors.deepPurple;
      case 'consultation': return Colors.blue;
      case 'reunion': return Colors.orange;
      case 'signature': return Colors.green;
      default: return Colors.grey;
    }
  }

  Color _getStatutColor(String statut) {
    switch (statut) {
      case 'CONFIRME': return Colors.green;
      case 'PLANIFIE': return Colors.blue;
      case 'ANNULE': return Colors.red;
      case 'TERMINE': return Colors.grey;
      case 'REPORTE': return Colors.orange;
      default: return Colors.grey;
    }
  }


// ----------notifications recentes  ----------
  Widget _buildRecentNotifications() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.deepOrange.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.notifications_active_outlined, color: Colors.deepOrange),
              ),
              SizedBox(width: 12),
              Text(
                AppLocalizations.of(context)!.recentNotifications,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          if (notifications.isEmpty)
            Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  AppLocalizations.of(context)!.noNotifications,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
            )
          else
            ...notifications.take(3).map((notif) => _buildNotificationCard(notif)),
        ],
      ),
    );
  }
// ------------------- carte de notifs-----------

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    final bool isRead = notification['lu'] == true;
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: (isRead ? Colors.grey[300]! : Colors.blue[200]!).withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        leading: Stack(
          clipBehavior: Clip.none,
          children: [
            CircleAvatar(
              backgroundColor: isRead ? Colors.grey[300] : Colors.blue[100],
              child: Icon(
                _getNotificationIcon(notification['type']),
                color: isRead ? Colors.grey[600] : Colors.blue[700],
              ),
            ),
            if (!isRead)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                ),
              )
          ],
        ),
        title: Text(
          notification['titre'],
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: isRead ? FontWeight.w600 : FontWeight.w800),
        ),
        subtitle: Text(
          notification['message'],
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          _formatDate(notification['date']),
          style: TextStyle(fontSize: 11, color: Colors.grey[600], fontWeight: FontWeight.w600),
        ),
        onTap: () => _showNotificationDetails(notification),
      ),
    );
  }

  //-------------- documents recents ---------------

  Widget _buildRecentDocuments() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.indigo.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.description_outlined, color: Colors.indigo),
              ),
              SizedBox(width: 12),
              Text(
                AppLocalizations.of(context).recentDocuments,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          if (recentDocuments.isEmpty)
            Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  AppLocalizations.of(context)!.noRecentDocs,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
            )
          else
            ...recentDocuments.take(5).map((doc) {
              final String nom = (doc['nom_fichier'] ?? doc['name'] ?? 'Document').toString();
              final String dateStr = (doc['date_original'] ?? doc['date'] ?? doc['created_at'] ?? doc['date_creation'] ?? '').toString();
              return Container(
                margin: EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.indigo.withOpacity(0.15)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo.withOpacity(0.15),
                    child: Icon(Icons.description_rounded, color: Colors.indigo),
                  ),
                  title: Text(nom, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(dateStr.isNotEmpty ? dateStr : '—'),
                  trailing: Icon(Icons.open_in_new_rounded, color: Colors.indigo),
                  onTap: () => Navigator.pushNamed(context, '/documents'),
                ),
              );
            }).toList(),
        ],
      ),
    );
  }



  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'facture':
        return Icons.receipt_long;
      case 'rendez_vous':
        return Icons.event;
      case 'document':
        return Icons.description;
      default:
        return Icons.notifications;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return AppLocalizations.of(context)!.agoDays(difference.inDays);
    } else if (difference.inHours > 0) {
      return AppLocalizations.of(context)!.agoHours(difference.inHours);
    } else {
      return AppLocalizations.of(context)!.justNow;
    }
  }

  Map<String, dynamic>? _getProchainRendezVous() {
    final now = DateTime.now();
    final futurs = rendezVous.where((rdv) => rdv['date'] != null && rdv['date'].isAfter(now)).toList();
    if (futurs.isEmpty) return null;
    futurs.sort((a, b) => a['date'].compareTo(b['date']));
    return futurs.first;
  }

  String _formatDateRdv(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _formatProchaineAudience() {
    if (prochaineAudience == null) return 'Aucun';
    
    final String type = prochaineAudience!['type_rendez_vous_display'] ?? 'Audience';
    final String date = prochaineAudience!['date'] ?? '';
    final String? heure = prochaineAudience!['heure']?.toString();

    // Lieu: champ direct sinon fallback sur idtribunal {nom/adresse}
    String lieu = (prochaineAudience!['lieu'] ?? '').toString().trim();
    if (lieu.isEmpty) {
      final tribunal = prochaineAudience!['idtribunal'];
      final String tName = (tribunal is Map && tribunal['nomtribunal'] != null) ? tribunal['nomtribunal'].toString() : '';
      final String tAddr = (tribunal is Map && tribunal['adressetribunal'] != null) ? tribunal['adressetribunal'].toString() : '';
      final String composed = [tName, tAddr].where((s) => s.trim().isNotEmpty).join(' - ');
      if (composed.isNotEmpty) lieu = composed;
    }
    
    if (date.isEmpty) return 'Aucun';
    
    String dateFormatted = '';
    try {
      final dateObj = DateTime.parse(date);
      dateFormatted = '${dateObj.day}/${dateObj.month}';
      if (heure != null && heure.isNotEmpty) {
        final heureParts = heure.split(':');
        if (heureParts.length >= 2) {
          dateFormatted += ' ${heureParts[0]}:${heureParts[1]}';
        }
      }
    } catch (e) {
      dateFormatted = date;
    }
    
    String result = type;
    if (dateFormatted.isNotEmpty) {
      result += '\n$dateFormatted';
    }
    if (lieu.isNotEmpty) {
      result += '\n📍 $lieu';
    }
    
    return result;
  }

  // Méthodes pour les actions
  void _showNotifications() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.notifications),
        content: Container(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notif = notifications[index];
              return ListTile(
                leading: Icon(_getNotificationIcon(notif['type'])),
                title: Text(notif['titre']),
                subtitle: Text(notif['message']),
                trailing: Text(_formatDate(notif['date'])),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.close),
          ),
        ],
      ),
    );
  }




  void _showEventDetails(Map<String, dynamic> event) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(event['titre']),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Date: ${event['date'].day}/${event['date'].month}/${event['date'].year}'),
            Text('Heure: ${event['heure']}'),
            Text('Durée: ${event['duree']}'),
            Text('Type: ${event['type']}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.close),
          ),
        ],
      ),
    );
  }

  void _showNotificationDetails(Map<String, dynamic> notification) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(notification['titre']),
        content: Text(notification['message']),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.close),
          ),
        ],
      ),
    );
  }

//telechargement

  void _downloadDocument(String type) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Téléchargement du document $type...')),
    );
  }

  // ------------------ en-tête de salutation ------------------
  Widget _buildGreetingHeader() {
    final String nomClient = (clientProfile != null)
        ? (clientProfile!['nom_complet'] ?? clientProfile!['nom'] ?? clientProfile!['username'] ?? '').toString()
        : '';
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E40AF), Color(0xFF3B82F6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF1E40AF).withOpacity(0.25),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.dashboard,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '${AppLocalizations.of(context)!.hello}${nomClient.isNotEmpty ? ', ' : ''}$nomClient',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.95),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  _roundHeaderButton(
                    icon: Icons.notifications_on_outlined,
                    onTap: () { Navigator.pushNamed(context, '/notifications').then((_) => _refreshUnreadNotifications()); },
                    badgeCount: unreadNotifCount,
                  ),
                  SizedBox(width: 8),
                  _roundHeaderButton(
                    icon: Icons.person_outline,
                    onTap: () { Navigator.pushNamed(context, '/profile'); },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roundHeaderButton({required IconData icon, required VoidCallback onTap, int? badgeCount}) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white, // fond simple
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12), // ombre légère
            blurRadius: 6,
            offset: const Offset(1, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: Icon(
                  icon,
                  color: Colors.blue,
                  size: 24,
                ),
              ),
              if ((badgeCount ?? 0) > 0)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1),
                    ),
                    child: Text(
                      (badgeCount! > 99 ? '99+' : badgeCount.toString()),
                      style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }


  // ------------------ documents récents (chargement) ------------------
  Future<void> _loadRecentDocuments() async {
    try {
      final affaires = await api.fetchAffaires();
      final List<Map<String, dynamic>> allDocs = [];
      for (final a in affaires) {
        final int? id = a['idaffaire'] as int? ?? int.tryParse('${a['idaffaire']}');
        if (id == null) continue;
        final docs = await api.fetchFichiersAffaire(id);
        for (final d in docs) {
          if (d is Map<String, dynamic>) allDocs.add(d);
        }
      }
      DateTime parseDate(Map<String, dynamic> d) {
        final candidates = [
          d['date_original'], d['date'], d['created_at'], d['date_creation'], d['uploaded_at']
        ];
        for (final c in candidates) {
          if (c == null) continue;
          try {
            return DateTime.parse(c.toString());
          } catch (_) {}
        }
        return DateTime.fromMillisecondsSinceEpoch(0);
      }
      allDocs.sort((a, b) => parseDate(b).compareTo(parseDate(a)));
      setState(() {
        recentDocuments = allDocs.take(5).map((e) => e).toList().cast<Map<String, dynamic>>();
      });
    } catch (e) {
      // silencieux
    }
  }

}