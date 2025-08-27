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
  int? _affaireId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      _affaireId = args != null ? (args['idaffaire'] as int?) : null;
    loadData();
    });
  }

  Future<void> loadData() async {
    setState(() { isLoading = true; });
    try {
      // Charger les affaires
      final fetchedAffaires = await api.fetchAffaires();
      
      // Charger les étapes
      List<dynamic> fetchedEtapes;
      if (_affaireId != null) {
        fetchedEtapes = await api.fetchEtapesPourAffaire(_affaireId!);
        // Debug: afficher les données reçues
        print('🔍 DEBUG: Étapes reçues pour affaire $_affaireId:');
        for (int i = 0; i < fetchedEtapes.length; i++) {
          final etape = fetchedEtapes[i];
          print('  Étape $i:');
          print('    idetape: ${etape['idetape']}');
          print('    type_libelle: ${etape['type_libelle']}');
          print('    idtypeetape: ${etape['idtypeetape']}');
          print('    ordre_etape: ${etape['ordre_etape']}');
          print('    etat: ${etape['etat']}');
          print('    datedebut: ${etape['datedebut']}');
          print('    datefin: ${etape['datefin']}');
          print('    observations: ${etape['observations']}');
          print('    ---');
        }
      } else {
        // Si pas d'affaire spécifique charger toutes les étapes
        fetchedEtapes = await api.fetchEtapesJudiciaires();
      }
      
      // Filtrer les affaires si une affaire spécifique est demandée
      List<dynamic> filteredAffaires;
      if (_affaireId != null) {
        filteredAffaires = fetchedAffaires.where((a) {
          final id = (a['idaffaire'] as int?) ?? int.tryParse('${a['idaffaire']}');
          return id == _affaireId;
        }).toList();
      } else {
        filteredAffaires = fetchedAffaires;
      }
      
      // Trier les étapes par ordre
      fetchedEtapes.sort((a, b) => (a['ordre_etape'] ?? 0).compareTo(b['ordre_etape'] ?? 0));

      setState(() {
        affaires = filteredAffaires;
        etapes = fetchedEtapes;
        isLoading = false;
      });
    } catch (e) {
      setState(() { isLoading = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de chargement des étapes : $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: Text(_affaireId != null ? 'Étapes de l\'affaire $_affaireId' : 'suivre les étapes'),
        titleTextStyle: TextStyle(
          color: Color(0xFFF59E0B),
          fontWeight: FontWeight.bold,
          fontSize: 20
        ),
        iconTheme: IconThemeData(
          color: Color(0xFFF59E0B),
        ),
        backgroundColor: Colors.blue[50],
        elevation: 0,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: Color(0xFFF59E0B)))
          : affaires.isEmpty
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
                        Icon(Icons.folder_open, size: 56, color: Colors.grey[500]),
                        SizedBox(height: 12),
                        Text('Aucune affaire trouvée', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.grey[800])),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadData,
                  child: ListView.builder(
                    padding: EdgeInsets.all(16),
                  itemCount: affaires.length,
                  itemBuilder: (context, index) {
                    final affaire = affaires[index];
                      return _buildAffaireExpansionTile(affaire);
                    },
                  ),
                ),
    );
  }

  Widget _buildAffaireExpansionTile(dynamic affaire) {
    // Informations principales pour identifier l'affaire
    final String numeroDossier = affaire['numero_dossier'] ?? 'N/A';
    final String codeDossier = affaire['code_dossier'] ?? '';
    final String anneeDossier = affaire['annee_dossier'] ?? '';
    final String typeAffaire = affaire['type_affaire_libelle'] ?? 'Type non défini';
    final String clientNom = affaire['client_nom'] ?? 'Client non défini';
    final String statutCourant = affaire['statut_courant'] ?? 'Statut non défini';
    final String dateOuverture = affaire['dateouverture'] ?? '';
    
    //  le titre principal
    String titrePrincipal = numeroDossier;
    if (codeDossier.isNotEmpty && anneeDossier.isNotEmpty) {
      titrePrincipal = '$numeroDossier/$codeDossier/$anneeDossier';
    }
    
    //  le sous-titre informatif
    String sousTitre = '⚖️ $typeAffaire';
    if (clientNom != 'Client non défini') {
      sousTitre += ' • $clientNom';
    }
    
    final int affaireId = (affaire['idaffaire'] as int?) ?? int.tryParse('${affaire['idaffaire']}') ?? -1;
    
    // Filtrer les étapes pour cette affaire spécifique
    final List<dynamic> etapeList = etapes.where((etape) {
      final etapeAffaireId = etape['idaffaire'];
      if (etapeAffaireId is Map) {
        return (etapeAffaireId['idaffaire'] as int?) == affaireId;
      }
      if (etapeAffaireId is int) {
        return etapeAffaireId == affaireId;
      }
      return false;
    }).toList();

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.indigo.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            collapsedBackgroundColor: Colors.white,
            backgroundColor: Colors.grey[50],
            title: Text(
              titrePrincipal,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
                Text(
                  sousTitre,
                  style: TextStyle(color: Colors.grey[700], fontSize: 14),
                ),
                SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 12, color: Colors.grey[600]),
                    SizedBox(width: 4),
                    Text(
                      'Ouvert le: ${_formatDate(dateOuverture)}',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    SizedBox(width: 12),
                    Icon(Icons.info_outline, size: 12, color: Colors.grey[600]),
                    SizedBox(width: 4),
                    Text(
                      statutCourant,
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
            children: etapeList.isEmpty
                ? [ListTile(title: Text('Aucune étape pour cette affaire'))]
                : etapeList.map((etape) => _buildEtapeCard(etape)).toList(),
          ),
        ),
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'Date non définie';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  Widget _buildEtapeCard(dynamic etape) {
    // Fallback robuste pour le libellé
    String libelle = 'Étape';
    if (etape['type_libelle'] != null && etape['type_libelle'].toString().isNotEmpty) {
      libelle = etape['type_libelle'];
    } else if (etape['idtypeetape'] is Map && etape['idtypeetape']['libelletypeetape'] != null) {
      libelle = etape['idtypeetape']['libelletypeetape'];
    } else if (etape['ordre_etape'] != null) {
      libelle = 'Étape ${etape['ordre_etape']}';
    } else if (etape['idetape'] != null) {
      libelle = 'Étape ${etape['idetape']}';
    }
    
    final String statut = etape['etat'] ?? 'Inconnu';
    final String dateDebut = etape['datedebut'] ?? 'Non définie';
    final String dateFin = etape['datefin'] ?? '-';
    final String observations = etape['observations'] ?? '';

    Color statusColor;
    switch (statut) {
      case 'Terminé':
        statusColor = Colors.green;
        break;
      case 'En cours':
        statusColor = Colors.orange;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    libelle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.indigo[800],
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    statut,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.play_arrow, size: 14, color: Colors.grey[600]),
                SizedBox(width: 4),
                Text('Début: $dateDebut', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                SizedBox(width: 12),
                Icon(Icons.stop, size: 14, color: Colors.grey[600]),
                SizedBox(width: 4),
                Text('Fin: $dateFin', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
              ],
            ),
            if (observations.isNotEmpty && observations != 'Aucune observation.') ...[
              SizedBox(height: 6),
              Text('Observations', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[800])),
              Text(observations, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            ],
          ],
        ),
      ),
    );
  }
} 