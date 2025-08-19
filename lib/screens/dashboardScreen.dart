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
        SnackBar(content: Text('Erreur de chargement du profil : $e')),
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
        SnackBar(content: Text('Erreur de chargement : $e')),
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
        return {
          'id': a['idaudience'] ?? a['id'] ?? dateStr.hashCode,
          'titre': 'Audience tribunal',
          'date': date,
          'heure': heure,
          'duree': '',
          'type': 'audience',
        };
      }).where((e) => (e['date'] as DateTime).isAfter(now)).toList();

      mapped.sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));
      setState(() {
        rendezVous = mapped;
      });
    } catch (e) {
      // En cas d'erreur, laisser vide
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

  /*Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[700]!, Colors.blue[500]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bienvenue !',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Voici un aperçu de vos affaires et factures',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }*/

  Widget _buildStatistics() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Statistiques',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Affaires',
                  nbAffaires.toString(),
                  Icons.folder,
                  Colors.blue,
                ),
              ),

              Expanded(
                child: _buildStatCard(
                  'Factures',
                  nbFactures.toString(),
                  Icons.receipt_long,
                  Colors.green,
                ),
              ),
            ],
          ),

          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Prochain RDV',
                  _formatProchaineAudience(),
                  Icons.event,
                  Colors.orange,
                ),
              ),

              Expanded(
                child: _buildStatCard(
                  'Documents',
                  nbDocuments.toString(),
                  Icons.description,
                  Colors.blue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    if (title == 'Prochain RDV' && value != 'Aucun') {
      final parts = value.split('\n');
      final date = parts[0];
      // final rdvTitle = parts.length > 1 ? parts[1] : '';
      return Card(
        elevation: 2,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              SizedBox(height: 8),
              Text(
                date,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),

              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Actions rapides',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          // Ligne 1 : Audiences, Étapes judiciaires
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  'Audiences',
                  Icons.gavel,
                  Colors.deepPurple,
                  () => Navigator.pushNamed(context, '/audiences'),
                ),
              ),

              Expanded(
                child: _buildActionButton(
                  'Étapes judiciaires',
                  Icons.timeline,
                  Colors.indigo,
                  () => Navigator.pushNamed(context, '/etapes'),
                ),
              ),
            ],
          ),

          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  'Documents',
                  Icons.description,
                  Colors.teal,
                  () => Navigator.pushNamed(context, '/documents'),
                ),
              ),

              Expanded(
                child: _buildActionButton(
                  '...',
                  Icons.calendar_today,
                  Colors.orange,
                  () => Navigator.pushNamed(context, ''),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              SizedBox(width: 12),
              if (!isProfileLoading && clientProfile != null && clientProfile!['contrat'] != null)
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, '/contrats');
                    },
                    child: Card(
                      elevation: 2,
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.description, color: Colors.brown, size: 32),
                            SizedBox(height: 8),
                            Text('Contrat', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 12),
          // Affichage de la carte contrat juste ici, uniquement pour les sociétés
          // if (!isProfileLoading && clientProfile != null && clientProfile!['type_client'] == 'societe')
          //   Card(
          //     margin: EdgeInsets.only(top: 8, bottom: 8),
          //     child: ListTile(
          //       leading: Icon(Icons.description, color: Colors.brown),
          //       title: Text(
          //         clientProfile!['contrat'] != null
          //           ? 'Contrat: \\${clientProfile!['contrat']['idcontrat'] ?? ''}'
          //           : 'Aucun contrat disponible'
          //       ),
          //       subtitle: Text(
          //         clientProfile!['contrat'] != null
          //           ? 'Montant: \\${clientProfile!['contrat']['montant'] ?? ''}'
          //           : ''
          //       ),
          //       trailing: clientProfile!['contrat'] != null
          //         ? IconButton(
          //             icon: Icon(Icons.download),
          //             onPressed: () {
          //               // TODO: ouvrir ou télécharger le contrat
          //               ScaffoldMessenger.of(context).showSnackBar(
          //                 SnackBar(content: Text('Téléchargement du contrat...')),
          //               );
          //             },
          //           )
          //         : null,
          //     ),
          //   ),
          // Ligne Contrats supprimée pour les clients
        ],
      ),
    );
  }
// ------------- wigdet des actions-------------

  Widget _buildActionButton(String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 2,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Prochains événements',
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
                  'Aucun événement à venir',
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
    return Card(
      margin: EdgeInsets.only(bottom: 8),
              child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue[100],
          child: Icon(
            event['type'] == 'audience' ? Icons.gavel : Icons.event,
            color: Colors.blue[700],
          ),
        ),
        title: Text(event['titre']),
        subtitle: Text(
          '${event['date'].day}/${event['date'].month}/${event['date'].year} à ${event['heure']}',
        ),
        trailing: Chip(
          label: Text(event['duree']),
          backgroundColor: Colors.blue[50],
        ),
        onTap: () => _showEventDetails(event),
      ),
    );
  }


// ----------notifications recentes  ----------
  Widget _buildRecentNotifications() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Notifications récentes',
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
                  'Aucune notification',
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
    return Card(
      margin: EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: notification['lu'] ? Colors.grey[300] : Colors.blue[100],
          child: Icon(
            _getNotificationIcon(notification['type']),
            color: notification['lu'] ? Colors.grey[600] : Colors.blue[700],
          ),
        ),
        title: Text(
          notification['titre'],
          style: TextStyle(
            fontWeight: notification['lu'] ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Text(notification['message']),
        trailing: Text(
          _formatDate(notification['date']),
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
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
          Text(
            'Documents récents',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          if (recentDocuments.isEmpty)
            Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Aucun document récent',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
            )
          else
            ...recentDocuments.take(5).map((doc) {
              final String nom = (doc['nom_fichier'] ?? doc['name'] ?? 'Document').toString();
              final String dateStr = (doc['date_original'] ?? doc['date'] ?? doc['created_at'] ?? doc['date_creation'] ?? '').toString();
              return Card(
                child: ListTile(
                  leading: Icon(Icons.description, color: Colors.blue),
                  title: Text(nom, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(dateStr.isNotEmpty ? dateStr : '—'),
                  trailing: Icon(Icons.open_in_new),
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
      return 'Il y a ${difference.inDays} jour(s)';
    } else if (difference.inHours > 0) {
      return 'Il y a ${difference.inHours} heure(s)';
    } else {
      return 'À l\'instant';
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
    final String date = (prochaineAudience!['date'] ?? '').toString();
    final String? heure = prochaineAudience!['heure']?.toString();
    if (date.isEmpty) return 'Aucun';
    return heure != null && heure.isNotEmpty ? '$date\n$heure' : date;
  }

  // Méthodes pour les actions
  void _showNotifications() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Notifications'),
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
            child: Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _showCalendar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Calendrier à implémenter')),
    );
  }

  void _showMessages() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Messages à implémenter')),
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
            child: Text('Fermer'),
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
            child: Text('Fermer'),
          ),
        ],
      ),
    );
  }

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
      padding: EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Card(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tableau de bord',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF374151),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Bonjour${nomClient.isNotEmpty ? ', ' : ''}$nomClient',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  _roundHeaderButton(
                    icon: Icons.notifications_on_outlined,
                    onTap: () { Navigator.pushNamed(context, '/notifications'); },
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

  Widget _roundHeaderButton({required IconData icon, required VoidCallback onTap}) {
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
          child: Center(
            child: Icon(
              icon,
              color: Colors.blue, // bleu vif comme ton screenshot
              size: 20, // bien centré
            ),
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