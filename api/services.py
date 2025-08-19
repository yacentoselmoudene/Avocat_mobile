# from .models import TypeAffairePrincipale, SousTypeAffaire, CategorieAffaire, Tribunal, TypeTribunal
from django.core.exceptions import ObjectDoesNotExist
from datetime import date, timedelta
from django.db.models import Q
from .models import *
from django.db import transaction

# Notifications: service central
try:
    from .fcm import send_push
except Exception:
    # En dev sans config FCM, on laisse passer
    def send_push(tokens, title, body, data=None):
        return 0


class NotificationService:
    @staticmethod
    @transaction.atomic
    def create(user, type_, title, message, *, affaire=None, payload=None, deep_link=None, level='info', actor_user=None, send_push_now=True):
        """Crée une notification persistée et envoie un push FCM (optionnel)."""
        notif = Notification.objects.create(
            user=user,
            type=type_,
            title=title,
            message=message,
            payload=payload or {},
            deep_link=deep_link or {},
            level=level,
            affaire=affaire,
            actor_user=actor_user,
        )

        if send_push_now:
            tokens = list(Device.objects.filter(user=user).values_list('token', flat=True))
            if tokens:
                data = {
                    'type': type_,
                    'notification_id': str(notif.id),
                    'affaire_id': str(getattr(affaire, 'idaffaire', '')) if affaire else '',
                    'deep_link_route': (deep_link or {}).get('route', ''),
                    # Les params doivent être des strings côté FCM data
                    'deep_link_params': str((deep_link or {}).get('params', {})),
                }
                try:
                    send_push(tokens, title, message, data)
                except Exception:
                    # On n'échoue pas la transaction de notif si FCM a un souci
                    pass

        return notif




class ClassificationAffaireService:
    @classmethod
    def get_classification_by_code(cls, code):
        try:
            # join auto
            cat = CategorieAffaire.objects.select_related('sous_type__type_principale').get(code=code)
            return {
                "type": cat.sous_type.type_principale.libelle,
                "categorie": cat.sous_type.libelle,
                "detail": cat.libelle
            }
        except CategorieAffaire.DoesNotExist:
            return None

    @classmethod
    def get_suggestions_by_code(cls, code):
        # suggestions basées sur code partiel
        suggestions = CategorieAffaire.objects.filter(code__startswith=code)[:10]
        return [
            {
                "code": s.code,
                "libelle": s.libelle,
                "categorie": s.sous_type.libelle,
                "type": s.sous_type.type_principale.libelle
            } for s in suggestions
        ]

