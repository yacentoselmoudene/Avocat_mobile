# 🔗 Intégration API Django - App Flutter

## 📋 **Vue d'ensemble**

Cette documentation décrit l'intégration entre votre API Django et votre application Flutter pour la gestion des affaires judiciaires.

## 🌐 **Configuration de l'API**

### **URL de base**
```
http://192.168.11.241:8000
```

### **Endpoints disponibles**

#### **🔐 Authentification**
- `POST /api/token/` - Connexion utilisateur
- `POST /api/token/refresh/` - Rafraîchissement du token JWT

#### **📁 Gestion des affaires**
- `GET /api/affairejudiciaires/` - Liste des affaires judiciaires
- `POST /api/affairejudiciaires/` - Créer une nouvelle affaire
- `GET /api/affairejudiciaires/{id}/` - Détails d'une affaire
- `PUT /api/affairejudiciaires/{id}/` - Modifier une affaire
- `DELETE /api/affairejudiciaires/{id}/` - Supprimer une affaire

#### **💰 Factures**
- `GET /api/factures/` - Liste des factures
- `POST /api/factures/` - Créer une nouvelle facture

#### **⚖️ Étapes judiciaires**
- `GET /api/etapejudiciaires/` - Liste des étapes judiciaires
- `POST /api/etapejudiciaires/` - Créer une nouvelle étape

#### **🏛️ Audiences**
- `GET /api/audiences/` - Liste des audiences
- `POST /api/audiences/` - Créer une nouvelle audience

#### **⚖️ Tribunaux**
- `GET /api/tribunals/` - Liste des tribunaux
- `POST /api/tribunals/` - Créer un nouveau tribunal

#### **📄 Contrats**
- `GET /api/contrats/` - Liste des contrats
- `POST /api/contrats/` - Créer un nouveau contrat

#### **👤 Profil client**
- `GET /clients/me/` - Profil du client connecté (pas de préfixe /api/)

## 🏗️ **Structure des modèles Django**

### **AffaireJudiciaire**
```python
class Affairejudiciaire(models.Model):
    idaffaire = models.AutoField(primary_key=True)
    dateouverture = models.DateField()
    datecloture = models.DateField(null=True, blank=True)
    idclient = models.ForeignKey('Client', null=True, blank=True)
    numero_dossier = models.CharField(max_length=20)
    code_dossier = models.CharField(max_length=10)
    annee_dossier = models.CharField(max_length=4)
    phase_processus = models.CharField(max_length=20)
    # ... autres champs
```

### **Client**
```python
class Client(models.Model):
    idclient = models.AutoField(primary_key=True)
    nomclient = models.CharField(max_length=255)
    prenomclient = models.CharField(max_length=255, blank=True)
    email = models.EmailField(blank=True)
    numtel1 = models.CharField(max_length=20, blank=True)
    # ... autres champs
```

### **EtapeJudiciaire**
```python
class Etapejudiciaire(models.Model):
    idetape = models.CharField(primary_key=True, max_length=50)
    datedebut = models.DateField()
    datefin = models.DateField(null=True, blank=True)
    idaffaire = models.ForeignKey('Affairejudiciaire', null=True, blank=True)
    # ... autres champs
```

## 📱 **Intégration Flutter**

### **Configuration centralisée**
```dart
// lib/config/api_config.dart
class ApiConfig {
  static const String baseUrl = 'http://192.168.11.241:8000';
  static const int connectionTimeout = 30;
  // ... autres configurations
}
```

### **Service d'authentification**
```dart
// lib/services/auth_service.dart
class AuthService {
  static Future<String?> refreshAccessToken() async {
    // Gestion du refresh automatique des tokens
  }
}
```

### **Service API principal**
```dart
// lib/services/api_service.dart
class ApiService {
  Future<List<dynamic>> fetchAffaires() async {
    // Récupération des affaires avec gestion des erreurs
  }
}
```

## 🔧 **Gestion des erreurs**

### **Types d'erreurs gérées**
- **TimeoutException** : Délai d'attente dépassé
- **SocketException** : Problème de connexion réseau
- **401 Unauthorized** : Token expiré ou invalide
- **404 Not Found** : Endpoint inexistant (résolu avec le préfixe /api/)
- **500 Internal Server Error** : Erreur côté serveur

### **Stratégies de récupération**
1. **Refresh automatique du token** en cas d'expiration
2. **Retry automatique** des requêtes échouées
3. **Gestion des timeouts** avec messages utilisateur clairs
4. **Fallback** vers des états d'erreur appropriés

## 📊 **Affichage des données**

### **Écran des affaires**
- **Liste expandable** avec détails complets
- **Formatage des dates** en format français
- **Gestion des états vides** avec valeurs par défaut
- **Actions contextuelles** (voir détails, étapes)

### **Gestion des états de chargement**
- **Indicateur de progression** pendant le chargement
- **Messages d'erreur** explicites et actionnables
- **État vide** avec suggestions d'actions
- **Pull-to-refresh** pour actualiser les données

## 🚀 **Améliorations recommandées**

### **Performance**
- [ ] **Mise en cache** des données fréquemment consultées
- [ ] **Pagination** pour les grandes listes
- [ ] **Optimisation des requêtes** avec filtres

### **UX/UI**
- [ ] **Skeleton loading** pour une meilleure perception
- [ ] **Animations** de transition entre états
- [ ] **Mode hors ligne** avec synchronisation

### **Sécurité**
- [ ] **Chiffrement** des tokens en stockage local
- [ ] **Validation** des données côté client
- [ ] **Gestion des sessions** multiples

## 🔍 **Débogage**

### **Logs côté client**
```dart
print('Token utilisé: $token');
print('Status: ${response.statusCode}');
print('Body: ${response.body}');
```

### **Vérifications réseau**
1. **Connectivité** : Vérifier que l'appareil est sur le bon réseau
2. **Adresse IP** : Confirmer l'IP du serveur Django (192.168.11.241)
3. **Port** : Vérifier que le port 8000 est ouvert
4. **Firewall** : S'assurer qu'aucun pare-feu ne bloque les connexions

### **Test de l'API**
```bash
# Test de connectivité
curl -X GET http://192.168.11.241:8000/api/affairejudiciaires/

# Test d'authentification
curl -X POST http://192.168.11.241:8000/api/token/ \
  -H "Content-Type: application/json" \
  -d '{"username":"test","password":"test"}'
```

## 📝 **Notes importantes**

- **Tous les endpoints** nécessitent une authentification JWT
- **Les timeouts** sont configurés à 30 secondes par défaut
- **La gestion des erreurs** est centralisée dans les services
- **L'interface utilisateur** s'adapte automatiquement aux états de l'API
- **Préfixe /api/** : Tous les endpoints ViewSets utilisent ce préfixe
- **Exception** : `/clients/me/` n'a pas de préfixe /api/
