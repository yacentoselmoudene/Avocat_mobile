import 'package:flutter/material.dart';
import 'screens/splashScreen.dart';
import 'screens/loginScreen.dart';
import 'screens/dashboardScreen.dart';
import 'screens/affairesScreen.dart';
import 'screens/facturesScreen.dart';
import 'screens/etapesJudiciairesScreen.dart';
import 'screens/audiencesScreen.dart';
import 'screens/tribunauxScreen.dart';
import 'screens/contratsScreen.dart';
import 'screens/profileScreen.dart';
import 'screens/calendrierScreen.dart';
import 'screens/messagesScreen.dart';




void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cabinet Avocat',
      initialRoute: '/',
      routes: {
        '/': (context) => SplashScreen(),
        '/login': (context) => LoginScreen(),
        '/dashboard': (context) => DashboardScreen(),
        '/affaires': (context) => AffairesScreen(),
        '/factures': (context) => FacturesScreen(),
        '/etapes': (context) => EtapesJudiciairesScreen(),
        '/audiences': (context) => AudiencesScreen(),
        '/tribunaux': (context) => TribunauxScreen(),
        '/contrats': (context) => ContratsScreen(),
        '/profile': (context) => ProfileScreen(),
        '/calendrier': (context) => CalendrierScreen(),
        '/messages': (context) => MessagesScreen(),
        // ... autres routes
      },
    );
  }
}

