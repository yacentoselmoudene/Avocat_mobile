// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Cabinet Avocat';

  @override
  String get notifications => 'Notifications';

  @override
  String get profile => 'Mon Profil';

  @override
  String get nextAppointment => 'Prochain RDV';

  @override
  String get documents => 'Documents';

  @override
  String get recentDocuments => 'Documents récents';

  @override
  String get recentNotifications => 'Notifications récentes';

  @override
  String get quickActions => 'Actions rapides';

  @override
  String get settings => 'Paramètres';

  @override
  String get language => 'Langue de l\'application';

  @override
  String get noNotifications => 'Aucune notification';

  @override
  String get noEvents => 'Aucun événement à venir';

  @override
  String get loading => 'Chargement...';

  @override
  String get myDocuments => 'Mes documents';

  @override
  String get noCases => 'Aucune affaire trouvée';

  @override
  String get noDocs => '📂 Aucun document trouvé';

  @override
  String get openOrDownload => 'Ouvrir / Télécharger';

  @override
  String get error => 'Erreur';

  @override
  String get documentUnavailable => 'Document indisponible (URL vide)';

  @override
  String cannotOpenUrl(Object url) {
    return 'Impossible d\'ouvrir l\'URL: $url';
  }

  @override
  String caseTitle(Object number) {
    return 'Affaire $number';
  }

  @override
  String get navHome => 'Accueil';

  @override
  String get navAffaires => 'Mes affaires';

  @override
  String get navFactures => 'Mes factures';

  @override
  String get navCalendrier => 'Calendrier';

  @override
  String get stats => 'Statistiques';

  @override
  String get cases => 'Affaires';

  @override
  String get invoices => 'Factures';

  @override
  String get upcomingEvents => 'Prochains événements';

  @override
  String get noRecentDocs => 'Aucun document récent';

  @override
  String get dashboard => 'Tableau de bord';

  @override
  String get hello => 'Bonjour';

  @override
  String get contract => 'Contrat';

  @override
  String get close => 'Fermer';

  @override
  String get retry => 'Réessayer';

  @override
  String get loginTitle => 'Connexion';

  @override
  String get loginSubtitle => 'Accédez à vos affaires judiciaires';

  @override
  String get loginUsernameHint => 'Entrez votre nom d\'utilisateur';

  @override
  String get loginPasswordHint => 'Entrez votre mot de passe';

  @override
  String get requiredField => 'Champ requis';

  @override
  String get signIn => 'Se connecter';

  @override
  String get secureAppTagline =>
      'Application sécurisée pour le suivi de vos affaires';

  @override
  String get invalidCredentials =>
      'Identifiants invalides ou erreur de connexion';

  @override
  String connectionError(Object error) {
    return 'Erreur de connexion: $error';
  }

  @override
  String get loadingProfile => 'Chargement du profil...';

  @override
  String get noProfile => 'Aucun profil trouvé';

  @override
  String get menu => 'Menu';

  @override
  String get client => 'Client';

  @override
  String get notProvided => 'Non renseigné';

  @override
  String get notDefined => 'Non défini';

  @override
  String get personalInfo => 'Informations Personnelles';

  @override
  String get contactInfo => 'Informations de Contact';

  @override
  String get addresses => 'Adresses';

  @override
  String get mainAddress => 'Adresse principale';

  @override
  String get secondaryAddress => 'Adresse secondaire';

  @override
  String get email => 'Email';

  @override
  String get phone1 => 'Téléphone 1';

  @override
  String get phone2 => 'Téléphone 2';

  @override
  String get username => 'Nom d\'utilisateur';

  @override
  String get firstName => 'Prénom';

  @override
  String get lastName => 'Nom';

  @override
  String get logout => 'Déconnexion';

  @override
  String get languageUpdated => 'Langue mise à jour';

  @override
  String get newBadge => 'Nouveau';

  @override
  String get markAsRead => 'Marquer comme lu';

  @override
  String get all => 'Toutes';

  @override
  String get notificationsHint =>
      'Les nouvelles notifications apparaîtront ici';

  @override
  String get notificationRenderError =>
      'Erreur d\'affichage de la notification';

  @override
  String get justNow => 'À l\'instant';

  @override
  String agoDays(Object count) {
    return 'Il y a $count jour(s)';
  }

  @override
  String agoHours(Object count) {
    return 'Il y a $count heure(s)';
  }

  @override
  String agoMinutes(Object count) {
    return 'Il y a $count minute(s)';
  }

  @override
  String get documentSingle => 'Document';

  @override
  String get rdvAudience => 'Audience tribunal';

  @override
  String get rdvConsultation => 'Consultation';

  @override
  String get rdvReunion => 'Réunion de préparation';

  @override
  String get rdvSignature => 'Signature documents';

  @override
  String get rdvGeneric => 'Rendez-vous';

  @override
  String get quickAudiences => 'Audiences';

  @override
  String get quickJudicialSteps => 'Étapes judiciaires';
}
