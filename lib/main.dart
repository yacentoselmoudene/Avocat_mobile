import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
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
import 'screens/notificationsScreen.dart';
import 'theme/app_theme.dart';
import 'screens/documentsScreen.dart';
import 'config/api_config.dart';
import 'services/auth_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

const AndroidNotificationChannel _defaultChannel = AndroidNotificationChannel(
  'high_importance_channel',
  'High Importance Notifications',
  importance: Importance.high,
);

final FlutterLocalNotificationsPlugin _fln = FlutterLocalNotificationsPlugin();

Future<void> _initLocalNotifications() async {
  const AndroidInitializationSettings androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initSettings = InitializationSettings(android: androidInit);
  await _fln.initialize(
    initSettings,
    onDidReceiveNotificationResponse: (resp) {
      if (resp.payload == null) return;
      try {
        final data = jsonDecode(resp.payload!);
        _handleDeepLinkData(data);
      } catch (_) {}
    },
  );
  await _fln.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(_defaultChannel);
}

void _showLocalNotification(RemoteNotification notification, Map<String, dynamic> data) async {
  await _fln.show(
    notification.hashCode,
    notification.title,
    notification.body,
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'high_importance_channel',
        'High Importance Notifications',
        importance: Importance.max,
        priority: Priority.high,
      ),
    ),
    payload: jsonEncode(data),
  );
}

void _handleDeepLink(RemoteMessage? m) {
  if (m == null) return;
  _handleDeepLinkData(m.data);
}

void _handleDeepLinkData(Map<String, dynamic> data) {
  final String route = (data['deep_link_route'] ?? '').toString();
  final String paramsStr = (data['deep_link_params'] ?? '').toString();
  dynamic args;
  if (paramsStr.isNotEmpty) {
    try { args = jsonDecode(paramsStr); } catch (_) {}
  }
  if (route.isNotEmpty) {
    navigatorKey.currentState?.pushNamed('/$route', arguments: args);
  }
}

Future<void> _registerFcmToken() async {
  try {
    final token = await FirebaseMessaging.instance.getToken();
    if (token == null) return;
    final access = await AuthService.getAccessToken();
    if (access == null) return;
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/devices/');
    await http.post(
      uri,
      headers: {
        ...ApiConfig.defaultHeaders,
        'Authorization': 'Bearer $access',
      },
      body: jsonEncode({'token': token, 'platform': 'android'}),
    );
  } catch (_) {}
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  await _initLocalNotifications();

  // Demander la permission notifs (Android 13+)
  await FirebaseMessaging.instance.requestPermission();
  await _registerFcmToken();
  FirebaseMessaging.instance.onTokenRefresh.listen((_) => _registerFcmToken());

  // Foreground: afficher notif locale
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    final notif = message.notification;
    if (notif != null) {
      _showLocalNotification(notif, message.data);
    }
  });

  // App ouverte par clic notif
  FirebaseMessaging.onMessageOpenedApp.listen((m) => _handleDeepLink(m));
  // App lancée depuis notif (froid)
  final initialMsg = await FirebaseMessaging.instance.getInitialMessage();
  if (initialMsg != null) {
    Future.microtask(() => _handleDeepLink(initialMsg));
  }

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Cabinet Avocat',
      theme: AppTheme.lightTheme,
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
        '/notifications': (context) => NotificationsScreen(),
        '/documents': (context) => const DocumentsScreen(),

      },
    );
  }
}

