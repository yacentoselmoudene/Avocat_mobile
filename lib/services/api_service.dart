import 'package:http/http.dart' as http;
import 'dart:convert';
import 'auth_service.dart';
import '../config/api_config.dart';

class ApiService {

  //statistiques client

  // =================== AUTH HELPERS (auto-refresh) ===================
  Future<http.Response> _authedGet(Uri uri) async {
    final token = await AuthService.getAccessToken();
    if (token == null) {
      throw Exception('Token manquant, veuillez vous reconnecter.');
    }
    try {
      var response = await http.get(
        uri,
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token'
        },
      ).timeout(Duration(seconds: ApiConfig.connectionTimeout));

      if (response.statusCode == 401 && response.body.contains('token_not_valid')) {
        final refreshed = await AuthService.refreshAccessToken();
        if (refreshed != null) {
          response = await http.get(
            uri,
            headers: {
              ...ApiConfig.defaultHeaders,
              'Authorization': 'Bearer $refreshed'
            },
          ).timeout(Duration(seconds: ApiConfig.connectionTimeout));
        }
      }
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<http.Response> _authedPost(Uri uri, {Object? body}) async {
    final token = await AuthService.getAccessToken();
    if (token == null) {
      throw Exception('Token manquant, veuillez vous reconnecter.');
    }
    try {
      var response = await http.post(
        uri,
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token'
        },
        body: body,
      ).timeout(Duration(seconds: ApiConfig.connectionTimeout));

      if (response.statusCode == 401 && response.body.contains('token_not_valid')) {
        final refreshed = await AuthService.refreshAccessToken();
        if (refreshed != null) {
          response = await http.post(
            uri,
            headers: {
              ...ApiConfig.defaultHeaders,
              'Authorization': 'Bearer $refreshed'
            },
            body: body,
          ).timeout(Duration(seconds: ApiConfig.connectionTimeout));
        }
      }
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<http.Response> _authedPatch(Uri uri, {Object? body}) async {
    final token = await AuthService.getAccessToken();
    if (token == null) {
      throw Exception('Token manquant, veuillez vous reconnecter.');
    }
    try {
      var response = await http.patch(
        uri,
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token'
        },
        body: body,
      ).timeout(Duration(seconds: ApiConfig.connectionTimeout));

      if (response.statusCode == 401 && response.body.contains('token_not_valid')) {
        final refreshed = await AuthService.refreshAccessToken();
        if (refreshed != null) {
          response = await http.patch(
            uri,
            headers: {
              ...ApiConfig.defaultHeaders,
              'Authorization': 'Bearer $refreshed'
            },
            body: body,
          ).timeout(Duration(seconds: ApiConfig.connectionTimeout));
        }
      }
      return response;
    } catch (e) {
      rethrow;
    }
  }
  // ==================================================================

  Future<Map<String, dynamic>> fetchClientStatistics() async {
    try {
      final response = await _authedGet(Uri.parse(ApiConfig.clientStatisticsEndpoint));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) return data;
        throw Exception('Format de réponse inattendu');
      }
      throw Exception('Erreur statistiques: ${response.statusCode} ${response.body}');
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      throw Exception('Erreur lors du chargement des statistiques: $e');
    }
  }

  // ------------------ affaires--------------

  Future<List<dynamic>> fetchAffaires() async {
    try {
      final response = await _authedGet(Uri.parse(ApiConfig.affairesEndpoint));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      throw Exception('Erreur lors du chargement des affaires: ${response.statusCode} ${response.body}');
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      throw Exception('Erreur lors du chargement des affaires: $e');
    }
  }

  //--------------factures-----------------

  Future<List<dynamic>> fetchFactures() async {
    try {
      final response = await _authedGet(Uri.parse(ApiConfig.facturesEndpoint));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erreur lors du chargement des factures: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      throw Exception('Erreur lors du chargement des factures: $e');
    }
  }

// --------------------etapes judiciaires------------------

  Future<List<dynamic>> fetchEtapesJudiciaires() async {
    try {
      final response = await _authedGet(Uri.parse(ApiConfig.etapesJudiciairesEndpoint));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erreur lors du chargement des étapes judiciaires: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      throw Exception('Erreur lors du chargement des étapes judiciaires: $e');
    }
  }

  // Étapes d'une affaire (filtrées par idAffaire côté serveur si supporté)
  Future<List<dynamic>> fetchEtapesPourAffaire(int affaireId) async {
    try {
      final uri = Uri.parse('${ApiConfig.etapesJudiciairesEndpoint}?idaffaire=$affaireId');
      final response = await _authedGet(uri);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) return data;
        return [];
      } else {
        throw Exception('Erreur chargement étapes pour affaire $affaireId: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      throw Exception('Erreur lors du chargement des étapes: $e');
    }
  }

