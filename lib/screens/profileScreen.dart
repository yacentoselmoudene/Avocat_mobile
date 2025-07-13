import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart'; // Added import for AuthService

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
    loadData();
  }

  Future<void> loadData() async {
    setState(() { isLoading = true; });
    try {
      final fetchedProfile = await api.fetchClientProfile();
      setState(() {
        profile = fetchedProfile;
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
      appBar: AppBar(title: Text('Mon profil')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (profile != null) ...[
                    Center(
                      child: CircleAvatar(
                        radius: 40,
                        child: Icon(Icons.person, size: 40),
                      ),
                    ),
                    SizedBox(height: 24),
                    Text('Nom : ${profile!['nom'] ?? ''}', style: TextStyle(fontSize: 18)),
                    SizedBox(height: 8),
                    Text('Email : ${profile!['email'] ?? ''}', style: TextStyle(fontSize: 18)),
                    SizedBox(height: 8),
                    if (profile!['telephone'] != null) Text('Téléphone : ${profile!['telephone']}', style: TextStyle(fontSize: 18)),
                    SizedBox(height: 8),
                    if (profile!['adresse'] != null) Text('Adresse : ${profile!['adresse']}', style: TextStyle(fontSize: 18)),
                  ] else ...[
                    Center(child: Text('Aucune information de profil trouvée')),
                  ],
                  Spacer(),
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await AuthService.logout();
                        Navigator.pushReplacementNamed(context, '/login');
                      },
                      icon: Icon(Icons.logout),
                      label: Text('Déconnexion'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
} 