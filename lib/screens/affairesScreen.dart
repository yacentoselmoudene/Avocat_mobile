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

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      currentIndex: 1,
      child: Scaffold(
        appBar: AppBar(title: Text('Mes affaires')),
        body: FutureBuilder<List<dynamic>>(
          future: affaires,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Erreur : ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(child: Text('Aucune affaire trouvée'));
            }
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final affaire = snapshot.data![index];
                return Card(
                  child: ListTile(
                    title: Text('Affaire : ${affaire['idAffaire'] ?? ''}'),
                    subtitle: Text('Type : ${affaire['idTypeAffaire'] ?? ''}'),
                    onTap: () {
                      // Naviguer vers le détail de l'affaire si tu veux
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}