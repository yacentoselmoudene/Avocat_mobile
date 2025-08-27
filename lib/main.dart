
// configuration principale
// gestion  du système de notifications FCM (Firebase Cloud Messaging)

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'screens/splashScreen.dart';
import 'l10n/app_localizations.dart';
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
import 'screens/notificationsScreen.dart';
import 'theme/app_theme.dart';
import 'screens/documentsScreen.dart';
import 'config/api_config.dart';
import 'services/auth_service.dart';

// Cette clé permet de naviguer depuis n'importe où dans l'application
// Utile pour les deep links et la navigation programmatique
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();


//notification arriere plan
@pragma('vm:entry-point') //pour que Dart ne supprime pas cette fonction
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialiser Firebase meme si l'app est fermée
  await Firebase.initializeApp();
  print(' Notification reçue en arrière-plan: ${message.data}');
}

//NOTIFICATIONS LOCALES
// Canal de notification Android pour les notifications importantes, priorité elevée

const AndroidNotificationChannel _defaultChannel = AndroidNotificationChannel(
  'high_importance_channel',           // ID unique du canal
  'High Importance Notifications',     // Nom affiché à l'utilisateur
  importance: Importance.high,         // Niveau d'importance élevé
);

// Instance du plugin de notifications locales Flutter
//affiche les notifs meme si l'app est au premier plan
final FlutterLocalNotificationsPlugin _fln = FlutterLocalNotificationsPlugin();


//initialisation des notifs locales
Future<void> _initLocalNotifications() async {
  // Configuration spécifique à Android
  const AndroidInitializationSettings androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  
  // Configuration générale de toutes les plateformes
  const InitializationSettings initSettings = InitializationSettings(android: androidInit);
  
  // Initialiser le plugin avec les paramètres
  await _fln.initialize(
    initSettings,
    // Callback appelé quand l'utilisateur clique sur une notification locale
    onDidReceiveNotificationResponse: (resp) {
      if (resp.payload == null) return;
      try {
        // Décoder les données de la notification pour le deep linking
        final data = jsonDecode(resp.payload!);
        _handleDeepLinkData(data);
      } catch (_) {
        // Ignorer les erreurs de décodage
      }
    },
  );
  
  // Créer le canal de notification sur Android ,pour Android 8.0+ pour gérer les priorités
  await _fln.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(_defaultChannel);
}

// affichage des notifs locales quand l'app est au premier plan

void _showLocalNotification(RemoteNotification notification, Map<String, dynamic> data) async {
  await _fln.show(
    notification.hashCode,                    // ID unique de la notification
    notification.title,                       // Titre de la notification
    notification.body,                        // Corps du message
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'high_importance_channel',            // Utiliser canal prioritaire
        'High Importance Notifications',      // Nom du canal
        importance: Importance.max,           // Importance maximale
        priority: Priority.high,              // Priorité élevée
      ),
    ),
    payload: jsonEncode(data),                // Données pour le deep linking
  );
}


//  deep links : quand l'user clique sue une notif
void _handleDeepLink(RemoteMessage? m) {
  if (m == null) return;
  _handleDeepLinkData(m.data);
}


// analyse les données de la notification pour naviguer dans l'app : ouvrir directement la bonne page depuis une notification

void _handleDeepLinkData(Map<String, dynamic> data) {
  // Extraire la route de navigation depuis les données FCM
  final String route = (data['deep_link_route'] ?? '').toString();
  
  // Extraire les paramètres de navigation (ex: ID d'affaire)
  final String paramsStr = (data['deep_link_params'] ?? '').toString();
  
  // Parser les paramètres JSON
  dynamic args;
  if (paramsStr.isNotEmpty) {
    try { 
      args = jsonDecode(paramsStr); 
    } catch (_) {
      // Ignorer les erreurs de décodage des paramètres
    }
  }
  
  // Naviguer vers la route spécifiée avec les paramètres
  if (route.isNotEmpty) {
    // Utiliser la clé de navigation globale pour naviguer depuis n'importe où
    navigatorKey.currentState?.pushNamed('/$route', arguments: args);
  }
}


//enregistre le token FCM de l'appareil côté serveur, qui utilise le token pour envoyer les notifs push

