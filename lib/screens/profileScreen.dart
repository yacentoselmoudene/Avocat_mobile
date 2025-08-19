import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'navBar.dart';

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
        SnackBar(content: Text('Erreur de chargement : $e')),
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
                    Icons.settings,
                    color: Color(0xFF1E3A8A),
                    size: 24,
                  ),
                ),
                title: Text(
                  'Paramètres',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF374151),
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('preferences de langue ...'),
                      backgroundColor: Color(0xFF1E3A8A),
                    ),
                  );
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
            'Mon Profil',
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
              tooltip: 'Menu',
            ),
          ],
        ),
      body: isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1E40AF)),
                      strokeWidth: 3.0,
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Chargement du profil...',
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
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 64, color: Color(0xFFDC2626)),
                        SizedBox(height: 16),
                        Text(
                          'Aucun profil trouvé',
                          style: TextStyle(
                            fontSize: 18,
                            color: Color(0xFF1F2937),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: loadData,
                          child: Text('Réessayer'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF1E40AF),
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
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
    return Container(
      width: double.infinity,
              padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E40AF), Color(0xFF3B82F6), Color(0xFF60A5FA), Color(0xFF93C5FD)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF1E40AF).withOpacity(0.25),
            blurRadius: 25,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          // Photo de profil
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 25,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Icon(
              Icons.person,
              size: 50,
              color: Color(0xFF1E40AF),
            ),
          ),
          SizedBox(height: 20),
          
          // Nom complet du client
          if (profile != null && profile!['nomclient'] != null)
            Text(
              '${profile!['prenomclient'] ?? ''} ${profile!['nomclient'] ?? ''}'.trim(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          
          SizedBox(height: 8),
          
          // Statut et type de client
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Client',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(width: 12),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Color(0xFFF59E0B).withOpacity(0.35),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  profile!['type_client'] ?? 'Non défini',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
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
                'Informations Personnelles',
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
            _buildInfoRow('Nom', profile!['nomclient'] ?? 'Non renseigné', Icons.person),
            SizedBox(height: 16),
            _buildInfoRow('Prénom', profile!['prenomclient'] ?? 'Non renseigné', Icons.person_outline),
            SizedBox(height: 16),
            _buildInfoRow('Nom d\'utilisateur', profile!['username'] ?? 'Non renseigné', Icons.account_circle),
          ] else ...[
            _buildInfoRow('Nom', 'Non renseigné', Icons.person),
            SizedBox(height: 16),
            _buildInfoRow('Prénom', 'Non renseigné', Icons.person_outline),
            SizedBox(height: 16),
            _buildInfoRow('Nom d\'utilisateur', 'Non renseigné', Icons.account_circle),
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
                'Informations de Contact',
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
            _buildInfoRow('Email', profile!['email'] ?? 'Non renseigné', Icons.email),
            SizedBox(height: 16),
            _buildInfoRow('Téléphone 1', profile!['numtel1'] ?? 'Non renseigné', Icons.phone),
            if (profile!['numtel2'] != null && profile!['numtel2'].toString().isNotEmpty) ...[
              SizedBox(height: 16),
              _buildInfoRow('Téléphone 2', profile!['numtel2'], Icons.phone_android),
            ],
          ] else ...[
            _buildInfoRow('Email', 'Non renseigné', Icons.email),
            SizedBox(height: 16),
            _buildInfoRow('Téléphone 1', 'Non renseigné', Icons.phone),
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
                'Adresses',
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
            _buildInfoRow('Adresse principale', profile!['adresse1'] ?? 'Non renseignée', Icons.home),
            if (profile!['adresse2'] != null && profile!['adresse2'].toString().isNotEmpty) ...[
                    SizedBox(height: 16),
              _buildInfoRow('Adresse secondaire', profile!['adresse2'], Icons.home_work),
            ],
          ] else ...[
            _buildInfoRow('Adresse principale', 'Non renseignée', Icons.home),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Color(0xFFF59E0B).withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: Color(0xFFF59E0B),
            size: 20,
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF1F2937),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContractSection() {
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
                'Contrat',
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
          Container(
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
                        'Contrat #${profile!['contrat']['idcontrat'] ?? ''}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Montant: ${profile!['contrat']['montant'] ?? ''}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Color(0xFFF59E0B),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    icon: Icon(Icons.download, color: Colors.white),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Téléchargement du contrat...'),
                          backgroundColor: Color(0xFFF59E0B),
                        ),
                      );
                    },
                    tooltip: 'Télécharger le contrat',
                  ),
                ),
              ],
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
          'Déconnexion',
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