// -------------audience ------------------
  Future<List<dynamic>> fetchAudiences() async {
    try {
      final response = await _authedGet(Uri.parse(ApiConfig.audiencesEndpoint));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erreur lors du chargement des audiences: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      throw Exception('Erreur lors du chargement des audiences: $e');
    }
  }

  // Audiences pour une affaire spécifique (avec option futures uniquement)
  Future<List<dynamic>> fetchAudiencesPourAffaire(int affaireId, {bool futureOnly = false}) async {
    try {
      final query = futureOnly ? '?idaffaire=$affaireId&future_only=1' : '?idaffaire=$affaireId';
      final response = await _authedGet(Uri.parse('${ApiConfig.audiencesEndpoint}$query'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) return data;
        throw Exception('Format de réponse inattendu');
      } else {
        throw Exception('Erreur lors du chargement des audiences: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      throw Exception('Erreur lors du chargement des audiences: $e');
    }
  }

  // Audiences pour un client spécifique (avec option futures uniquement)
  Future<List<dynamic>> fetchAudiencesPourClient(int clientId, {bool futureOnly = false}) async {
    try {
      final query = futureOnly ? '?idclient=$clientId&future_only=1' : '?idclient=$clientId';
      final response = await _authedGet(Uri.parse('${ApiConfig.audiencesEndpoint}$query'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) return data;
        throw Exception('Format de réponse inattendu');
      } else {
        throw Exception('Erreur lors du chargement des audiences: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      throw Exception('Erreur lors du chargement des audiences: $e');
    }
  }

// ---------------------tribunal---------------

  Future<List<dynamic>> fetchTribunaux() async {
    try {
      final response = await _authedGet(Uri.parse(ApiConfig.tribunauxEndpoint));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erreur lors du chargement des tribunaux: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      throw Exception('Erreur lors du chargement des tribunaux: $e');
    }
  }

  // ------------------contrat-------------

  Future<List<dynamic>> fetchContrats() async {
    try {
      final response = await _authedGet(Uri.parse(ApiConfig.contratsEndpoint));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erreur lors du chargement des contrats: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      throw Exception('Erreur lors du chargement des contrats: $e');
    }
  }

  // -------------------- documents (fichiers) ------------------
  Future<List<dynamic>> fetchFichiersAffaire(int affaireId) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/api/affaires/$affaireId/fichiers/');
      final response = await _authedGet(uri);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) return data;
        throw Exception('Format de réponse inattendu');
      }
      throw Exception('Erreur lors du chargement des fichiers: ${response.statusCode}');
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      throw Exception('Erreur lors du chargement des fichiers: $e');
    }
  }

  //----------------------profil du client -----------------

  Future fetchClientProfile() async {
    try {
      final response = await _authedGet(Uri.parse(ApiConfig.clientProfileEndpoint));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List && data.isNotEmpty) {
          return data[0];
        } else if (data is Map) {
          return data;
        } else {
          throw Exception('Profil client non trouvé');
        }
      } else {
        throw Exception('Erreur lors du chargement du profil client: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      throw Exception('Erreur lors du chargement du profil client: $e');
    }
  }

  // ---------------------- notifications -----------------
  Future<List<dynamic>> fetchNotifications({bool unreadOnly = false}) async {
    try {
      final query = unreadOnly ? '?unread=1' : '';
      final response = await _authedGet(Uri.parse('${ApiConfig.baseUrl}/api/notifications/$query'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) return data;
        throw Exception('Format de réponse inattendu');
      }
      throw Exception('Erreur notifications: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur lors du chargement des notifications: $e');
    }
  }

  Future<int> fetchUnreadNotificationCount() async {
    try {
      final response = await _authedGet(Uri.parse('${ApiConfig.baseUrl}/api/notifications/unread_count/'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data['count'] ?? 0) as int;
      }
      return 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> markNotificationRead(int id) async {
    try {
      final response = await _authedPatch(Uri.parse('${ApiConfig.baseUrl}/api/notifications/$id/read/'));
      if (response.statusCode != 200) {
        throw Exception('Statut inattendu: ${response.statusCode}');
      }
    } catch (e) {
      // Non bloquant
    }
  }
}