# sugg des tribinaux selon type d'aff
class TribunalSuggestionService:

    @classmethod
    def get_tribunaux_by_type_affaire(cls, type_affaire_code):
         # selon le code du type d'affaire

        try:
            #  le type d'affaire principale
            type_affaire = TypeAffairePrincipale.objects.get(code=type_affaire_code)
            
            # Logique de suggestion selon le type d'affaire
            tribunaux = cls._get_tribunaux_by_category(type_affaire.libelle)
            
            return {
                "type_affaire": type_affaire.libelle,
                "tribunaux": tribunaux
            }
        except TypeAffairePrincipale.DoesNotExist:
            return None
    
    @classmethod
    def get_tribunaux_by_classification(cls, classification_data):
        # selon la classification complète

        if not classification_data:
            return None
            
        type_affaire = classification_data.get('type', '')
        tribunaux = cls._get_tribunaux_by_category(type_affaire)
        
        return {
            "classification": classification_data,
            "tribunaux": tribunaux
        }
    
    @classmethod
    def get_tribunaux_appel_by_classification(cls, classification_data):
        # Pour l'appel, retourner uniquement les cours d'appel
        if not classification_data:
            return None
            
        type_affaire = classification_data.get('type', '')
        tribunaux = cls._get_tribunaux_appel_by_category(type_affaire)
        
        return {
            "classification": classification_data,
            "tribunaux": tribunaux
        }
    
    @classmethod
    def _get_tribunaux_by_category(cls, type_affaire):

        tribunaux = []
        
        # Mapping des types d'affaires vers les types de tribunaux
        type_mapping = {
            'مدني': ['TPI', 'CA'],
            'جنائي': ['TRIB_PENAL', 'CA'],
            'إدارية': ['TRIB_ADMIN', 'CA'],
            'تجاري': ['TRIB_COM', 'CA'],
            'تنفيذات': ['TPI', 'CA'],
            'تبليغات': ['TPI'],

            'مؤسسة الرئيس وغرفة المشورة': ['TPI', 'CA'],
            'المدني': ['TPI', 'CA'],
            'الأكرية': ['TPI', 'CA'],
            'العقار': ['TPI', 'CA'],
            'الاجتماعي': ['TPI', 'CA'],
            'الأحوال الشخصية': ['TPI', 'CA'],
            'قضاء القرب': ['TPI', 'CA'],
            'العمالي': ['TPI', 'CA'],
            'التحكيم': ['TPI', 'CA'],
            'الزجري': ['TRIB_PENAL', 'CA'],
            'الجنحي': ['TRIB_PENAL', 'CA'],
            'الجنائي': ['TRIB_PENAL', 'CA'],
            'الأسرة': ['TPI', 'CA'],
            'التحقيق': ['TRIB_PENAL', 'CA'],
            'النيابة العامة': ['TRIB_PENAL', 'CA'],
            'الخبرة': ['TPI', 'CA'],
            'الصلح': ['TPI', 'CA'],
            'التقادم': ['TPI', 'CA'],
            'الطعون': ['CA', 'CC'],
            'الشكايات': ['TRIB_PENAL', 'CA'],
            'المحاضر': ['TRIB_PENAL', 'CA'],
            'المحاكم الإدارية': ['TRIB_ADMIN', 'CA'],
            'محاكم الاستئناف الإدارية': ['TRIB_ADMIN', 'CA'],
            'التبليغ': ['TPI'],
            'التنفيذ': ['TPI', 'CA'],
            'شعبة الإستعجالي': ['TPI', 'CA'],
            'شعبة الموضوع': ['TPI', 'CA'],
            'شعبة صعوبات المقاولة': ['TRIB_COM', 'CA'],
        }
        
        # le type de tribunal selon le type d'affaire par defaut tpi et ca
        tribunal_types = type_mapping.get(type_affaire, ['TPI', 'CA'])
        
        # Récupérer les tribunaux correspondants
        for tribunal_type in tribunal_types:
            try:
                # SELECT * FROM type_tribunal WHERE code_type = 'TPI';
                # SELECT * FROM tribunal WHERE idtypetribunal_id = 1;
                type_tribunal = TypeTribunal.objects.get(code_type=tribunal_type)
                tribunaux_du_type = Tribunal.objects.filter(idtypetribunal=type_tribunal)
                
                for tribunal in tribunaux_du_type:
                    tribunaux.append({
                        'id': tribunal.idtribunal,
                        'nom': tribunal.nomtribunal,
                        'ville': tribunal.villetribunal,
                        'type': tribunal.idtypetribunal.libelletypetribunal,
                        'niveau': tribunal.idtypetribunal.niveau,
                        'adresse': tribunal.adressetribunal,
                        'telephone': tribunal.telephonetribunal
                    })
            except TypeTribunal.DoesNotExist:
                continue
        
        return tribunaux

    @classmethod
    def _get_tribunaux_appel_by_category(cls, type_affaire):
        # Pour l'appel, retourner uniquement les cours d'appel (CA)
        tribunaux = []
        
        try:
            # Récupérer uniquement les cours d'appel
            type_tribunal = TypeTribunal.objects.get(code_type='CA')
            tribunaux_appel = Tribunal.objects.filter(idtypetribunal=type_tribunal)
            
            for tribunal in tribunaux_appel:
                tribunaux.append({
                    'id': tribunal.idtribunal,
                    'nom': tribunal.nomtribunal,
                    'ville': tribunal.villetribunal,
                    'type': tribunal.idtypetribunal.libelletypetribunal,
                    'niveau': tribunal.idtypetribunal.niveau,
                    'adresse': tribunal.adressetribunal,
                    'telephone': tribunal.telephonetribunal
                })
        except TypeTribunal.DoesNotExist:
            pass
        
        return tribunaux
    
    @classmethod
    def get_villes_disponibles(cls, tribunaux):
         # la liste des villes disponibles pour les tribunaux suggérés
        villes = set()
        for tribunal in tribunaux:
            if tribunal.get('ville'):
                villes.add(tribunal['ville'])
        return sorted(list(villes))
    
    @classmethod
    def filter_tribunaux_by_ville(cls, tribunaux, ville):

        return [t for t in tribunaux if t.get('ville') == ville]








