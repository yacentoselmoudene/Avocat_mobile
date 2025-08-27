import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'navBar.dart';

class CalendrierScreen extends StatefulWidget {
  @override
  _CalendrierScreenState createState() => _CalendrierScreenState();
}

class _CalendrierScreenState extends State<CalendrierScreen> {
  final ApiService api = ApiService();
  bool isLoading = true;
  List<Map<String, dynamic>> events = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() { isLoading = true; });
    try {
      // Profil pour récupérer l'id client
      final profile = await api.fetchClientProfile();
      final int? clientId = (profile is Map && profile['idclient'] != null)
          ? (profile['idclient'] as int?)
          : null;

      List<dynamic> audiences = [];
      if (clientId != null) {
        // Audiences réelles filtrées par client
        audiences = await api.fetchAudiencesPourClient(clientId, futureOnly: false);
      }

      final List<Map<String, dynamic>> builtEvents = [];
      final now = DateTime.now();

      for (final a in audiences) {
        try {
          final String dateStr = (a['dateaudience'] ?? '').toString();
          if (dateStr.isEmpty) continue;
          DateTime date = DateTime.parse(dateStr);

          final String? heureStr = a['heureaudience']?.toString();
          if (heureStr != null && heureStr.isNotEmpty) {
            final parts = heureStr.split(':');
            if (parts.length >= 2) {
              final h = int.tryParse(parts[0]) ?? 0;
              final m = int.tryParse(parts[1]) ?? 0;
              date = DateTime(date.year, date.month, date.day, h, m);
            }
          }

          // use  nouveaux champs
          final String type = a['type_rendez_vous'] ?? 'AUDIENCE';
          final String titre = a['titre'] ?? _getDefaultTitre(type, a);
          final String lieu = a['lieu'] ?? _getDefaultLieu(type, a);
          final String statut = a['statut'] ?? 'PLANIFIE';

          builtEvents.add({
            'type': type.toLowerCase(),
            'titre': titre,
            'date': date,
            'heure': heureStr ?? '',
            'lieu': lieu,
            'statut': statut,
            'description': a['description'] ?? '',
          });
        } catch (_) {
          // ignore entrée invalide
        }
      }

      builtEvents.sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));

      setState(() {
        events = builtEvents;
        isLoading = false;
      });
    } catch (e) {
      setState(() { isLoading = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de chargement : $e')),
      );
    }
  }

  String _getDefaultTitre(String type, Map<String, dynamic> a) {
    if (type == 'AUDIENCE') {
      String tribunalName = 'Tribunal';
      final tribunal = a['idtribunal'];
      if (tribunal is Map && tribunal['nomtribunal'] != null) {
        tribunalName = tribunal['nomtribunal'].toString();
      }

      String affaireNum = '';
      final affaire = a['idaffaire'];
      if (affaire is Map && affaire['numero_dossier'] != null) {
        affaireNum = affaire['numero_dossier'].toString();
      }
      return affaireNum.isNotEmpty ? 'Audience - Dossier $affaireNum' : 'Audience - $tribunalName';
    }
    return a['titre'] ?? 'Rendez-vous';
  }

  String _getDefaultLieu(String type, Map<String, dynamic> a) {
    if (type == 'AUDIENCE') {
      final String lieuFromApi = (a['lieu'] ?? '').toString().trim();
      if (lieuFromApi.isNotEmpty) return lieuFromApi;
      final tribunal = a['idtribunal'];
      final String name = (tribunal is Map && tribunal['nomtribunal'] != null)
          ? tribunal['nomtribunal'].toString()
          : '';
      final String addr = (tribunal is Map && tribunal['adressetribunal'] != null)
          ? tribunal['adressetribunal'].toString()
          : '';
      final String composed = [name, addr].where((s) => s.trim().isNotEmpty).join(' - ');
      return composed.isNotEmpty ? composed : 'Tribunal';
    }
    final String other = (a['lieu'] ?? '').toString().trim();
    return other.isNotEmpty ? other : 'Lieu inconnu';
  }

  Color _getEventColor(String type) {
    switch (type) {
      case 'audience':
        return Colors.deepPurple;
      case 'rdv':
        return Colors.blue;
      case 'reunion':
        return Colors.orange;
      case 'courrier':
        return Colors.green;
      case 'visite':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getEventIcon(String type) {
    switch (type) {
      case 'audience':
        return Icons.gavel;
      case 'rdv':
        return Icons.event;
      case 'reunion':
        return Icons.groups;
      case 'courrier':
        return Icons.mail;
      case 'visite':
        return Icons.person;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return navBar(
      currentIndex: 3,
      child: Scaffold(
        backgroundColor: Colors.blue[50],
        appBar: AppBar(
          title: Text('Calendrier'),
          titleTextStyle: TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.bold, fontSize: 20),
          automaticallyImplyLeading: true,
          iconTheme: IconThemeData(color: Color(0xFFF59E0B)),
          backgroundColor: Colors.blue[50],
          elevation: 0,
        ),
        body: isLoading
            ? Center(child: CircularProgressIndicator(color: Color(0xFFF59E0B)))
            : events.isEmpty
                ? Padding(
                    padding: EdgeInsets.all(16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.withOpacity(0.15)),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 4)),
                        ],
                      ),
                      padding: EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.event, size: 56, color: Colors.grey[500]),
                          SizedBox(height: 12),
                          Text('Aucun événement à venir', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.grey[800])),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: loadData,
                    child: ListView.builder(
                      padding: EdgeInsets.all(16),
                      itemCount: events.length,
                      itemBuilder: (context, index) {
                        final event = events[index];
                        final DateTime d = event['date'] as DateTime;
                        final String dateStr = '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
                        final String heure = (event['heure'] ?? '').toString();
                        return Container(
                          margin: EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: _getEventColor(event['type']).withOpacity(0.15)),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 4)),
                            ],
                          ),
                          child: ListTile(
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            leading: CircleAvatar(
                              backgroundColor: _getEventColor(event['type']).withOpacity(0.15),
                              child: Icon(_getEventIcon(event['type']), color: _getEventColor(event['type'])),
                            ),
                            title: Text(event['titre'] ?? 'Rendez-vous', style: TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 2),
                                Text(heure.isNotEmpty ? '$dateStr • $heure' : dateStr),
                                if ((event['lieu'] ?? '').toString().isNotEmpty)
                                  Text('📍 ${event['lieu']}'),
                                if ((event['statut'] ?? '').toString().isNotEmpty)
                                  Text('📋 ${event['statut']}'),
                                if (event['description']?.isNotEmpty == true)
                                  Text('📝 ${event['description']}'),
                              ],
                            ),
                            trailing: Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getEventColor(event['type']).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                (event['type'] ?? 'rdv').toString().toUpperCase(),
                                style: TextStyle(color: _getEventColor(event['type']), fontSize: 10, fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
      ),
    );
  }
} 