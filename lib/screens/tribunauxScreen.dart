import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TribunauxScreen extends StatefulWidget {
  @override
  _TribunauxScreenState createState() => _TribunauxScreenState();
}

class _TribunauxScreenState extends State<TribunauxScreen> {
  final ApiService api = ApiService();
  bool isLoading = true;
  List<dynamic> tribunaux = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() { isLoading = true; });
    try {
      final fetchedTribunaux = await api.fetchTribunaux();
      setState(() {
        tribunaux = fetchedTribunaux;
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
      appBar: AppBar(title: Text('Tribunaux')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : tribunaux.isEmpty
              ? Center(child: Text('Aucun tribunal trouvé'))
              : ListView.builder(
                  itemCount: tribunaux.length,
                  itemBuilder: (context, index) {
                    final tribunal = tribunaux[index];
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: Icon(Icons.account_balance, color: Colors.teal),
                        title: Text(tribunal['nomTribunal'] ?? 'Tribunal'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (tribunal['adresse'] != null) Text('Adresse : ${tribunal['adresse']}'),
                            if (tribunal['contact'] != null) Text('Contact : ${tribunal['contact']}'),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
} 