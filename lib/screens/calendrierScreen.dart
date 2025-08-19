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
        // Audiences réelles filtrées par client (toutes ou uniquement futures si besoin)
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
          // On peut filtrer futur uniquement si souhaité
          // if (date.isBefore(now)) continue;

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

          builtEvents.add({
            'type': 'audience',
            'titre': affaireNum.isNotEmpty ? 'Audience - Dossier $affaireNum' : 'Audience - $tribunalName',
            'date': date,
            'heure': heureStr ?? '',
            'tribunal': tribunalName,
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

  @override
  Widget build(BuildContext context) {
    return navBar(
      currentIndex: 3,
      child: Scaffold(
        appBar: AppBar(title: Text('Calendrier')),
        body: isLoading
            ? Center(child: CircularProgressIndicator())
            : events.isEmpty
                ? Center(child: Text('Aucun événement à venir'))
                : RefreshIndicator(
                    onRefresh: loadData,
                    child: ListView.builder(
                      itemCount: events.length,
                      itemBuilder: (context, index) {
                        final event = events[index];
                        final DateTime d = event['date'] as DateTime;
                        final String dateStr = '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
                        final String heure = (event['heure'] ?? '').toString();
                        return Card(
                          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: ListTile(
                            leading: Icon(
                              Icons.gavel,
                              color: Colors.deepPurple,
                            ),
                            title: Text(event['titre'] ?? 'Audience'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(heure.isNotEmpty ? '$dateStr à $heure' : dateStr),
                                if ((event['tribunal'] ?? '').toString().isNotEmpty)
                                  Text('Tribunal : ${event['tribunal']}'),
                              ],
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