# services etapes

def get_etapes_phase_initiale(affaire):
    """Obtenir les étapes selon le rôle du client en phase initiale"""
    
    # Déterminer le rôle du client
    role_client = get_role_client_from_fonction(affaire)
    
    # Classification de l'affaire
    classification = ClassificationAffaireService.get_classification_by_code(affaire.code_dossier) if affaire.code_dossier else None
    
    # DEBUG: Afficher la classification
    print(f"🔍 DEBUG get_etapes_phase_initiale:")
    print(f"   Code dossier: {affaire.code_dossier}")
    print(f"   Classification: {classification}")
    print(f"   Rôle client: {role_client}")
    
    # NOUVELLE LOGIQUE: Détection pénale par code dossier
    is_penal_by_code = False
    if affaire.code_dossier:
        code = affaire.code_dossier.upper()
        # Codes pénaux: 2, 3, 4, PEN, PENAL
        if (code.startswith('2') or code.startswith('3') or code.startswith('4') or 
            'PEN' in code or 'PENAL' in code):
            is_penal_by_code = True
            print(f"   ✅ Détecté comme pénal par code: {code}")
    
    if role_client == "demandeur":
        # Étapes pour le demandeur
        if (classification and classification.get('type') == 'PENAL') or is_penal_by_code:
            # Affaires pénales : étapes spécialisées (comme dans le frontend)
            etapes_base = [
                { 'libelle_ar': "شكاية", 'obligatoire': True, 'delai': 30, 'optionnel': False }
            ]
        elif classification and classification.get('type') == 'COMMERCIAL':
            # Affaires commerciales : avertissement optionnel, demande directe
            etapes_base = [
                { 'libelle_ar': "إنجاز إنذار", 'obligatoire': False, 'delai': 15, 'optionnel': True },
                { 'libelle_ar': "تقديم الشكاية", 'obligatoire': True, 'delai': 30, 'optionnel': False },
                { 'libelle_ar': "تقديم الدعوى مباشرة", 'obligatoire': True, 'delai': 45, 'optionnel': False }
            ]
        else:
            # Affaires civiles : avertissement optionnel
            etapes_base = [
                { 'libelle_ar': "إنجاز إنذار", 'obligatoire': False, 'delai': 15, 'optionnel': True },
                { 'libelle_ar': "تقديم الشكاية", 'obligatoire': True, 'delai': 30, 'optionnel': False },
                { 'libelle_ar': "تقديم الدعوى مباشرة", 'obligatoire': False, 'delai': 45, 'optionnel': True }
            ]
            
    else:  # opposant
        # Étapes pour l'opposant
        if (classification and classification.get('type') == 'PENAL') or is_penal_by_code:
            # Affaires pénales : étapes spécialisées (comme dans le frontend)
            etapes_base = [
                { 'libelle_ar': "استدعاء أو اعتقال", 'obligatoire': True, 'delai': 15, 'optionnel': False }
            ]
        else:
            # Affaires civiles/commerciales : avertissement optionnel
            etapes_base = [
                { 'libelle_ar': "استلام إنذار", 'obligatoire': False, 'delai': 15, 'optionnel': True },
                { 'libelle_ar': "استلام شكاية", 'obligatoire': True, 'delai': 45, 'optionnel': False },
                { 'libelle_ar': "استدعاء للمثول", 'obligatoire': True, 'delai': 30, 'optionnel': False }
            ]

    # Mettre à jour le champ optionnel
    for etape in etapes_base:
        etape['optionnel'] = not etape['obligatoire']
        etape['recommandee'] = not etape['obligatoire']  # Pour l'interface
        
    return etapes_base


