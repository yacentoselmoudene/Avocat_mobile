import 'package:http/http.dart' as http;
import 'dart:convert';
import 'auth_service.dart';
import '../config/api_config.dart';
import 'package:flutter/foundation.dart';

class ApiService {

  //statistiques client

  //  AUTH HELPERS (auto-refresh)
  void _debugLog(String message) {
    if (kDebugMode) {
      print(message);
    }
  }

  String _short(String? s, {int max = 800}) {
    if (s == null) return '';
    if (s.length <= max) return s;
    return s.substring(0, max) + '…';
  }

  Future<http.Response> _authedGet(Uri uri) async {
    final token = await AuthService.getAccessToken();
    if (token == null) {
      throw Exception('Token manquant, veuillez vous reconnecter.');
    }
    try {
      _debugLog('➡️ GET ${uri.toString()}');
      var response = await http.get(
        uri,
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token'
        },
      ).timeout(Duration(seconds: ApiConfig.connectionTimeout));
      _debugLog('⬅️ GET ${uri.toString()} → ${response.statusCode}\n${_short(response.body)}');

      if (response.statusCode == 401 && response.body.contains('token_not_valid')) {
        final refreshed = await AuthService.refreshAccessToken();
        if (refreshed != null) {
          _debugLog('🔄 Token rafraîchi. Retry GET ${uri.toString()}');
          response = await http.get(
            uri,
            headers: {
              ...ApiConfig.defaultHeaders,
              'Authorization': 'Bearer $refreshed'
            },
          ).timeout(Duration(seconds: ApiConfig.connectionTimeout));
          _debugLog('⬅️ (retry) GET ${uri.toString()} → ${response.statusCode}\n${_short(response.body)}');
        }
      }
      return response;
    } catch (e) {
      _debugLog('✖️ GET ${uri.toString()} error: $e');
      rethrow;
    }
  }

  Future<http.Response> _authedPost(Uri uri, {Object? body}) async {
    final token = await AuthService.getAccessToken();
    if (token == null) {
      throw Exception('Token manquant, veuillez vous reconnecter.');
    }
    try {
      _debugLog('➡️ POST ${uri.toString()} body=${_short(body?.toString())}');
      var response = await http.post(
        uri,
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token'
        },
        body: body,
      ).timeout(Duration(seconds: ApiConfig.connectionTimeout));
      _debugLog('⬅️ POST ${uri.toString()} → ${response.statusCode}\n${_short(response.body)}');

      if (response.statusCode == 401 && response.body.contains('token_not_valid')) {
        final refreshed = await AuthService.refreshAccessToken();
        if (refreshed != null) {
          _debugLog('🔄 Token rafraîchi. Retry POST ${uri.toString()}');
          response = await http.post(
            uri,
            headers: {
              ...ApiConfig.defaultHeaders,
              'Authorization': 'Bearer $refreshed'
            },
            body: body,
          ).timeout(Duration(seconds: ApiConfig.connectionTimeout));
          _debugLog('⬅️ (retry) POST ${uri.toString()} → ${response.statusCode}\n${_short(response.body)}');
        }
      }
      return response;
    } catch (e) {
      _debugLog('✖️ POST ${uri.toString()} error: $e');
      rethrow;
    }
  }

  Future<http.Response> _authedPatch(Uri uri, {Object? body}) async {
    final token = await AuthService.getAccessToken();
    if (token == null) {
      throw Exception('Token manquant, veuillez vous reconnecter.');
    }
    try {
      _debugLog('➡️ PATCH ${uri.toString()} body=${_short(body?.toString())}');
      var response = await http.patch(
        uri,
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token'
        },
        body: body,
      ).timeout(Duration(seconds: ApiConfig.connectionTimeout));
      _debugLog('⬅️ PATCH ${uri.toString()} → ${response.statusCode}\n${_short(response.body)}');

      if (response.statusCode == 401 && response.body.contains('token_not_valid')) {
        final refreshed = await AuthService.refreshAccessToken();
        if (refreshed != null) {
          _debugLog('🔄 Token rafraîchi. Retry PATCH ${uri.toString()}');
          response = await http.patch(
            uri,
            headers: {
              ...ApiConfig.defaultHeaders,
              'Authorization': 'Bearer $refreshed'
            },
            body: body,
          ).timeout(Duration(seconds: ApiConfig.connectionTimeout));
          _debugLog('⬅️ (retry) PATCH ${uri.toString()} → ${response.statusCode}\n${_short(response.body)}');
        }
      }
      return response;
    } catch (e) {
      _debugLog('✖️ PATCH ${uri.toString()} error: $e');
      rethrow;
    }
  }
  // ==================================================================

  Future<Map<String, dynamic>> fetchClientStatistics() async {
    try {
      final response = await _authedGet(Uri.parse(ApiConfig.clientStatisticsEndpoint));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _debugLog('📊 Stats payload keys: ${(data is Map) ? data.keys.toList() : data.runtimeType}');
        if (data is Map<String, dynamic>) return data;
        throw Exception('Format de réponse inattendu');
      }
      _debugLog('⚠️ Stats error ${response.statusCode}: ${_short(response.body)}');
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
        final body = jsonDecode(response.body);
        _debugLog('📁 Affaires count: ${(body is List) ? body.length : 'N/A'}');
        return body;
      }
      _debugLog('⚠️ Affaires error ${response.statusCode}: ${_short(response.body)}');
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
        final list = jsonDecode(response.body);
        _debugLog('🧾 Factures count: ${(list is List) ? list.length : 'N/A'}');
        return list;
      } else {
        _debugLog('⚠️ Factures error ${response.statusCode}: ${_short(response.body)}');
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
        final list = jsonDecode(response.body);
        _debugLog('📈 Étapes count: ${(list is List) ? list.length : 'N/A'}');
        return list;
      } else {
        _debugLog('⚠️ Étapes error ${response.statusCode}: ${_short(response.body)}');
        throw Exception('Erreur lors du chargement des étapes judiciaires: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      throw Exception('Erreur lors du chargement des étapes judiciaires: $e');
    }
  }

  // Étapes d'une affaire (filtrées par idAffaire côté serveur )
  Future<List<dynamic>> fetchEtapesPourAffaire(int affaireId) async {
    try {
      final uri = Uri.parse('${ApiConfig.etapesJudiciairesEndpoint}?idaffaire=$affaireId');
      final response = await _authedGet(uri);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _debugLog('📈 Étapes affaire $affaireId count: ${(data is List) ? data.length : 'N/A'}');
        if (data is List) return data;
        return [];
      } else {
        _debugLog('⚠️ Étapes affaire $affaireId error ${response.statusCode}: ${_short(response.body)}');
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
        final list = jsonDecode(response.body);
        _debugLog('⚖️ Audiences count: ${(list is List) ? list.length : 'N/A'}');
        return list;
      } else {
        _debugLog('⚠️ Audiences error ${response.statusCode}: ${_short(response.body)}');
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
      final uri = Uri.parse('${ApiConfig.audiencesEndpoint}$query');
      final response = await _authedGet(uri);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _debugLog('⚖️ Audiences affaire $affaireId count: ${(data is List) ? data.length : 'N/A'}');
        if (data is List) return data;
        throw Exception('Format de réponse inattendu');
      } else {
        _debugLog('⚠️ Audiences affaire $affaireId error ${response.statusCode}: ${_short(response.body)}');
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
      final uri = Uri.parse('${ApiConfig.audiencesEndpoint}$query');
      final response = await _authedGet(uri);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _debugLog('⚖️ Audiences client $clientId count: ${(data is List) ? data.length : 'N/A'}');
        if (data is List) return data;
        throw Exception('Format de réponse inattendu');
      } else {
        _debugLog('⚠️ Audiences client $clientId error ${response.statusCode}: ${_short(response.body)}');
        throw Exception('Erreur lors du chargement des audiences: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      throw Exception('Erreur lors du chargement des audiences: $e');
    }
  }

  // Agenda complet du client (tous les types de RDV)
  Future<Map<String, dynamic>> fetchAgendaClient() async {
    try {
      final response = await _authedGet(Uri.parse('${ApiConfig.audiencesEndpoint}agenda_client/'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _debugLog('🗓️ Agenda keys: ${(data is Map) ? data.keys.toList() : data.runtimeType}');
        return data;
      } else {
        _debugLog('⚠️ Agenda error ${response.statusCode}: ${_short(response.body)}');
        throw Exception('Erreur lors du chargement de l\'agenda: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      throw Exception('Erreur lors du chargement de l\'agenda: $e');
    }
  }

  // Types de RDV disponibles
  Future<Map<String, dynamic>> fetchTypesRDV() async {
    try {
      final response = await _authedGet(Uri.parse('${ApiConfig.audiencesEndpoint}types_disponibles/'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _debugLog('📚 Types RDV keys: ${(data is Map) ? data.keys.toList() : data.runtimeType}');
        return data;
      } else {
        _debugLog('⚠️ Types RDV error ${response.statusCode}: ${_short(response.body)}');
        throw Exception('Erreur lors du chargement des types: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      throw Exception('Erreur lors du chargement des types: $e');
    }
  }

// ---------------------tribunal---------------

  Future<List<dynamic>> fetchTribunaux() async {
    try {
      final response = await _authedGet(Uri.parse(ApiConfig.tribunauxEndpoint));
      if (response.statusCode == 200) {
        final list = jsonDecode(response.body);
        _debugLog('🏛️ Tribunaux count: ${(list is List) ? list.length : 'N/A'}');
        return list;
      } else {
        _debugLog('⚠️ Tribunaux error ${response.statusCode}: ${_short(response.body)}');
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
        final list = jsonDecode(response.body);
        _debugLog('📄 Contrats count: ${(list is List) ? list.length : 'N/A'}');
        return list;
      } else {
        _debugLog('⚠️ Contrats error ${response.statusCode}: ${_short(response.body)}');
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
        _debugLog('📂 Fichiers affaire $affaireId count: ${(data is List) ? data.length : 'N/A'}');
        if (data is List) return data;
        throw Exception('Format de réponse inattendu');
      }
      _debugLog('⚠️ Fichiers affaire $affaireId error ${response.statusCode}: ${_short(response.body)}');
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
        _debugLog('👤 Profile type: ${data.runtimeType}');
        if (data is List && data.isNotEmpty) {
          return data[0];
        } else if (data is Map) {
          return data;
        } else {
          throw Exception('Profil client non trouvé');
        }
      } else {
        _debugLog('⚠️ Profile error ${response.statusCode}: ${_short(response.body)}');
        throw Exception('Erreur lors du chargement du profil client: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      throw Exception('Erreur lors du chargement du profil client: $e');
    }
  }

  // ---------------------- préférences (langue) -----------------
  Future<void> updatePreferredLanguage(String lang) async {
    try {
      final uri = Uri.parse(ApiConfig.clientProfileEndpoint);
      final response = await _authedPatch(uri, body: jsonEncode({'preferred_language': lang}));
      if (response.statusCode != 200) {
        _debugLog('⚠️ updatePreferredLanguage error ${response.statusCode}: ${_short(response.body)}');
        throw Exception('Impossible de mettre à jour la langue: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai d\'attente dépassé. Vérifiez votre connexion réseau.');
      }
      rethrow;
    }
  }

  // ---------------------- notifications -----------------
  Future<List<dynamic>> fetchNotifications({bool unreadOnly = false}) async {
    try {
      final query = unreadOnly ? '?unread=1' : '';
      final response = await _authedGet(Uri.parse('${ApiConfig.baseUrl}/api/notifications/$query'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _debugLog('🔔 Notifications count: ${(data is List) ? data.length : 'N/A'}');
        if (data is List) return data;
        throw Exception('Format de réponse inattendu');
      }
      _debugLog('⚠️ Notifications error ${response.statusCode}: ${_short(response.body)}');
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
        _debugLog('⚠️ markNotificationRead($id) error ${response.statusCode}: ${_short(response.body)}');
        throw Exception('Statut inattendu: ${response.statusCode}');
      }
    } catch (e) {
      // Non bloquant
      _debugLog('✖️ markNotificationRead($id) exception: $e');
    }
  }
}