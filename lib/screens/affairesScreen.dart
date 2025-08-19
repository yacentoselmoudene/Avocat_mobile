import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'navBar.dart';

class AffairesScreen extends StatefulWidget {
  @override
  _AffairesScreenState createState() => _AffairesScreenState();
}

class _AffairesScreenState extends State<AffairesScreen> {
  final ApiService api = ApiService();
  late Future<List<dynamic>> affaires;

  @override
  void initState() {
    super.initState();
    affaires = api.fetchAffaires();
  }

  void _refreshAffaires() {
    setState(() {
      affaires = api.fetchAffaires();
    });
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'Non définie';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }



  @override
  Widget build(BuildContext context) {
    return navBar(
      currentIndex: 1,
      child: Scaffold(
        backgroundColor: Colors.blue[50],
        appBar: AppBar(
          title: Text('Mes affaires'),
          titleTextStyle: TextStyle( color: Color(0xFFF59E0B),
              fontWeight: FontWeight.bold,
              fontSize: 20 ),
          automaticallyImplyLeading: false,
          backgroundColor: Colors.blue[50],
          elevation: 0,
          actions: [
            IconButton(
              icon: Icon(Icons.refresh),
              onPressed: _refreshAffaires,
            ),
          ],
        ),
        body: FutureBuilder<List<dynamic>>(
          future: affaires,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.blue[700]),
                    SizedBox(height: 16),
                    Text('Chargement des affaires...'),
                  ],
                ),
              );
            } else if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red),
                    SizedBox(height: 16),
                    Text(
                      'Erreur lors du chargement',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _refreshAffaires,
                      child: Text('Réessayer'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.folder_open, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'Aucune affaire trouvée',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Vous n\'avez pas encore d\'affaires en cours',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async => _refreshAffaires(),
              child: ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  final affaire = snapshot.data![index];
                  return  Card(
                    margin: EdgeInsets.only(bottom: 16),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Theme( // 🔹 suppression des traits noirs
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          collapsedBackgroundColor: Colors.white,
                          backgroundColor: Colors.grey[50],
                          tilePadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          leading: CircleAvatar(
                            radius: 22,
                            backgroundColor: Colors.blue[600],
                            child: Icon(Icons.gavel, color: Colors.white, size: 22),
                          ),
                          title: Text(
                            'Affaire ${affaire['numero_dossier'] ?? affaire['idaffaire'] ?? 'N/A'}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.blue[900],
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (affaire['client_nom'] != null)
                                Text(
                                  '👤 ${affaire['client_nom']}',
                                  style: TextStyle(color: Colors.grey[700]),
                                ),
                              if (affaire['type_affaire_libelle'] != null)
                                Text(
                                  '⚖️ ${affaire['type_affaire_libelle']}',
                                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                                ),
                            ],
                          ),
                          children: [
                            AnimatedSwitcher( // 🔹 animation fade + slide
                              duration: Duration(milliseconds: 400),
                              transitionBuilder: (child, animation) {
                                final offsetAnimation = Tween<Offset>(
                                  begin: Offset(0.0, 0.1),
                                  end: Offset.zero,
                                ).animate(animation);
                                return FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(position: offsetAnimation, child: child),
                                );
                              },
                              child: Container(
                                key: ValueKey(affaire['idaffaire']), // éviter glitch d’animation
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
                                ),
                                padding: EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildInfoRow('Numéro dossier', affaire['numero_dossier'] ?? 'Non défini'),
                                    _buildInfoRow('Code dossier', affaire['code_dossier'] ?? 'Non défini'),
                                    _buildInfoRow('Année', affaire['annee_dossier'] ?? 'Non définie'),
                                    _buildInfoRow('Date ouverture', _formatDate(affaire['dateouverture'])),
                                    if (affaire['datecloture'] != null)
                                      _buildInfoRow('Date clôture', _formatDate(affaire['datecloture'])),
                                    if (affaire['phase_processus'] != null)
                                      _buildInfoRow('Phase', affaire['phase_processus']),
                                    if (affaire['statut_courant'] != null)
                                      _buildInfoRow('Statut', affaire['statut_courant']),
                                    if (affaire['avocat_demandeur_nom'] != null)
                                      _buildInfoRow('Avocat demandeur', affaire['avocat_demandeur_nom']),
                                    SizedBox(height: 16),
                                    Center(
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          final int affaireId = (affaire['idaffaire'] as int?) ?? int.tryParse('${affaire['idaffaire']}') ?? -1;
                                          Navigator.pushNamed(context, '/etapes', arguments: {'idaffaire': affaireId});
                                        },
                                        icon: Icon(Icons.timeline),
                                        label: Text('Étapes'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Color(0xFFF59E0B),
                                          foregroundColor: Colors.white,
                                          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(30),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );


                },
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}