def get_etapes_phase_procedure(affaire):
    """Obtenir les étapes selon le rôle du client en phase procédure"""
    role_client = get_role_client_from_fonction(affaire)
    
    # Classification de l'affaire
    classification = ClassificationAffaireService.get_classification_by_code(affaire.code_dossier) if affaire.code_dossier else None
    
    # DEBUG: Afficher la classification
    print(f"🔍 DEBUG get_etapes_phase_procedure:")
    print(f"   Code dossier: {affaire.code_dossier}")
    print(f"   Classification: {classification}")
    print(f"   Rôle client: {role_client}")
    
    # NOUVELLE LOGIQUE: Détection pénale par code dossier
    is_penal_by_code = False
    if affaire.code_dossier:
        code = affaire.code_dossier.upper()
        # Codes pénaux: 2, 3, 4, PEN, PENAL
        if (code.startswith('2') or code.startswith('3') or code.startswith('4') or 
            'PEN' in code or 'PENAL' in code):
            is_penal_by_code = True
            print(f"   ✅ Détecté comme pénal par code: {code}")
    
    # Gestion spéciale pour les affaires pénales
    if (classification and classification.get('type') == 'PENAL') or is_penal_by_code:
        if role_client == "demandeur":
            return [
                ("التحقيق الأولي", 60),      # Enquête préliminaire
                ("قرار النيابة العامة", 30),  # Décision du parquet
                ("جلسة المحاكمة", 45)        # Audience pénale
            ]
        else:  # opposant
            return [
                ("جلسة ودفاع", 60)           # Audience et défense
            ]
    
    # Logique normale pour les autres types d'affaires
    if role_client == "demandeur":
        return [
            ("أول جلسة", 60),
            ("تبليغ الاستدعاء", 75),
            ("جلسات", 90),
            ("مداولة", 105),
            ("حكم", 120)
        ]
    else:  # opposant
        return [
            ("تقديم تمثيل", 60),
            ("رد على المقال", 75),
            ("مداولة", 90),
            ("جلسات", 105),
            ("حكم", 120)
        ]


def get_role_client_from_fonction(affaire):
    """Déterminer le rôle client automatiquement selon la fonction"""
    if not affaire.idfonctionclient:
        return 'demandeur'  # Par défaut
    
    try:
        fonction = affaire.idfonctionclient.libellefonction.lower()
        
        # Mapping des fonctions vers les rôles
        if 'demandeur' in fonction or 'plaignant' in fonction or 'requérant' in fonction:
            return 'demandeur'
        elif 'opposant' in fonction or 'défendeur' in fonction or 'accusé' in fonction or 'mis en cause' in fonction:
            return 'opposant'
        else:
            return 'demandeur'  # Par défaut
    except AttributeError:
        return 'demandeur'  # Par défaut si erreur

def get_etape_actuelle_par_phase(affaire):
    """Déterminer l'étape actuelle selon la phase"""

    if hasattr(affaire, 'etape_actuelle') and affaire.etape_actuelle:
        return affaire.etape_actuelle
    

    phase = getattr(affaire, 'phase_processus', 'INITIALE')
    
    if phase == 'INITIALE':
        return get_etape_actuelle_initiale(affaire)
    elif phase == 'PROCEDURE':
        return get_etape_actuelle_procedure(affaire)
    elif phase == 'APPEL':
        return get_etape_actuelle_appel(affaire)
    elif phase == 'EXECUTION':
        return get_etape_actuelle_execution(affaire)
    else:
        return None


def get_etape_actuelle_initiale(affaire):
    """Déterminer l'étape actuelle en phase initiale"""
    etapes_phase = get_etapes_phase_initiale(affaire)
    role_client = get_role_client_from_fonction(affaire)

    for i, etape_data in enumerate(etapes_phase):
        libelle_etape = etape_data['libelle_ar']
        
        # D'abord, essayer de trouver une étape existante avec le bon type
        etape = Etapejudiciaire.objects.filter(
            idaffaire=affaire,
            idtypeetape__libelletypeetape=libelle_etape
        ).first()

        if etape and not etape.statutetape_set.filter(
                libellestatutetape='Terminee'
        ).exists():
            return etape
        
        # Si aucune étape n'existe, essayer de la créer
        if not etape:
            # Chercher le type d'étape correspondant
            from api.models import TypeEtape
            type_etape = TypeEtape.objects.filter(
                libelletypeetape=libelle_etape
            ).first()
            
            if type_etape:
                # Créer l'étape
                from datetime import date
                etape = Etapejudiciaire.objects.create(
                    idetape=f"etape_{i}_{affaire.idaffaire}_{hash(libelle_etape)}",
                    datedebut=date.today(),
                    idaffaire=affaire,
                    idtypeetape=type_etape,
                    delai_legal=etape_data.get('delai', 30),
                    ordre_etape=i,
                    etape_obligatoire=etape_data.get('obligatoire', True)
                )
                print(f"✅ Étape créée: {etape.idetape} avec type: {libelle_etape} (rôle: {role_client})")
                return etape
            else:
                print(f"❌ Type d'étape non trouvé pour: {libelle_etape} (rôle: {role_client})")

    return None


