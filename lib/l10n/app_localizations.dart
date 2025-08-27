import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Cabinet Avocat'**
  String get appTitle;

  /// No description provided for @notifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @profile.
  ///
  /// In fr, this message translates to:
  /// **'Mon Profil'**
  String get profile;

  /// No description provided for @nextAppointment.
  ///
  /// In fr, this message translates to:
  /// **'Prochain RDV'**
  String get nextAppointment;

  /// No description provided for @documents.
  ///
  /// In fr, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @recentDocuments.
  ///
  /// In fr, this message translates to:
  /// **'Documents récents'**
  String get recentDocuments;

  /// No description provided for @recentNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications récentes'**
  String get recentNotifications;

  /// No description provided for @quickActions.
  ///
  /// In fr, this message translates to:
  /// **'Actions rapides'**
  String get quickActions;

  /// No description provided for @settings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue de l\'application'**
  String get language;

  /// No description provided for @noNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification'**
  String get noNotifications;

  /// No description provided for @noEvents.
  ///
  /// In fr, this message translates to:
  /// **'Aucun événement à venir'**
  String get noEvents;

  /// No description provided for @loading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement...'**
  String get loading;

  /// No description provided for @myDocuments.
  ///
  /// In fr, this message translates to:
  /// **'Mes documents'**
  String get myDocuments;

  /// No description provided for @noCases.
  ///
  /// In fr, this message translates to:
  /// **'Aucune affaire trouvée'**
  String get noCases;

  /// No description provided for @noDocs.
  ///
  /// In fr, this message translates to:
  /// **'📂 Aucun document trouvé'**
  String get noDocs;

  /// No description provided for @openOrDownload.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir / Télécharger'**
  String get openOrDownload;

  /// No description provided for @error.
  ///
  /// In fr, this message translates to:
  /// **'Erreur'**
  String get error;

  /// No description provided for @documentUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Document indisponible (URL vide)'**
  String get documentUnavailable;

  /// No description provided for @cannotOpenUrl.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir l\'URL: {url}'**
  String cannotOpenUrl(Object url);

  /// No description provided for @caseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Affaire {number}'**
  String caseTitle(Object number);

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navAffaires.
  ///
  /// In fr, this message translates to:
  /// **'Mes affaires'**
  String get navAffaires;

  /// No description provided for @navFactures.
  ///
  /// In fr, this message translates to:
  /// **'Mes factures'**
  String get navFactures;

  /// No description provided for @navCalendrier.
  ///
  /// In fr, this message translates to:
  /// **'Calendrier'**
  String get navCalendrier;

  /// No description provided for @stats.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques'**
  String get stats;

  /// No description provided for @cases.
  ///
  /// In fr, this message translates to:
  /// **'Affaires'**
  String get cases;

  /// No description provided for @invoices.
  ///
  /// In fr, this message translates to:
  /// **'Factures'**
  String get invoices;

  /// No description provided for @upcomingEvents.
  ///
  /// In fr, this message translates to:
  /// **'Prochains événements'**
  String get upcomingEvents;

  /// No description provided for @noRecentDocs.
  ///
  /// In fr, this message translates to:
  /// **'Aucun document récent'**
  String get noRecentDocs;

  /// No description provided for @dashboard.
  ///
  /// In fr, this message translates to:
  /// **'Tableau de bord'**
  String get dashboard;

  /// No description provided for @hello.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour'**
  String get hello;

  /// No description provided for @contract.
  ///
  /// In fr, this message translates to:
  /// **'Contrat'**
  String get contract;

  /// No description provided for @close.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Accédez à vos affaires judiciaires'**
  String get loginSubtitle;

  /// No description provided for @loginUsernameHint.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre nom d\'utilisateur'**
  String get loginUsernameHint;

  /// No description provided for @loginPasswordHint.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre mot de passe'**
  String get loginPasswordHint;

  /// No description provided for @requiredField.
  ///
  /// In fr, this message translates to:
  /// **'Champ requis'**
  String get requiredField;

  /// No description provided for @signIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get signIn;

  /// No description provided for @secureAppTagline.
  ///
  /// In fr, this message translates to:
  /// **'Application sécurisée pour le suivi de vos affaires'**
  String get secureAppTagline;

  /// No description provided for @invalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'Identifiants invalides ou erreur de connexion'**
  String get invalidCredentials;

  /// No description provided for @connectionError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de connexion: {error}'**
  String connectionError(Object error);

  /// No description provided for @loadingProfile.
  ///
  /// In fr, this message translates to:
  /// **'Chargement du profil...'**
  String get loadingProfile;

  /// No description provided for @noProfile.
  ///
  /// In fr, this message translates to:
  /// **'Aucun profil trouvé'**
  String get noProfile;

  /// No description provided for @menu.
  ///
  /// In fr, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @client.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get client;

  /// No description provided for @notProvided.
  ///
  /// In fr, this message translates to:
  /// **'Non renseigné'**
  String get notProvided;

  /// No description provided for @notDefined.
  ///
  /// In fr, this message translates to:
  /// **'Non défini'**
  String get notDefined;

  /// No description provided for @personalInfo.
  ///
  /// In fr, this message translates to:
  /// **'Informations Personnelles'**
  String get personalInfo;

  /// No description provided for @contactInfo.
  ///
  /// In fr, this message translates to:
  /// **'Informations de Contact'**
  String get contactInfo;

  /// No description provided for @addresses.
  ///
  /// In fr, this message translates to:
  /// **'Adresses'**
  String get addresses;

  /// No description provided for @mainAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse principale'**
  String get mainAddress;

  /// No description provided for @secondaryAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse secondaire'**
  String get secondaryAddress;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @phone1.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone 1'**
  String get phone1;

  /// No description provided for @phone2.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone 2'**
  String get phone2;

  /// No description provided for @username.
  ///
  /// In fr, this message translates to:
  /// **'Nom d\'utilisateur'**
  String get username;

  /// No description provided for @firstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get lastName;

  /// No description provided for @logout.
  ///
  /// In fr, this message translates to:
  /// **'Déconnexion'**
  String get logout;

  /// No description provided for @languageUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Langue mise à jour'**
  String get languageUpdated;

  /// No description provided for @newBadge.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau'**
  String get newBadge;

  /// No description provided for @markAsRead.
  ///
  /// In fr, this message translates to:
  /// **'Marquer comme lu'**
  String get markAsRead;

  /// No description provided for @all.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get all;

  /// No description provided for @notificationsHint.
  ///
  /// In fr, this message translates to:
  /// **'Les nouvelles notifications apparaîtront ici'**
  String get notificationsHint;

  /// No description provided for @notificationRenderError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur d\'affichage de la notification'**
  String get notificationRenderError;

  /// No description provided for @justNow.
  ///
  /// In fr, this message translates to:
  /// **'À l\'instant'**
  String get justNow;

  /// No description provided for @agoDays.
  ///
  /// In fr, this message translates to:
  /// **'Il y a {count} jour(s)'**
  String agoDays(Object count);

  /// No description provided for @agoHours.
  ///
  /// In fr, this message translates to:
  /// **'Il y a {count} heure(s)'**
  String agoHours(Object count);

  /// No description provided for @agoMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Il y a {count} minute(s)'**
  String agoMinutes(Object count);

  /// No description provided for @documentSingle.
  ///
  /// In fr, this message translates to:
  /// **'Document'**
  String get documentSingle;

  /// No description provided for @rdvAudience.
  ///
  /// In fr, this message translates to:
  /// **'Audience tribunal'**
  String get rdvAudience;

  /// No description provided for @rdvConsultation.
  ///
  /// In fr, this message translates to:
  /// **'Consultation'**
  String get rdvConsultation;

  /// No description provided for @rdvReunion.
  ///
  /// In fr, this message translates to:
  /// **'Réunion de préparation'**
  String get rdvReunion;

  /// No description provided for @rdvSignature.
  ///
  /// In fr, this message translates to:
  /// **'Signature documents'**
  String get rdvSignature;

  /// No description provided for @rdvGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous'**
  String get rdvGeneric;

  /// No description provided for @quickAudiences.
  ///
  /// In fr, this message translates to:
  /// **'Audiences'**
  String get quickAudiences;

  /// No description provided for @quickJudicialSteps.
  ///
  /// In fr, this message translates to:
  /// **'Étapes judiciaires'**
  String get quickJudicialSteps;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
