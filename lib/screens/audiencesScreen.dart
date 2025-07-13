import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AudiencesScreen extends StatefulWidget {
  @override
  _AudiencesScreenState createState() => _AudiencesScreenState();
}

class _AudiencesScreenState extends State<AudiencesScreen> {
  final ApiService api = ApiService();
  bool isLoading = true;
  List<dynamic> affaires = [];
  List<dynamic> audiences = [];
  List<dynamic> tribunaux = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() { isLoading = true; });
    try {
      final fetchedAffaires = await api.fetchAffaires();
      final fetchedAudiences = await api.fetchAudiences();
      final fetchedTribunaux = await api.fetchTribunaux();
      setState(() {
        affaires = fetchedAffaires;
        audiences = fetchedAudiences;
        tribunaux = fetchedTribunaux;
        isLoading = false;
      });
    } catch (e) {
      setState(() { isLoading = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de chargement : $e')),
      );
    }
  }

  String _getTribunalName(dynamic idTribunal) {
    final tribunal = tribunaux.firstWhere(
      (t) => t['idTribunal'] == idTribunal,
      orElse: () => null,
    );
    return tribunal != null ? (tribunal['nomTribunal'] ?? 'Tribunal') : 'Tribunal';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Audiences')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : affaires.isEmpty
              ? Center(child: Text('Aucune affaire trouvée'))
              : ListView.builder(
                  itemCount: affaires.length,
                  itemBuilder: (context, index) {
                    final affaire = affaires[index];
                    final audiencesAffaire = audiences.where((a) => a['idAffaire'] == affaire['idAffaire']).toList();
                    return ExpansionTile(
                      title: Text('Affaire : ${affaire['idAffaire'] ?? ''}'),
                      subtitle: Text('Type : ${affaire['idTypeAffaire'] ?? ''}'),
                      children: audiencesAffaire.isEmpty
                          ? [ListTile(title: Text('Aucune audience pour cette affaire'))]
                          : audiencesAffaire.map((aud) => _buildAudienceTile(aud)).toList(),
                    );
                  },
                ),
    );
  }

  Widget _buildAudienceTile(dynamic audience) {
    return ListTile(
      leading: Icon(Icons.gavel, color: Colors.deepPurple),
      title: Text('Audience le ${audience['dateAudience'] ?? ''} à ${audience['heureAudience'] ?? ''}'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tribunal : ${_getTribunalName(audience['idTribunal'])}'),
          if (audience['statutAudience'] != null) Text('Statut : ${audience['statutAudience']}'),
          if (audience['description'] != null) Text('Description : ${audience['description']}'),
        ],
      ),
    );
  }
} 