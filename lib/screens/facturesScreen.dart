import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'navBar.dart';

class FacturesScreen extends StatefulWidget {
  @override
  _FacturesScreenState createState() => _FacturesScreenState();
}

class _FacturesScreenState extends State<FacturesScreen> {
  final ApiService api = ApiService();
  late Future<List<dynamic>> factures;

  @override
  void initState() {
    super.initState();
    factures = api.fetchFactures();
  }

  @override
  Widget build(BuildContext context) {
    return navBar(
      currentIndex: 2,
      child: Scaffold(
        backgroundColor: Colors.blue[50],
        appBar: AppBar(
          title: Text('Mes factures'),
          titleTextStyle: TextStyle( color: Color(0xFFF59E0B),
              fontWeight: FontWeight.bold,
              fontSize: 20 ),
          automaticallyImplyLeading: false,
          backgroundColor: Colors.blue[50],
          elevation: 0,
        ),
        body: FutureBuilder<List<dynamic>>(
          future: factures,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Erreur : ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(child: Text('Aucune facture trouvée'));
            }
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final facture = snapshot.data![index];
                return Card(
                  child: ListTile(
                    title: Text('Facture : ${facture['idFacture'] ?? ''}'),
                    subtitle: Text('Montant : ${facture['montantFacture'] ?? ''}'),
                    trailing: Text('Statut : ${facture['statutFacture'] ?? ''}'),
                    onTap: () {
                      // Navigation vers details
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