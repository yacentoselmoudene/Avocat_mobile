import 'package:flutter/material.dart';
import 'navBar.dart';

class MessagesScreen extends StatefulWidget {
  @override
  _MessagesScreenState createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  List<Map<String, dynamic>> messages = [
    {
      'expediteur': 'Avocat',
      'contenu': 'Bonjour, avez-vous reçu la convocation ?',
      'date': DateTime.now().subtract(Duration(hours: 2)),
      'lu': false,
    },
    {
      'expediteur': 'Moi',
      'contenu': 'Oui, merci Maître.',
      'date': DateTime.now().subtract(Duration(hours: 1, minutes: 30)),
      'lu': true,
    },
    {
      'expediteur': 'Avocat',
      'contenu': 'N’oubliez pas votre rendez-vous demain à 14h.',
      'date': DateTime.now().subtract(Duration(days: 1)),
      'lu': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      currentIndex: 4,
      child: Scaffold(
        appBar: AppBar(title: Text('Messages')),
        body: messages.isEmpty
            ? Center(child: Text('Aucun message'))
            : ListView.builder(
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final msg = messages[index];
                  return Card(
                    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(msg['expediteur'][0]),
                      ),
                      title: Text(msg['expediteur']),
                      subtitle: Text(msg['contenu']),
                      trailing: Text(_formatDate(msg['date'])),
                    ),
                  );
                },
              ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays > 0) {
      return '${diff.inDays}j';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}h';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}min';
    } else {
      return 'Maintenant';
    }
  }
} 