def get_etape_actuelle_procedure(affaire):
    """Déterminer l'étape actuelle en phase procédure"""
    etapes_phase = get_etapes_phase_procedure(affaire)
    role_client = get_role_client_from_fonction(affaire)

    for i, (libelle_etape, delai) in enumerate(etapes_phase):
        etape = Etapejudiciaire.objects.filter(
            idaffaire=affaire,
            idtypeetape__libelletypeetape=libelle_etape
        ).first()

        if etape and not etape.statutetape_set.filter(
                libellestatutetape='Terminee'
        ).exists():
            return etape
        
        # Si aucune étape n'existe, essayer de la créer
        if not etape:
            # Chercher le type d'étape correspondant
            from api.models import TypeEtape
            type_etape = TypeEtape.objects.filter(
                libelletypeetape=libelle_etape
            ).first()
            
            if type_etape:
                # Créer l'étape
                from datetime import date
                etape = Etapejudiciaire.objects.create(
                    idetape=f"etape_proc_{i}_{affaire.idaffaire}_{hash(libelle_etape)}",
                    datedebut=date.today(),
                    idaffaire=affaire,
                    idtypeetape=type_etape,
                    delai_legal=delai,
                    ordre_etape=i,
                    etape_obligatoire=True
                )
                print(f"✅ Étape procédure créée: {etape.idetape} avec type: {libelle_etape} (rôle: {role_client})")
                return etape
            else:
                print(f"❌ Type d'étape non trouvé pour: {libelle_etape} (rôle: {role_client})")

    return None


def get_etape_actuelle_appel(affaire):
    """Déterminer l'étape actuelle en phase appel"""
    return None


def get_etape_actuelle_execution(affaire):
    """Déterminer l'étape actuelle en phase exécution"""
    role_client = get_role_client_from_fonction(affaire)
    
    # Classification de l'affaire
    classification = ClassificationAffaireService.get_classification_by_code(affaire.code_dossier) if affaire.code_dossier else None
    
    # DEBUG: Afficher la classification
    print(f"🔍 DEBUG get_etape_actuelle_execution:")
    print(f"   Code dossier: {affaire.code_dossier}")
    print(f"   Classification: {classification}")
    print(f"   Rôle client: {role_client}")
    
    # NOUVELLE LOGIQUE: Détection pénale par code dossier
    is_penal_by_code = False
    if affaire.code_dossier:
        code = affaire.code_dossier.upper()
        # Codes pénaux: 2, 3, 4, PEN, PENAL
        if (code.startswith('2') or code.startswith('3') or code.startswith('4') or 
            'PEN' in code or 'PENAL' in code):
            is_penal_by_code = True
            print(f"   ✅ Détecté comme pénal par code: {code}")
    
    if (classification and classification.get('type') == 'PENAL') or is_penal_by_code:
        if role_client == "demandeur":
            libelle_etape = "تنفيذ القرار"  # Exécution de la décision
        else:  # opposant
            libelle_etape = "تنفيذ الحكم"   # Exécution du jugement
        
        # Chercher l'étape existante
        etape = Etapejudiciaire.objects.filter(
            idaffaire=affaire,
            idtypeetape__libelletypeetape=libelle_etape
        ).first()

        if etape and not etape.statutetape_set.filter(
                libellestatutetape='Terminee'
        ).exists():
            return etape
        
        # Si aucune étape n'existe, essayer de la créer
        if not etape:
            from api.models import TypeEtape
            type_etape = TypeEtape.objects.filter(
                libelletypeetape=libelle_etape
            ).first()
            
            if type_etape:
                from datetime import date
                etape = Etapejudiciaire.objects.create(
                    idetape=f"etape_exec_{affaire.idaffaire}_{hash(libelle_etape)}",
                    datedebut=date.today(),
                    idaffaire=affaire,
                    idtypeetape=type_etape,
                    delai_legal=30,
                    ordre_etape=0,
                    etape_obligatoire=True
                )
                print(f"✅ Étape exécution créée: {etape.idetape} avec type: {libelle_etape} (rôle: {role_client})")
                return etape
            else:
                print(f"❌ Type d'étape non trouvé pour: {libelle_etape} (rôle: {role_client})")

    return None


