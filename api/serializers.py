
from rest_framework import serializers
from .models import *
from .models import TypeAffaire, StatutAffaire
from rest_framework_simplejwt.serializers import TokenObtainPairSerializer



class ContratSerializer(serializers.ModelSerializer):
    class Meta:
        model = Contrat
        fields = ['idcontrat', 'fichier']


#socité / particulier
class ClientProfileSerializer(serializers.ModelSerializer):
    contrat = serializers.SerializerMethodField()
    type_client = serializers.SerializerMethodField()
    username = serializers.CharField(source='user.username', read_only=True)

    class Meta:
        model = Client
        fields = [
            'idclient', 'username', 'nomclient', 'prenomclient', 'email',
            'numtel1', 'numtel2', 'adresse1', 'adresse2',
            'type_client', 'contrat'
        ]

    def get_type_client(self, obj):
        return obj.idtypeclient.libelletypeclient if obj.idtypeclient else None

    def get_contrat(self, obj):
        if obj.idtypeclient and obj.idtypeclient.libelletypeclient.lower() == 'societe':
            contrat = Contrat.objects.filter(idclient=obj).first()
            print("DEBUG contrat trouvé:", contrat)
            return ContratSerializer(contrat).data if contrat else None
        return None


# class ClientSerializer(serializers.ModelSerializer):
#     type_client = serializers.SerializerMethodField()
#
#     class Meta:
#         model = Client
#         fields = ['idclient', 'nomclient', 'adresseclient', 'idtypeclient', 'type_client', 'user']
#
#     def get_type_client(self, obj):
#         return obj.idtypeclient.libelletypeclient if obj.idtypeclient else None



#serializer personalisé pour limiter l'acces aux stuff

class MyTokenObtainPairSerializer(TokenObtainPairSerializer):
    @classmethod
    def get_token(cls, user):
        token = super().get_token(user)
        token['is_staff'] = user.is_staff
        token['username'] = user.username
        return token

    def validate(self, attrs):
        data = super().validate(attrs)
        data['is_staff'] = self.user.is_staff
        data['username'] = self.user.username
        return data


class FonctionClientSerializer(serializers.ModelSerializer):
    class Meta:
        model = FonctionClient
        fields = '__all__'

class OpposantSerializer(serializers.ModelSerializer):
    class Meta:
        model = Opposant
        fields = '__all__'

class ClientSerializer(serializers.ModelSerializer):
    class Meta:
        model = Client
        fields = '__all__'

