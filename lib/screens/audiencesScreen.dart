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
  final Map<int, Future<List<dynamic>>> _audiencesByAffaireFuture = {};

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() { isLoading = true; });
    try {
      final fetchedAffaires = await api.fetchAffaires();
      setState(() {
        affaires = fetchedAffaires;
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
      backgroundColor: Colors.blue[50],
      appBar: AppBar(title: Text('Audiences'),
          titleTextStyle: TextStyle( color: Color(0xFFF59E0B),
        fontWeight: FontWeight.bold,
        fontSize: 20 ),
        iconTheme: IconThemeData(
          color: Color(0xFFF59E0B),
        ),
    backgroundColor: Colors.blue[50],
    elevation: 0,),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : affaires.isEmpty
              ? Center(child: Text('Aucune affaire trouvée'))
              : RefreshIndicator(
                  onRefresh: loadData,
                  child: ListView.separated(
                    padding: EdgeInsets.all(16),
                  itemCount: affaires.length,
                    separatorBuilder: (_, __) => SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final affaire = affaires[index];
                      final int affaireId = (affaire['idaffaire'] as int?) ?? int.tryParse('${affaire['idaffaire']}') ?? -1;
                      final String titre = _buildAffaireTitle(affaire);
                      final String sousTitre = _buildAffaireSubtitle(affaire);

                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Theme(
                            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              collapsedBackgroundColor: Colors.white,
                              backgroundColor: Colors.grey[50],
                              title: Text(
                                titre,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              subtitle: Text(
                                sousTitre,
                                style: TextStyle(color: Colors.grey[700], fontSize: 14),
                              ),
                              onExpansionChanged: (expanded) {
                                if (expanded && !_audiencesByAffaireFuture.containsKey(affaireId)) {
                                  setState(() {
                                    _audiencesByAffaireFuture[affaireId] = api.fetchAudiencesPourAffaire(affaireId, futureOnly: false);
                                  });
                                }
                              },
                              children: [
                                FutureBuilder<List<dynamic>>(
                                  future: _audiencesByAffaireFuture[affaireId] ?? api.fetchAudiencesPourAffaire(affaireId, futureOnly: false),
                                  builder: (context, snap) {
                                    if (snap.connectionState == ConnectionState.waiting) {
                                      return Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Center(child: CircularProgressIndicator()),
                                      );
                                    }
                                    if (snap.hasError) {
                                      return Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Text('Erreur: ${snap.error}'),
                                      );
                                    }
                                    final data = snap.data ?? [];
                                    if (data.isEmpty) {
                                      return Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Text('Aucune audience pour cette affaire'),
                                      );
                                    }
                                    return ListView.separated(
                                      shrinkWrap: true,
                                      physics: NeverScrollableScrollPhysics(),
                                      itemCount: data.length,
                                      separatorBuilder: (_, __) => SizedBox(height: 8),
                                      itemBuilder: (context, i) {
                                        final a = data[i] as Map<String, dynamic>;
                                        return _buildAudienceTile(a);
                                      },
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  String _buildAffaireTitle(Map<String, dynamic> affaire) {
    final numero = affaire['numero_dossier'] ?? 'N/A';
    final code = affaire['code_dossier'] ?? '';
    final annee = affaire['annee_dossier'] ?? '';
    if (code.isNotEmpty && annee.isNotEmpty) return '$numero/$code/$annee';
    return numero.toString();
  }

  String _buildAffaireSubtitle(Map<String, dynamic> affaire) {
    final type = affaire['type_affaire_libelle'] ?? 'Type non défini';
    final client = affaire['client_nom'] ?? '';
    if (client.isNotEmpty) return '⚖️ $type • $client';
    return '⚖️ $type';
  }

  Widget _buildAudienceTile(Map<String, dynamic> audience) {
    final String date = (audience['dateaudience'] ?? '').toString();
    final String? heure = audience['heureaudience']?.toString();
    final tribunal = audience['idtribunal'];
    final String tribunalName = tribunal is Map && tribunal['nomtribunal'] != null
        ? tribunal['nomtribunal'].toString()
        : 'Tribunal';
    final String? tribunalAddress = tribunal is Map && tribunal['adressetribunal'] != null
        ? tribunal['adressetribunal'].toString()
        : null;
    final String? remarques = audience['remarques']?.toString();

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.deepPurple.withOpacity(0.15),
        child: Icon(Icons.gavel, color: Colors.deepPurple),
      ),
      title: Text(
        heure != null && heure.isNotEmpty ? 'Le $date à $heure' : 'Le $date',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tribunal : $tribunalName'),
          if (tribunalAddress != null && tribunalAddress.isNotEmpty)
            Text('Adresse : $tribunalAddress'),
          if (remarques != null && remarques.isNotEmpty)
            Text('Remarques : $remarques'),
        ],
      ),
    );
  }
} 