def avancer_etape(affaire):
    """Avancer automatiquement dans le workflow"""
    if affaire.etape_actuelle:
        # Terminer l'étape actuelle
        etape_actuelle = affaire.etape_actuelle
        etape_actuelle.date_fin_effective = date.today()
        etape_actuelle.save()

        # Créer le statut terminé
        StatutEtape.objects.create(
            idetape=etape_actuelle,
            libellestatutetape='Terminee',
            datedebut=date.today()
        )

        # Passer à l'étape suivante
        etape_suivante = Etapejudiciaire.objects.filter(
            idaffaire=affaire,
            ordre_etape__gt=etape_actuelle.ordre_etape
        ).order_by('ordre_etape').first()

        if etape_suivante:
            affaire.etape_actuelle = etape_suivante
            affaire.save()

            # Créer le statut en cours
            StatutEtape.objects.create(
                idetape=etape_suivante,
                libellestatutetape='En cours',
                datedebut=date.today()
            )

            return etape_suivante
        else:
            # Toutes les étapes sont terminées
            affaire.phase_processus = 'EXECUTION'
            affaire.save()
            return None


def terminer_etape(affaire):
    """Terminer l'étape actuelle et passer à la suivante"""
    if affaire.etape_actuelle:
        # Marquer l'étape actuelle comme terminée
        statut = StatutEtape.objects.create(
            idetape=affaire.etape_actuelle,
            libellestatutetape='Terminee',
            datedebut=date.today()
        )

        # Passer à l'étape suivante
        return avancer_etape(affaire)
    return None


def get_progression_phase(affaire):
    """Obtenir la progression complète de la phase actuelle"""
    if affaire.phase_processus == 'INITIALE':
        etapes_phase = get_etapes_phase_initiale(affaire)
    elif affaire.phase_processus == 'PROCEDURE':
        etapes_phase = get_etapes_phase_procedure(affaire)
    else:
        return []

    progression = []
    for etape_data in etapes_phase:
        # Gérer les deux formats : dictionnaire (phase initiale) et tuple (phase procédure)
        if isinstance(etape_data, dict):
            # Phase initiale : format dictionnaire
            libelle_etape = etape_data['libelle_ar']
            delai = etape_data['delai']
        elif isinstance(etape_data, tuple):
            # Phase procédure : format tuple (libelle, delai)
            libelle_etape = etape_data[0]
            delai = etape_data[1]
        else:
            continue  # Ignorer les formats non reconnus
            
        etape = Etapejudiciaire.objects.filter(
            idaffaire=affaire,
            idtypeetape__libelletypeetape=libelle_etape
        ).first()

        if etape:
            statut_actuel = etape.statutetape_set.filter(
                datefin__isnull=True
            ).first()

            etape_actuelle = get_etape_actuelle_par_phase(affaire)
            progression.append({
                'etape_id': etape.idetape,
                'libelle': libelle_etape,
                'delai': delai,
                'statut': statut_actuel.libellestatutetape if statut_actuel else 'En attente',
                'terminee': statut_actuel and statut_actuel.libellestatutetape == 'Terminee',
                'actuelle': etape_actuelle and etape.idetape == etape_actuelle.idetape
            })

    return progression


def synchroniser_statut_phase(affaire):
    """Synchroniser le statut avec la phase du workflow"""
    mapping_statut_phase = {
        'Enregistrée': 'INITIALE',
        'En cours d\'instruction': 'INITIALE',
        'En instance': 'PROCEDURE',
        'Jugée': 'PROCEDURE',
        'En appel': 'APPEL',
        'En cassation': 'APPEL',
        'Classée sans suite': 'EXECUTION',
        'Suspendue': 'INITIALE'
    }

    if affaire.idstatutaffaire:
        statut = affaire.idstatutaffaire.libellestatutaffaire
        if statut in mapping_statut_phase:
            affaire.phase_processus = mapping_statut_phase[statut]
            affaire.save()