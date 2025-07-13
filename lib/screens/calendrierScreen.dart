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
  List<dynamic> rendezVous = [];
  List<dynamic> audiences = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() { isLoading = true; });
    try {
      rendezVous = [
        {
          'titre': 'Consultation juridique',
          'date': DateTime.now().add(Duration(days: 2)),
          'heure': '14:00',
          'type': 'consultation',
        },
        {
          'titre': 'Audience tribunal',
          'date': DateTime.now().add(Duration(days: 5)),
          'heure': '09:30',
          'type': 'audience',
        },
      ];
      audiences = await api.fetchAudiences();
      setState(() { isLoading = false; });
    } catch (e) {
      setState(() { isLoading = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de chargement : $e')),
      );
    }
  }

  List<Map<String, dynamic>> getAllEvents() {
    final List<Map<String, dynamic>> events = [];
    events.addAll(rendezVous.cast<Map<String, dynamic>>());
    for (var aud in audiences) {
      if (aud['dateAudience'] != null && aud['heureAudience'] != null) {
        events.add({
          'titre': 'Audience',
          'date': DateTime.tryParse(aud['dateAudience']) ?? DateTime.now(),
          'heure': aud['heureAudience'],
          'type': 'audience',
          'tribunal': aud['idTribunal'],
        });
      }
    }
    events.sort((a, b) => a['date'].compareTo(b['date']));
    return events;
  }

  @override
  Widget build(BuildContext context) {
    final events = getAllEvents();
    return MainScaffold(
      currentIndex: 3,
      child: Scaffold(
        appBar: AppBar(title: Text('Calendrier')),
        body: isLoading
            ? Center(child: CircularProgressIndicator())
            : events.isEmpty
                ? Center(child: Text('Aucun événement à venir'))
                : ListView.builder(
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      final event = events[index];
                      return Card(
                        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          leading: Icon(
                            event['type'] == 'audience' ? Icons.gavel : Icons.event,
                            color: event['type'] == 'audience' ? Colors.deepPurple : Colors.blue,
                          ),
                          title: Text(event['titre']),
                          subtitle: Text('${event['date'].day.toString().padLeft(2, '0')}/${event['date'].month.toString().padLeft(2, '0')}/${event['date'].year} à ${event['heure']}'),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
} 