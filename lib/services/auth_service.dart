import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/api_config.dart';

class AuthService {
  static final _storage = FlutterSecureStorage();

  // Authentification de l'utilisateur
  static Future<bool> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.loginEndpoint),
        headers: ApiConfig.defaultHeaders,
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      ).timeout(Duration(seconds: ApiConfig.connectionTimeout));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final accessToken = data['access'];
        final refreshToken = data['refresh'];
        
        if (accessToken != null && refreshToken != null) {
          // Sauvegarder les tokens
          await saveAccessToken(accessToken);
          await saveRefreshToken(refreshToken);
          return true;
        } else {
          print('Réponse invalide du serveur: tokens manquants');
          return false;
        }
      } else if (response.statusCode == 401) {
        print('Identifiants incorrects');
        return false;
      } else {
        print('Erreur de connexion: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      print('Exception lors de la connexion: $e');
      return false;
    }
  }

  // Récupérer le token d'accès
  static Future<String?> getAccessToken() async {
    return await _storage.read(key: 'access_token');
  }

  // Récupérer le token de refresh
  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: 'refresh_token');
  }

  // Sauvegarder le token d'accès
  static Future<void> saveAccessToken(String token) async {
    await _storage.write(key: 'access_token', value: token);
  }

  // Sauvegarder le token de refresh
  static Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: 'refresh_token', value: token);
  }

  // Rafraîchir le token d'accès
  static Future<String?> refreshAccessToken() async {
    try {
      final refreshToken = await getRefreshToken();
      if (refreshToken == null) return null;
      
      final response = await http.post(
        Uri.parse(ApiConfig.refreshTokenEndpoint),
        headers: ApiConfig.defaultHeaders,
        body: jsonEncode({'refresh': refreshToken}),
      ).timeout(Duration(seconds: ApiConfig.connectionTimeout));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final newAccessToken = data['access'];
        await saveAccessToken(newAccessToken);
        return newAccessToken;
      } else {
        print('Erreur lors du refresh du token: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Exception lors du refresh du token: $e');
      return null;
    }
  }

  // Vérifier si l'utilisateur est connecté
  static Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null;
  }

  // Déconnexion
  static Future<void> logout() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }
}