import 'package:avocat/services/auth_service.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../main.dart';
import '../config/api_config.dart';
import 'navBar.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_localizations.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ApiService api = ApiService();
  bool isLoading = true;
  Map<String, dynamic>? profile;

  @override
  void initState() {
    super.initState();
    print('✔️ ProfileScreen: initState appelé');
    loadData();
  }

  void _showLanguagePicker() {
    final String current = (profile?['preferred_language'] ?? 'fr').toString();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context)!.language, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _buildLangTile('Français', 'fr', current == 'fr'),
                _buildLangTile('العربية', 'ar', current == 'ar'),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLangTile(String label, String code, bool selected) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: Icon(code == 'ar' ? Icons.translate : Icons.language, color: const Color(0xFF1E3A8A)),
      title: Text(label),
      trailing: selected ? const Icon(Icons.check, color: Color(0xFF1E3A8A)) : null,
      onTap: () async {
        Navigator.pop(context);
        try {
          await api.updatePreferredLanguage(code);
          appLocale.value = Locale(code);
          setState(() { profile?['preferred_language'] = code; });
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)!.languageUpdated)),
          );
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${AppLocalizations.of(context)!.error}: $e')),
          );
        }
      },
    );
  }

  Future<void> loadData() async {
    print('✔️ ProfileScreen: loadData démarré');
    setState(() { isLoading = true; });
    try {
      print('✔️ ProfileScreen: Appel API fetchClientProfile...');
      final fetchedProfile = await api.fetchClientProfile();
      print('✔️ ProfileScreen: Profil récupéré: $fetchedProfile');
      setState(() {
        profile = fetchedProfile;
        isLoading = false;
      });
      print('✔️ ProfileScreen: setState terminé, isLoading: $isLoading');
    } catch (e) {
      print('✖️ ProfileScreen: Erreur lors du chargement: $e');
      setState(() { isLoading = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppLocalizations.of(context)!.error}: $e')),
      );
    }
  }

  void _showMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: Offset(0, -5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              // Poignée du menu
              Container(
                margin: EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Options du menu
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Color(0xFF1E3A8A).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.language,
                    color: Color(0xFF1E3A8A),
                    size: 24,
                  ),
                ),
                title: Text(
                  'Langue de l\'application',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF374151),
                  ),
                ),
                subtitle: Text(
                  (profile?['preferred_language'] ?? 'fr') == 'ar' ? 'العربية' : 'Français',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showLanguagePicker();
                },
              ),
              
              Divider(height: 1, color: Colors.grey[200]),
              
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Color(0xFFEF4444).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.logout,
                    color: Color(0xFFEF4444),
                    size: 24,
                  ),
                ),
                title: Text(
                  'Déconnexion',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFEF4444),
                  ),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  await AuthService.logout();
                  Navigator.pushReplacementNamed(context, '/login');
                },
              ),
              
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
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
    print('✔️ ProfileScreen: build appelé, isLoading: $isLoading, profile: $profile');
    
    return navBar(
      currentIndex: 0,
      child: Scaffold(
        backgroundColor: Colors.blue[50],
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(
            AppLocalizations.of(context)!.profile,
            style: TextStyle(
              color: Color(0xFFF59E0B),
              fontWeight: FontWeight.w600,
              fontSize: 20,
            ),
          ),

          backgroundColor: Colors.blue[50],
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: Color(0xFFF59E0B)),
          actions: [
            IconButton(
              icon: Icon(Icons.more_vert, size: 28),
              onPressed: () => _showMenu(context),
              tooltip: AppLocalizations.of(context)!.menu,
            ),
          ],
        ),
      body: isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF59E0B)), strokeWidth: 3.0),
                    SizedBox(height: 20),
                    Text(
                      AppLocalizations.of(context)!.loadingProfile,
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
            : profile == null
                ? Padding(
                    padding: EdgeInsets.all(16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.red.withOpacity(0.2)),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: Offset(0, 6)),
                        ],
                      ),
                      padding: EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.error_outline, size: 56, color: Color(0xFFDC2626)),
                          SizedBox(height: 12),
                          Text(AppLocalizations.of(context)!.noProfile, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1F2937))),
                          SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: loadData,
                            child: Text(AppLocalizations.of(context)!.retry),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFFF59E0B),
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Header avec photo de profil
                        _buildProfileHeader(),
                        SizedBox(height: 24),
                        
                        // Informations personnelles
                        _buildPersonalInfo(),
                        SizedBox(height: 24),
                        
                        // Informations de contact
                        _buildContactInfo(),
                        SizedBox(height: 24),
                        
                        // Adresses
                        _buildAddressInfo(),
                        SizedBox(height: 24),
                        
                        // Section contrat si disponible
                        if (profile != null && profile!['contrat'] != null) ...[
                          _buildContractSection(),
                          SizedBox(height: 24),
                        ],
                        
                        // Espace en bas pour la navbar
                        SizedBox(height: 20),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final String fullName = profile != null && profile!['nomclient'] != null
        ? ('${profile!['prenomclient'] ?? ''} ${profile!['nomclient'] ?? ''}').trim()
        : '';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.14)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.withOpacity(0.2)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: Offset(0, 4)),
                  ],
                ),
                child: Icon(Icons.person, size: 34, color: Color(0xFF1E40AF)),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (fullName.isNotEmpty)
                      Text(
                        fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1F2937)),
                      ),
                    SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Color(0xFFF59E0B).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.badge, size: 14, color: Color(0xFFF59E0B)),
                              SizedBox(width: 6),
                              Text(
                                profile != null ? (profile!['type_client'] ?? AppLocalizations.of(context)!.notDefined) : AppLocalizations.of(context)!.notDefined,
                                style: TextStyle(color: Color(0xFF8A5400), fontWeight: FontWeight.w700, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: _showLanguagePicker,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    backgroundColor: Color(0xFF1E40AF).withOpacity(0.08),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.language, color: Color(0xFF1E40AF)),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          AppLocalizations.of(context)!.language,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Color(0xFF1E40AF), fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: TextButton(
                  onPressed: () async { await AuthService.logout(); if (!mounted) return; Navigator.pushReplacementNamed(context, '/login'); },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    backgroundColor: Color(0xFFDC2626).withOpacity(0.08),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.logout, color: Color(0xFFDC2626)),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          AppLocalizations.of(context)!.logout,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfo() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            offset: Offset(0, 8),
          ),
        ],
        border: Border.all(color: Colors.indigo.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre de la section
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Color(0xFF1E40AF).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.person_outline,
                  color: Color(0xFF1E40AF),
                  size: 24,
                ),
              ),
              SizedBox(width: 16),
              Text(
                AppLocalizations.of(context)!.personalInfo,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          SizedBox(height: 24),
          
          // Informations
          if (profile != null) ...[
            _buildInfoRow(AppLocalizations.of(context)!.lastName, profile!['nomclient'] ?? AppLocalizations.of(context)!.notProvided, Icons.person),
            SizedBox(height: 16),
            _buildInfoRow(AppLocalizations.of(context)!.firstName, profile!['prenomclient'] ?? AppLocalizations.of(context)!.notProvided, Icons.person_outline),
            SizedBox(height: 16),
            _buildInfoRow(AppLocalizations.of(context)!.username, profile!['username'] ?? AppLocalizations.of(context)!.notProvided, Icons.account_circle),
          ] else ...[
            _buildInfoRow(AppLocalizations.of(context)!.lastName, AppLocalizations.of(context)!.notProvided, Icons.person),
            SizedBox(height: 16),
            _buildInfoRow(AppLocalizations.of(context)!.firstName, AppLocalizations.of(context)!.notProvided, Icons.person_outline),
            SizedBox(height: 16),
            _buildInfoRow(AppLocalizations.of(context)!.username, AppLocalizations.of(context)!.notProvided, Icons.account_circle),
          ],
        ],
      ),
    );
  }

  Widget _buildContactInfo() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            offset: Offset(0, 8),
          ),
        ],
        border: Border.all(color: Color(0xFFF59E0B).withOpacity(0.12)),
      ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
          // Titre de la section
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Color(0xFFF59E0B).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.contact_phone,
                  color: Color(0xFFF59E0B),
                  size: 24,
                ),
              ),
              SizedBox(width: 16),
              Text(
                AppLocalizations.of(context)!.contactInfo,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          SizedBox(height: 24),
          
          // Informations de contact
                  if (profile != null) ...[
            _buildInfoRow(AppLocalizations.of(context)!.email, profile!['email'] ?? AppLocalizations.of(context)!.notProvided, Icons.email),
            SizedBox(height: 16),
            _buildInfoRow(AppLocalizations.of(context)!.phone1, profile!['numtel1'] ?? AppLocalizations.of(context)!.notProvided, Icons.phone),
            if (profile!['numtel2'] != null && profile!['numtel2'].toString().isNotEmpty) ...[
              SizedBox(height: 16),
              _buildInfoRow(AppLocalizations.of(context)!.phone2, profile!['numtel2'], Icons.phone_android),
            ],
          ] else ...[
            _buildInfoRow(AppLocalizations.of(context)!.email, AppLocalizations.of(context)!.notProvided, Icons.email),
            SizedBox(height: 16),
            _buildInfoRow(AppLocalizations.of(context)!.phone1, AppLocalizations.of(context)!.notProvided, Icons.phone),
          ],
        ],
      ),
    );
  }

  Widget _buildAddressInfo() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            offset: Offset(0, 8),
          ),
        ],
        border: Border.all(color: Color(0xFF10B981).withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre de la section
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Color(0xFF10B981).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.location_on,
                  color: Color(0xFF10B981),
                  size: 24,
                ),
              ),
              SizedBox(width: 16),
              Text(
                AppLocalizations.of(context)!.addresses,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          SizedBox(height: 24),

          // Adresses
          if (profile != null) ...[
            _buildInfoRow(AppLocalizations.of(context)!.mainAddress, profile!['adresse1'] ?? AppLocalizations.of(context)!.notProvided, Icons.home),
            if (profile!['adresse2'] != null && profile!['adresse2'].toString().isNotEmpty) ...[
                    SizedBox(height: 16),
              _buildInfoRow(AppLocalizations.of(context)!.secondaryAddress, profile!['adresse2'], Icons.home_work),
            ],
          ] else ...[
            _buildInfoRow(AppLocalizations.of(context)!.mainAddress, AppLocalizations.of(context)!.notProvided, Icons.home),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Color(0xFFF59E0B).withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Color(0xFFF59E0B), size: 20),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Color(0xFFF59E0B).withOpacity(0.10),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF9A6700),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  color: Color(0xFF1F2937),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContractSection() {
    final contrat = profile!['contrat'];
    final String nom = contrat['nom_fichier']?.toString() ?? AppLocalizations.of(context)!.contract;
    final String? url = _resolveFileUrl(contrat);
    
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre de la section
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Color(0xFFF59E0B).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.description,
                  color: Color(0xFFF59E0B),
                  size: 24,
                ),
              ),
              SizedBox(width: 16),
              Text(
                AppLocalizations.of(context)!.contract,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          SizedBox(height: 24),
          
          // Détails du contrat
          InkWell(
            onTap: () => _openUrl(url),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFFF59E0B).withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Color(0xFFF59E0B).withOpacity(0.25),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nom,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        SizedBox(height: 8),
                       /* Text(
                          'Contrat #${contrat['idcontrat'] ?? ''}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B7280),
                          ),
                        ),*/
                        if (contrat['montant'] != null) ...[
                          SizedBox(height: 4),
                          Text(
                            'Montant: ${contrat['montant']}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Color(0xFFF59E0B),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: Icon(Icons.open_in_new_rounded, color: Colors.white),
                      onPressed: () => _openUrl(url),
                      tooltip: AppLocalizations.of(context)!.openOrDownload,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Container(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () async {
          await AuthService.logout();
          Navigator.pushReplacementNamed(context, '/login');
          },

        label: Text(
          AppLocalizations.of(context)!.logout,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFFEF4444),
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          shadowColor: Color(0xFFEF4444).withOpacity(0.3),
              ),
            ),
    );
  }
} 