import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../services/api_service.dart';
import '../config/api_config.dart';
import 'navBar.dart';
import 'package:url_launcher/url_launcher.dart';

class DocumentsScreen extends StatefulWidget {
  final int? affaireId;
  const DocumentsScreen({Key? key, this.affaireId}) : super(key: key);

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  final ApiService api = ApiService();
  late Future<List<dynamic>> _affairesFuture;
  final Map<int, Future<List<dynamic>>> _affaireIdToDocsFuture = {};

  @override
  void initState() {
    super.initState();
    _affairesFuture = api.fetchAffaires();
  }

  Future<void> _openUrl(String? url) async {
    if (url == null || url.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.documentUnavailable)),
      );
      return;
    }
    final uri = Uri.parse(url);
    final success = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.cannotOpenUrl(url))),
      );
    }
  }


  String? _resolveFileUrl(Map<String, dynamic> d) {
    final candidates = [d['fichier'], d['url'], d['file'], d['chemin_fichier'], d['path']];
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
          title: Text(AppLocalizations.of(context)!.myDocuments),
          titleTextStyle: TextStyle( color: Color(0xFFF59E0B),
              fontWeight: FontWeight.bold,
              fontSize: 20 ),
          backgroundColor: Colors.blue[50],
          elevation: 0,
        ),
        body: FutureBuilder<List<dynamic>>(
          future: _affairesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('${AppLocalizations.of(context)!.error}: ${snapshot.error}'));
            }
            final affaires = snapshot.data ?? [];
            if (affaires.isEmpty) {
              return Center(child: Text(AppLocalizations.of(context)!.noCases));
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final affaire = affaires[index];
                final int affaireId = (affaire['idaffaire'] as int?) ?? int.tryParse('${affaire['idaffaire']}') ?? -1;
                final String titre = AppLocalizations.of(context)!.caseTitle((affaire['numero_dossier'] ?? affaireId).toString());
                return  Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent), // 🔹 supprime les traits noirs
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        collapsedBackgroundColor: Colors.white,
                        backgroundColor: Colors.grey[50],
                        title: Text(
                          titre,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        subtitle: affaire['type_affaire_libelle']!= null
                            ? Text('⚖️ ${affaire['type_affaire_libelle']}', style: TextStyle(color: Colors.grey[700]))
                            : null,
                        onExpansionChanged: (expanded) {
                          if (expanded && !_affaireIdToDocsFuture.containsKey(affaireId)) {
                            setState(() {
                              _affaireIdToDocsFuture[affaireId] = api.fetchFichiersAffaire(affaireId);
                            });
                          }
                        },
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 400),
                            transitionBuilder: (child, animation) {
                              final offsetAnimation = Tween<Offset>(
                                begin: const Offset(0.0, 0.1),
                                end: Offset.zero,
                              ).animate(animation);
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(position: offsetAnimation, child: child),
                              );
                            },
                            child: FutureBuilder<List<dynamic>>(
                              key: ValueKey(affaireId), // évite glitch visuel
                              future: _affaireIdToDocsFuture[affaireId] ?? api.fetchFichiersAffaire(affaireId),
                              builder: (context, docsSnap) {
                                if (docsSnap.connectionState == ConnectionState.waiting) {
                                  return const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Center(child: CircularProgressIndicator()),
                                  );
                                }
                                if (docsSnap.hasError) {
                                  return Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Text('Erreur: ${docsSnap.error}'),
                                  );
                                }
                                final docs = docsSnap.data ?? [];
                                if (docs.isEmpty) {
                                  return Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Text(AppLocalizations.of(context)!.noDocs),
                                  );
                                }
                                return ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: docs.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                                  itemBuilder: (context, i) {
                                    final d = docs[i] as Map<String, dynamic>;
                                    final String nom = d['nom_fichier']?.toString() ?? 'Document';
                                    final String type = d['type_fichier']?.toString() ?? '';
                                    final String? url = _resolveFileUrl(d);
                                    return ListTile(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      tileColor: Colors.white,
                                      leading: CircleAvatar(
                                        backgroundColor: Colors.blue.withOpacity(0.15),
                                        child: const Icon(Icons.description_rounded, color: Colors.blue),
                                      ),
                                      title: Text(nom, maxLines: 1, overflow: TextOverflow.ellipsis),
                                      subtitle: Text(type, style: TextStyle(color: Colors.grey[600])),
                                      trailing: IconButton(
                                        icon: const Icon(Icons.open_in_new_rounded),
                                        tooltip: AppLocalizations.of(context)!.openOrDownload,
                                        onPressed: () => _openUrl(url),
                                      ),
                                      onTap: () => _openUrl(url),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );

              },
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemCount: affaires.length,
            );
          },
        ),
      ),
    );
  }
}



