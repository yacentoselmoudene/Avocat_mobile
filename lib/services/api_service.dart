import 'package:http/http.dart' as http;
import 'dart:convert';
import 'auth_service.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.1.46:8000';

  // ------------------ affaires--------------

  Future<List<dynamic>> fetchAffaires() async {
    final token = await AuthService.getAccessToken();
    final response = await http.get(
      Uri.parse('$baseUrl/affairejudiciaires/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur lors du chargement des affaires');
    }
  }

  //--------------factures-----------------

  Future<List<dynamic>> fetchFactures() async {
    final token = await AuthService.getAccessToken();
    final response = await http.get(
      Uri.parse('$baseUrl/factures/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur lors du chargement des factures');
    }
  }
// --------------------etapes judiciaires------------------

  Future<List<dynamic>> fetchEtapesJudiciaires() async {
    final token = await AuthService.getAccessToken();
    final response = await http.get(
      Uri.parse('$baseUrl/etapejudiciaires/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur lors du chargement des étapes judiciaires');
    }
  }
// -------------audience ------------------
  Future<List<dynamic>> fetchAudiences() async {
    final token = await AuthService.getAccessToken();
    final response = await http.get(
      Uri.parse('$baseUrl/audiences/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur lors du chargement des audiences');
    }
  }
// ---------------------tribunal---------------

  Future<List<dynamic>> fetchTribunaux() async {
    final token = await AuthService.getAccessToken();
    final response = await http.get(
      Uri.parse('$baseUrl/tribunals/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur lors du chargement des tribunaux');
    }
  }

  // ------------------contrat-------------

  Future<List<dynamic>> fetchContrats() async {
    final token = await AuthService.getAccessToken();
    final response = await http.get(
      Uri.parse('$baseUrl/contrats/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur lors du chargement des contrats');
    }
  }

  //----------------------profil du client -----------------

  Future fetchClientProfile() async {
    final token = await AuthService.getAccessToken();
    final response = await http.get(
      Uri.parse('$baseUrl/clients/'),
      headers: {'Authorization': 'Bearer $token'},
    );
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
      throw Exception('Erreur lors du chargement du profil client');
    }
  }
}