class AffairejudiciaireSerializer(serializers.ModelSerializer):
    statut_courant = serializers.SerializerMethodField()
    role_client_libelle = serializers.SerializerMethodField()
    type_affaire_libelle = serializers.SerializerMethodField()
    client_nom = serializers.SerializerMethodField()
    dossier_complet = serializers.ReadOnlyField()
    avocat_demandeur_nom = serializers.CharField(required=False, allow_blank=True, allow_null=True)
    etape_actuelle = serializers.SerializerMethodField()
    

    class Meta:
        model = Affairejudiciaire
        fields = '__all__'
        #  champ  pour le role
        extra_fields = ['role_client_libelle', 'type_affaire_libelle', 'dossier_complet', 'client_nom', 'statut_courant', 'avocat_demandeur_nom']

    def get_statut_courant(self, obj):
        statut = StatutAffaire.objects.filter(idaffaire=obj, datefin__isnull=True).order_by('-datedebut').first()
        return statut.libellestatutaffaire if statut else "Non défini"

    def get_role_client_libelle(self, obj):
        if obj.idfonctionclient:
            return obj.idfonctionclient.libellefonction
        return "Non défini"

    def get_type_affaire_libelle(self, obj):
        # Priorité 1: Utiliser la classification basée sur le code du dossier
        if obj.code_dossier:
            try:
                from .services import ClassificationAffaireService
                classification = ClassificationAffaireService.get_classification_by_code(obj.code_dossier)
                if classification and classification.get('type'):
                    return classification['type']
            except:
                pass
            
            # Fallback: classification basée sur les règles simples
            code = obj.code_dossier
            if code.startswith("1") or code.startswith("6"):
                return "مدني"
            elif code.startswith("2") or code.startswith("3") or code.startswith("4"):
                return "جنائي"
            elif code.startswith("7"):
                return "إدارية"
            elif code.startswith("8"):
                return "تجاري"
        
        # Priorité 2: Utiliser le type d'affaire enregistré
        if obj.idtypeaffaire:
            return obj.idtypeaffaire.libelletypeaffaire
        
        return "Non défini"

    def get_client_nom(self, obj):
        if obj.idclient:
            nom = obj.idclient.nomclient or ""
            prenom = obj.idclient.prenomclient or ""
            
            # Éviter la duplication si nom et prénom sont identiques
            if nom and prenom and nom.strip() == prenom.strip():
                return nom.strip()
            elif nom and prenom:
                return f"{nom} {prenom}".strip()
            elif nom:
                return nom.strip()
            elif prenom:
                return prenom.strip()
            else:
                return "Non assigné"
        return "Non assigné"

    def get_numero_complet(self, obj):
        return f"{obj.numero_dossier}/{obj.code_dossier}/{obj.annee_dossier}"

    def get_etape_actuelle(self, obj):
        try:
            # Étape actuelle directement liée à l'affaire si disponible
            etape = getattr(obj, 'etape_actuelle', None)
            if not etape:
                # Fallback 1: première étape non terminée par ordre
                etape = (
                    Etapejudiciaire.objects.filter(idaffaire=obj, date_fin_effective__isnull=True)
                    .order_by('ordre_etape')
                    .first()
                )
            if not etape:
                # Fallback 2: dernière étape créée
                etape = (
                    Etapejudiciaire.objects.filter(idaffaire=obj)
                    .order_by('-date_debut_effective', '-datedebut', '-ordre_etape')
                    .first()
                )
            if not etape:
                return None

            libelle = (
                etape.idtypeetape.libelletypeetape if getattr(etape, 'idtypeetape', None) else f"Étape {etape.ordre_etape}"
            )
            return {
                'id': etape.idetape,
                'libelle': libelle,
                'libelle_fr': libelle,
                'libelle_ar': libelle,
                'ordre': etape.ordre_etape,
            }
        except Exception:
            return None




class EtapejudiciaireSerializer(serializers.ModelSerializer):
    observations = serializers.CharField(source='observations_etape', read_only=True)
    # Libellé lisible du type d'étape
    type_libelle = serializers.CharField(source='idtypeetape.libelletypeetape', read_only=True)
    # État simple déduit des dates
    etat = serializers.SerializerMethodField()

    class Meta:
        model = Etapejudiciaire
        fields = '__all__'

    def get_etat(self, obj):
        try:
            return 'Terminé' if getattr(obj, 'datefin', None) else 'En cours'
        except Exception:
            return None

class ExpertSerializer(serializers.ModelSerializer):
    class Meta:
        model = Expert
        fields = '__all__'

class FactureSerializer(serializers.ModelSerializer):
    class Meta:
        model = Facture
        fields = '__all__'

class HuissierSerializer(serializers.ModelSerializer):
    class Meta:
        model = Huissier
        fields = '__all__'

class PaiementhonorairesSerializer(serializers.ModelSerializer):
    class Meta:
        model = Paiementhonoraires
        fields = '__all__'

class ParticipationexpertetapeSerializer(serializers.ModelSerializer):
    class Meta:
        model = Participationexpertetape
        fields = '__all__'

class ParticipationhuissieretapeSerializer(serializers.ModelSerializer):
    class Meta:
        model = Participationhuissieretape
        fields = '__all__'

class ParticipationtemoinetapeSerializer(serializers.ModelSerializer):
    class Meta:
        model = Participationtemoinetape
        fields = '__all__'

class TemoinSerializer(serializers.ModelSerializer):
    class Meta:
        model = Temoin
        fields = '__all__'