Future<void> _registerFcmToken() async {
  try {
    //  Récupérer le token FCM unique de l appareil
    final token = await FirebaseMessaging.instance.getToken();
    if (token == null) return;
    
    //  Vérifier que l'utilisateur est authentifié
    final access = await AuthService.getAccessToken();
    if (access == null) return;
    
    //  Envoyer le token au serveur
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/devices/');
    await http.post(
      uri,
      headers: {
        ...ApiConfig.defaultHeaders,          // Headers par défaut
        'Authorization': 'Bearer $access',    // Token d'authentification JWT
      },
      body: jsonEncode({
        'token': token,                       // Token FCM de l'appareil
        'platform': 'android',                // Plateforme (Android/iOS)
      }),
    );
    
    print('Token FCM enregistré avec succès: ${token.substring(0, 20)}...');
  } catch (e) {
    // Ignorer les erreurs pour ne pas bloquer le démarrage de l'app
    print('⚠️ Erreur lors de l\'enregistrement du token FCM: $e');
  }
}



//démarrage de l'application: configure Firebase, les notifications et lance l'app
Future<void> main() async {
  //  Initialiser Flutter
  WidgetsFlutterBinding.ensureInitialized();
  
  //  Initialiser Firebase : fcm
  await Firebase.initializeApp();
  
  // gestionnaire de messages en arrière-plan
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  
  //  les notifications locales
  await _initLocalNotifications();


  // demande de premission pour Android 13+ qui nécessite  explicite
  await FirebaseMessaging.instance.requestPermission();
  
  //  Enregistrer le token FCM côté serveur
  await _registerFcmToken();
  
  // ÉCOUTER LE REFRESH DU TOKEN FCM si regenéré le renvoyer au serveur
  FirebaseMessaging.instance.onTokenRefresh.listen((_) => _registerFcmToken());

  //  GESTION DES NOTIFICATIONS FCM RECUES

  
  //  NOTIFICATIONS RECUES QUAND L'APP AU PREMIER PLAN on affiche une notification locale
  //hot start
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    final notif = message.notification;
    if (notif != null) {
      _showLocalNotification(notif, message.data);
    }
  });


  //  clique sur une notification  avec l'app en arrière-plan, ouvrir l'app
  FirebaseMessaging.onMessageOpenedApp.listen((m) => _handleDeepLink(m));
  
  //  APP LANCÉE DEPUIS NOTIFICATION (COLD START)
  final initialMsg = await FirebaseMessaging.instance.getInitialMessage();
  if (initialMsg != null) {
    //  microtask pour s'assurer que l'app est  initialisée
    Future.microtask(() => _handleDeepLink(initialMsg));
  }

  // Lancer l'application Flutter
  runApp(MyApp());
}


// changer la langue dynamiquement sans redémarrer l'app
final ValueNotifier<Locale?> appLocale = ValueNotifier<Locale?>(null);


class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: appLocale,
      builder: (_, locale, __) {
        return MaterialApp(
          // Clé de navigation globale pour les deep links
          navigatorKey: navigatorKey,

          debugShowCheckedModeBanner: false,
          title: 'Cabinet Avocat',
          theme: AppTheme.lightTheme,

          initialRoute: '/',
          
          // Configuration de la localisation, traduction
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          locale: locale,


          routes: {
            '/': (context) => SplashScreen(),           // Écran de démarrage
            '/login': (context) => LoginScreen(),       // Connexion utilisateur
            '/dashboard': (context) => DashboardScreen(), // Tableau de bord principal
            '/affaires': (context) => AffairesScreen(), // Gestion des affaires judiciaires
            '/factures': (context) => FacturesScreen(), // Gestion des factures
            '/etapes': (context) => EtapesJudiciairesScreen(), // Étapes des procédures
            '/audiences': (context) => AudiencesScreen(), // Calendrier des audiences
            '/tribunaux': (context) => TribunauxScreen(), // Liste des tribunaux
            '/contrats': (context) => ContratsScreen(), // Gestion des contrats
            '/profile': (context) => ProfileScreen(),   // Profil utilisateur
            '/calendrier': (context) => CalendrierScreen(), // Calendrier général
            '/notifications': (context) => NotificationsScreen(), // Centre de notifications
            '/documents': (context) => const DocumentsScreen(), // Gestion des documents
          },
        );
      },
    );
  }
}

