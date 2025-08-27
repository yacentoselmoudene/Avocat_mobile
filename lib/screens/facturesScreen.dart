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
              return Center(
                child: CircularProgressIndicator(color: Color(0xFFF59E0B)),
              );
            } else if (snapshot.hasError) {
              return Padding(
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
                      Icon(Icons.error_outline, size: 48, color: Colors.red),
                      SizedBox(height: 12),
                      Text('Erreur', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.red[700])),
                      SizedBox(height: 8),
                      Text('${snapshot.error}', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                ),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Padding(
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
                      Icon(Icons.receipt_long, size: 56, color: Colors.grey[500]),
                      SizedBox(height: 12),
                      Text('Aucune facture trouvée', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.grey[800])),
                    ],
                  ),
                ),
              );
            }
            return ListView.separated(
              padding: EdgeInsets.all(16),
              separatorBuilder: (_, __) => SizedBox(height: 10),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final facture = snapshot.data![index];
                final String id = (facture['idFacture'] ?? '').toString();
                final String montant = (facture['montantFacture'] ?? '').toString();
                final String statut = (facture['statutFacture'] ?? '').toString();
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green.withOpacity(0.15)),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 4)),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    leading: CircleAvatar(
                      backgroundColor: Colors.green.withOpacity(0.15),
                      child: Icon(Icons.receipt_long, color: Colors.green[700]),
                    ),
                    title: Text('Facture #$id', style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('Montant: $montant'),
                    trailing: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(statut, style: TextStyle(color: Colors.blue[700], fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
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