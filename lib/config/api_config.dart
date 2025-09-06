class ApiConfig {
  // Configuration de base
  // ip
  static const String baseUrl = 'http://192.168.11.218:8000';
  
  // Endpoints d'authentification
  static const String loginEndpoint = '$baseUrl/api/token/';
  static const String refreshTokenEndpoint = '$baseUrl/api/token/refresh/';
  
  // Endpoints des affaires
  static const String affairesEndpoint = '$baseUrl/api/affairejudiciaires/';
  
  // Endpoints des factures
  static const String facturesEndpoint = '$baseUrl/api/factures/';
  
  // Endpoints des étapes judiciaires
  static const String etapesJudiciairesEndpoint = '$baseUrl/api/etapejudiciaires/';
  
  // Endpoints des audiences
  static const String audiencesEndpoint = '$baseUrl/api/audiences/';
  
  // Endpoints des tribunaux
  static const String tribunauxEndpoint = '$baseUrl/api/tribunals/';
  
  // Endpoints des contrats
  static const String contratsEndpoint = '$baseUrl/api/contrats/';
  
  // Endpoint des statistiques client (affaires, factures, documents, prochaine audience)
  static const String clientStatisticsEndpoint = '$baseUrl/api/affairejudiciaires/client_statistics/';
  
  // Endpoints des clients 
  static const String clientProfileEndpoint = '$baseUrl/clients/me/';
  
  // Configuration des timeouts
  static const int connectionTimeout = 30;
  static const int receiveTimeout = 30;
  
  // Configuration des headers par défaut
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}
