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
      appBar: AppBar(
        title: Text('Audiences'),
        titleTextStyle: TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.bold, fontSize: 20),
        iconTheme: IconThemeData(color: Color(0xFFF59E0B)),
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
                        Icon(Icons.gavel, size: 56, color: Colors.grey[500]),
                        SizedBox(height: 12),
                        Text('Aucune affaire trouvée', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.grey[800])),
                      ],
                    ),
                  ),
                )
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

                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.deepPurple.withOpacity(0.15)),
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
                                titre,
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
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
                                        child: Center(child: CircularProgressIndicator(color: Colors.deepPurple)),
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

    // Prefer explicit lieu, fallback to tribunal name/address
    final tribunal = audience['idtribunal'];
    final String tribunalName = tribunal is Map && tribunal['nomtribunal'] != null
        ? tribunal['nomtribunal'].toString()
        : '';
    final String? tribunalAddress = tribunal is Map && tribunal['adressetribunal'] != null
        ? tribunal['adressetribunal'].toString()
        : null;
    final String lieuFromApi = (audience['lieu'] ?? '').toString().trim();
    final String composed = [tribunalName, tribunalAddress ?? '']
        .where((s) => s.trim().isNotEmpty)
        .join(' - ');
    final String lieu = lieuFromApi.isNotEmpty ? lieuFromApi : composed;

    final String? remarques = audience['remarques']?.toString();
    final String? statut = audience['statut']?.toString();

    //  date/time
    String titleLine = 'Le $date';
    try {
      final d = DateTime.parse(date);
      final hhmm = (heure != null && heure.isNotEmpty)
          ? (heure.split(':').take(2).join(':'))
          : null;
      titleLine = 'Le ${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      if (hhmm != null) titleLine += ' • $hhmm';
    } catch (_) {
      if (heure != null && heure.isNotEmpty) titleLine += ' • $heure';
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.deepPurple.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: Colors.deepPurple.withOpacity(0.15),
              child: Icon(Icons.gavel, color: Colors.deepPurple),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          titleLine,
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.grey[900]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (statut != null && statut.isNotEmpty) ...[
                        SizedBox(width: 8),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _statusColor(statut).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            statut,
                            style: TextStyle(color: _statusColor(statut), fontSize: 10, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (lieu.trim().isNotEmpty) ...[
                    SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.place, size: 14, color: Colors.redAccent),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            lieu,
                            style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (remarques != null && remarques.isNotEmpty) ...[
                    SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.notes, size: 14, color: Colors.grey[600]),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Remarques : $remarques',
                            style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String statut) {
    switch (statut.toUpperCase()) {
      case 'CONFIRME':
        return Colors.green;
      case 'PLANIFIE':
        return Colors.blue;
      case 'ANNULE':
        return Colors.red;
      case 'TERMINE':
        return Colors.grey;
      case 'REPORTE':
        return Colors.orange;
      default:
        return Colors.blueGrey;
    }
  }
} 