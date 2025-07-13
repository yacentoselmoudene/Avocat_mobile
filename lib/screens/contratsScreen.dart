import 'package:flutter/material.dart';
import '../services/api_service.dart';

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

  void _downloadContrat(dynamic contrat) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Téléchargement du contrat ${contrat['idContrat'] ?? ''}...')),
    );
    //   téléchargement reel
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Contrats')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : contrats.isEmpty
              ? Center(child: Text('Aucun contrat trouvé'))
              : ListView.builder(
                  itemCount: contrats.length,
                  itemBuilder: (context, index) {
                    final contrat = contrats[index];
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: Icon(Icons.description, color: Colors.brown),
                        title: Text('Contrat #${contrat['idContrat'] ?? ''}'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (contrat['dateContrat'] != null) Text('Date : ${contrat['dateContrat']}'),
                            if (contrat['description'] != null) Text('Description : ${contrat['description']}'),
                          ],
                        ),
                        trailing: IconButton(
                          icon: Icon(Icons.download),
                          onPressed: () => _downloadContrat(contrat),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
} 