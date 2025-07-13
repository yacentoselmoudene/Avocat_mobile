import 'package:flutter/material.dart';
import '../services/api_service.dart';

class EtapesJudiciairesScreen extends StatefulWidget {
  @override
  _EtapesJudiciairesScreenState createState() => _EtapesJudiciairesScreenState();
}

class _EtapesJudiciairesScreenState extends State<EtapesJudiciairesScreen> {
  final ApiService api = ApiService();
  bool isLoading = true;
  List<dynamic> affaires = [];
  List<dynamic> etapes = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() { isLoading = true; });
    try {
      final fetchedAffaires = await api.fetchAffaires();
      final fetchedEtapes = await api.fetchEtapesJudiciaires();
      setState(() {
        affaires = fetchedAffaires;
        etapes = fetchedEtapes;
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
    return Scaffold(
      appBar: AppBar(title: Text('Étapes judiciaires')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : affaires.isEmpty
              ? Center(child: Text('Aucune affaire trouvée'))
              : ListView.builder(
                  itemCount: affaires.length,
                  itemBuilder: (context, index) {
                    final affaire = affaires[index];
                    final etapesAffaire = etapes.where((e) => e['idAffaire'] == affaire['idAffaire']).toList();
                    return ExpansionTile(
                      title: Text('Affaire : ${affaire['idAffaire'] ?? ''}'),
                      subtitle: Text('Type : ${affaire['idTypeAffaire'] ?? ''}'),
                      children: etapesAffaire.isEmpty
                          ? [ListTile(title: Text('Aucune étape pour cette affaire'))]
                          : etapesAffaire.map((etape) => _buildEtapeTile(etape)).toList(),
                    );
                  },
                ),
    );
  }

  Widget _buildEtapeTile(dynamic etape) {
    return ListTile(
      leading: Icon(Icons.timeline, color: _getStatusColor(etape['statutEtape'])),
      title: Text(etape['nomEtape'] ?? 'Étape'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Statut : ${etape['statutEtape'] ?? 'Inconnu'}'),
          if (etape['dateEtape'] != null) Text('Date : ${etape['dateEtape']}'),
          if (etape['description'] != null) Text('Description : ${etape['description']}'),
        ],
      ),
    );
  }

  Color _getStatusColor(String? statut) {
    switch (statut) {
      case 'Terminé':
        return Colors.green;
      case 'En cours':
        return Colors.orange;
      case 'À venir':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
} 