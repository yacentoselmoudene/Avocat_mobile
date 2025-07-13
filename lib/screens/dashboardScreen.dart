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
  int nbFacturesImpayees = 0;
  double totalMontant = 0.0;
  bool isLoading = true;
  List<Map<String, dynamic>> notifications = [];
  List<Map<String, dynamic>> rendezVous = [];

  @override
  void initState() {
    super.initState();
    loadData();
    loadNotifications();
    loadRendezVous();
  }

  Future<void> loadData() async {
    try {
      print('Chargement des données...');
      final affaires = await api.fetchAffaires();
      final factures = await api.fetchFactures();
      
      // Calculer les statistiques
      int facturesImpayees = 0;
      double montantTotal = 0.0;
      
      for (var facture in factures) {
        montantTotal += (facture['montantFacture'] ?? 0.0).toDouble();
        if (facture['statutFacture'] == 'Impayée' || facture['statutFacture'] == 'En attente') {
          facturesImpayees++;
        }
      }

      setState(() {
        nbAffaires = affaires.length;
        nbFactures = factures.length;
        nbFacturesImpayees = facturesImpayees;
        totalMontant = montantTotal;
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

  Future<void> loadRendezVous() async {
    // rdv locals pour test
    setState(() {
      rendezVous = [
        {
          'id': 1,
          'titre': 'Consultation juridique',
          'date': DateTime.now().add(Duration(days: 2)),
          'heure': '14:00',
          'duree': '1h',
          'type': 'consultation',
        },
        {
          'id': 2,
          'titre': 'Audience tribunal',
          'date': DateTime.now().add(Duration(days: 5)),
          'heure': '09:30',
          'duree': '2h',
          'type': 'audience',
        },
      ];
    });
  }

  Future<void> logout() async {
    await AuthService.logout();
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      currentIndex: 0,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: Text('Tableau de bord',
            style: TextStyle(
              color:Colors.white,
              fontWeight: FontWeight.bold
            )),
          backgroundColor: Colors.blue[700],
          elevation: 0,
          actions: [
            IconButton(
              icon: Icon(Icons.notifications, color: Colors.white),
              onPressed: () {
                _showNotifications();
              },
              tooltip: 'Notifications',
            ),
            IconButton(
              icon: Icon(Icons.person, color: Colors.white),
              onPressed: () {
                Navigator.pushNamed(context, '/profile');
              },
              tooltip: 'Profil',
            ),
          ],
        ),
        body: isLoading
            ? Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: loadData,
                child: SingleChildScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      //_buildHeader(),
                      _buildStatistics(),
                      _buildQuickActions(),
                      _buildUpcomingEvents(),
                      _buildRecentNotifications(),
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
    final prochainRdv = _getProchainRendezVous();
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
              SizedBox(width: 12),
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
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Prochain RDV',
                  prochainRdv != null
                    ? '${_formatDateRdv(prochainRdv['date'])}\n${prochainRdv['titre']}'
                    : 'Aucun',
                  Icons.event,
                  Colors.orange,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Total',
                  '${totalMontant.toStringAsFixed(2)} €',
                  Icons.euro,
                  Colors.purple,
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
                fontSize: 24,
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
          SizedBox(height: 16),
          // Ligne 1 : Affaires, Factures
          /*Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  'Affaires',
                  Icons.folder,
                  Colors.blue,
                  () => Navigator.pushNamed(context, '/affaires'),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  'Factures',
                  Icons.receipt_long,
                  Colors.green,
                  () => Navigator.pushNamed(context, '/factures'),
                ),
              ),
            ],
          ),*/
          SizedBox(height: 12),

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
              SizedBox(width: 12),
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
          SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  'Nouvelle affaire',
                  Icons.add,
                  Colors.blue,
                  () => _showNewAffaire(),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  'Payer facture',
                  Icons.payment,
                  Colors.green,
                  () => _showPayment(),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  'Prendre RDV',
                  Icons.calendar_today,
                  Colors.orange,
                  () => _showAppointment(),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  'Contacter avocat',
                  Icons.message,
                  Colors.purple,
                  () => _showContact(),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  'Contrats',
                  Icons.description,
                  Colors.brown,
                  () => Navigator.pushNamed(context, '/contrats'),
                ),
              ),
              SizedBox(width: 12),
              Expanded(child: Container()), // Pour garder l'alignement
            ],
          ),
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
              TextButton(
                onPressed: _showCalendar,
                child: Text('Voir tout'), //calendrier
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
              TextButton(
                onPressed: _showNotifications,
                child: Text('Voir tout'),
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
          Card(
            child: ListTile(
              leading: Icon(Icons.description, color: Colors.blue),
              title: Text('Contrat d\'engagement'),
              subtitle: Text('Mis à jour le 10/12/2024'),
              trailing: Icon(Icons.download),
              onTap: () => _downloadDocument('contrat'),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.description, color: Colors.green),
              title: Text('Facture #F2024-001'),
              subtitle: Text('Générée le 08/12/2024'),
              trailing: Icon(Icons.download),
              onTap: () => _downloadDocument('facture'),
            ),
          ),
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

/*void _showProfile() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 40,
              child: Icon(Icons.person, size: 40),
            ),
            SizedBox(height: 16),
            Text('Client', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('client@example.com'),
            SizedBox(height: 16),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text('Paramètres'),
                onTap: () {
                Navigator.pop(context);
                _showSettings();
              },
            ),
            ListTile(
              leading: Icon(Icons.logout),
              title: Text('Déconnexion'),
              onTap: () {
                Navigator.pop(context);
                logout();
              },
            ),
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
  }*/

  void _showNewAffaire() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Fonctionnalité à implémenter')),
    );
  }

  void _showPayment() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Fonctionnalité de paiement à implémenter')),
    );
  }

  void _showAppointment() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Fonctionnalité de rendez-vous à implémenter')),
    );
  }

  void _showContact() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Fonctionnalité de contact à implémenter')),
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

  void _showSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Paramètres à implémenter')),
    );
  }
}