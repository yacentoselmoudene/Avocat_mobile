import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../config/api_config.dart';
import 'navBar.dart';
import 'package:url_launcher/url_launcher.dart';

class ContratsScreen extends StatefulWidget {
  @override
  _ContratsScreenState createState() => _ContratsScreenState();
}

class _ContratsScreenState extends State<ContratsScreen> {
  final ApiService api = ApiService();
  bool isLoading = true;
  List<dynamic> contrats = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() { isLoading = true; });
    try {
      final fetchedContrats = await api.fetchContrats();
      setState(() {
        contrats = fetchedContrats;
        isLoading = false;
      });
    } catch (e) {
      setState(() { isLoading = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de chargement : $e')),
      );
    }
  }

  Future<void> _openUrl(String? url) async {
    if (url == null || url.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contrat indisponible (URL vide)')),
      );
      return;
    }
    final uri = Uri.parse(url);
    final success = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Impossible d\'ouvrir l\'URL: $url')),
      );
    }
  }

  String? _resolveFileUrl(Map<String, dynamic> contrat) {
    final candidates = [contrat['fichier'], contrat['url'], contrat['file'], contrat['chemin_fichier'], contrat['path']];
    String raw = '';
    for (final c in candidates) {
      final s = (c ?? '').toString().trim();
      if (s.isNotEmpty && s != '/' && s != ApiConfig.baseUrl) {
        raw = s;
        break;
      }
    }
    if (raw.isEmpty) return null;
    if (raw.startsWith('http')) return raw;
    if (raw.startsWith('/')) return '${ApiConfig.baseUrl}$raw';
    return '${ApiConfig.baseUrl}/$raw';
  }

  @override
  Widget build(BuildContext context) {
    return navBar(
      currentIndex: 0,
      child: Scaffold(
        backgroundColor: Colors.blue[50],
        appBar: AppBar(
          title: Text('Mes contrats'),
          titleTextStyle: TextStyle(
            color: Color(0xFFF59E0B),
            fontWeight: FontWeight.bold,
            fontSize: 20
          ),
          backgroundColor: Colors.blue[50],
          elevation: 0,
          actions: [
            IconButton(
              icon: Icon(Icons.refresh, color: Color(0xFFF59E0B)),
              onPressed: loadData,
            ),
          ],
        ),
        body: isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Color(0xFFF59E0B)),
                    SizedBox(height: 16),
                    Text('Chargement des contrats...', style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w600)),
                  ],
                ),
              )
            : contrats.isEmpty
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
                          Icon(Icons.description_outlined, size: 56, color: Colors.grey[500]),
                          SizedBox(height: 12),
                          Text('Aucun contrat trouvé', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.grey[800])),
                          SizedBox(height: 6),
                          Text('Les contrats apparaîtront ici pour les clients de type société', style: TextStyle(color: Colors.grey[600])),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: loadData,
                    child: ListView.separated(
                      padding: EdgeInsets.all(16),
                      itemCount: contrats.length,
                      separatorBuilder: (_, __) => SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final contrat = contrats[index];
                        final String nom = contrat['nom_fichier']?.toString() ?? 'Contrat';
                        final String? url = _resolveFileUrl(contrat);
                        
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.brown.withOpacity(0.15)),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 4)),
                            ],
                          ),
                          child: ListTile(
                            contentPadding: EdgeInsets.all(16),
                            leading: CircleAvatar(
                              backgroundColor: Colors.brown.withOpacity(0.15),
                              child: Icon(Icons.description_rounded, color: Colors.brown),
                            ),
                            title: Text(
                              nom,
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 4),
                                Text('Contrat #${contrat['idcontrat'] ?? ''}', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                                if (contrat['dateContrat'] != null) ...[
                                  SizedBox(height: 2),
                                  Text('Date : ${contrat['dateContrat']}', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                                ],
                              ],
                            ),
                            trailing: IconButton(
                              icon: Icon(Icons.open_in_new_rounded, color: Colors.brown),
                              tooltip: 'Ouvrir / Télécharger',
                              onPressed: () => _openUrl(url),
                            ),
                            onTap: () => _openUrl(url),
                          ),
                        );
                      },
                    ),
                  ),
      ),
    );
  }
} 