class TypeInterventionSerializer(serializers.ModelSerializer):
    class Meta:
        model = TypeIntervention
        fields = '__all__'

class TribunalSerializer(serializers.ModelSerializer):
    class Meta:
        model = Tribunal
        fields = '__all__'

class TypeTribunalSerializer(serializers.ModelSerializer):
    class Meta:
        model = TypeTribunal
        fields = '__all__'

# Ajout pour les tables de statut et de type
class StatutAffairetribunalSerializer(serializers.ModelSerializer):
    class Meta:
        model = StatutAffairetribunal
        fields = '__all__'

class TypeClientSerializer(serializers.ModelSerializer):
    class Meta:
        model = TypeClient
        fields = '__all__'

class TypeAffaireSerializer(serializers.ModelSerializer):
    class Meta:
        model = TypeAffaire
        fields = '__all__'


class CategorieAffaireSerializer(serializers.ModelSerializer):
    class Meta:
        model = CategorieAffaire
        fields = '__all__'

class StatutAffaireSerializer(serializers.ModelSerializer):
    class Meta:
        model = StatutAffaire
        fields = '__all__'



class AffairetribunalSerializer(serializers.ModelSerializer):
    class Meta:
        model = Affairetribunal
        fields = '__all__'

class AudienceSerializer(serializers.ModelSerializer):
    class Meta:
        model = Audience
        fields = '__all__'

class AvocatSerializer(serializers.ModelSerializer):
    class Meta:
        model = Avocat
        fields = '__all__'


class AffaireOpposantAvocatSerializer(serializers.ModelSerializer):
    class Meta:
        model = AffaireOpposantAvocat
        fields = '__all__'


class TypeAffairePrincipaleSerializer(serializers.ModelSerializer):

    class Meta:
        model = TypeAffairePrincipale
        fields = '__all__'


class SousTypeAffaireSerializer(serializers.ModelSerializer):
    # Serializer pour le modèle SousTypeAffaire
    type_principale = TypeAffairePrincipaleSerializer(read_only=True)
    
    class Meta:
        model = SousTypeAffaire
        fields = '__all__'


class TypeAvertissementSerializer(serializers.ModelSerializer):
    class Meta:
        model = TypeAvertissement
        fields = '__all__'

class TypeDemandeSerializer(serializers.ModelSerializer):
    class Meta:
        model = TypeDemande
        fields = '__all__'

class StatutAudienceSerializer(serializers.ModelSerializer):
    class Meta:
        model = StatutAudience
        fields = '__all__'

class ClassificationAffaireResponseSerializer(serializers.Serializer):
    # Serializer pour la réponse de classification automatique
    type = serializers.CharField()
    categorie = serializers.CharField()
    description = serializers.CharField()
    couleurs = serializers.DictField()


class FichierSerializer(serializers.ModelSerializer):
    """Serializer pour les fichiers d'une affaire.

    Inclut une URL absolue si le contexte contient la requête.
    """
    url = serializers.SerializerMethodField()
    upload_par_username = serializers.CharField(source='upload_par.username', read_only=True)

    class Meta:
        model = Fichier
        fields = [
            'id',
            'nom_fichier',
            'type_fichier',
            'description',
            'date_upload',
            'version',
            'public',
            'upload_par_username',
            'url',
        ]

    def get_url(self, obj):
        request = self.context.get('request') if hasattr(self, 'context') else None
        if request and getattr(obj, 'fichier', None):
            try:
                return request.build_absolute_uri(obj.fichier.url)
            except Exception:
                return None
        return None


class NotificationSerializer(serializers.ModelSerializer):
    is_read = serializers.SerializerMethodField()

    class Meta:
        model = Notification
        fields = [
            'id', 'type', 'title', 'message', 'payload', 'deep_link',
            'level', 'affaire', 'created_at', 'read_at', 'is_read'
        ]

    def get_is_read(self, obj):
        return obj.read_at is not None


class DeviceSerializer(serializers.ModelSerializer):
    class Meta:
        model = Device
        fields = ['token', 'platform']

