
# CoursCloud — Projet 2 : Bibliothèque de supports de cours via un CDN

**Services AWS :** Amazon S3, Amazon CloudFront, IAM, OAC  
**Groupe :** Taikouk Nassima, Khadija Oubaha, Safa Belhoufrt, Noura Chninif  
**Établissement :** Faculté des Sciences Ibn Zohr, Centre d'Excellence  
**Filière :** Ingénierie logicielle (M3)  
**Module :** Cloud Computing

## 1. Présentation

CoursCloud est une bibliothèque numérique permettant aux étudiants
de consulter, rechercher et télécharger des supports de cours au
format PDF.

Le projet repose sur Amazon S3 pour le stockage privé des documents
et Amazon CloudFront pour leur distribution sécurisée via un CDN.

## 2. Démonstration en ligne

**Site web :** https://d3j1hiakcjcwsv.cloudfront.net/

La bibliothèque est accessible depuis un navigateur web, sans compte
AWS et sans installation supplémentaire.

### Fonctionnalités

- Interface moderne, professionnelle et responsive.
- Consultation des supports de cours.
- Recherche dynamique des documents.
- Téléchargement des fichiers PDF.
- Test du cache CloudFront.
- Affichage des en-têtes HTTP X-Cache et Age.
- Vérification de la sécurité du stockage S3.
- Présentation de l'infrastructure AWS.

## 3. Objectifs du projet

Démontrer que :

1. Un PDF est téléchargeable via CloudFront (HTTP 200).
2. L'accès public direct au bucket S3 est refusé (HTTP 403).
3. Deux requêtes successives démontrent le fonctionnement du cache :
   - `X-Cache: Miss from cloudfront`
   - `X-Cache: Hit from cloudfront`

## 4. Architecture

![Architecture du projet](architecture/diagramme.png)

L'utilisateur accède à la bibliothèque via CloudFront en HTTPS.
CloudFront communique avec le bucket S3 privé grâce à Origin Access
Control (OAC).

Le bucket S3 n'est pas directement accessible au public.

| Composant | Rôle |
|---|---|
| Amazon S3 | Stockage privé des PDF et de la page HTML |
| Amazon CloudFront | Distribution CDN et mise en cache |
| OAC | Authentification des requêtes CloudFront vers S3 |
| Bucket Policy | Autorisation de lecture pour CloudFront |
| IAM | Gestion des identités et des permissions |
| AWS CLI | Automatisation du déploiement |

## 5. Technologies utilisées

- Amazon Web Services (AWS)
- HTML5, CSS3 et JavaScript
- AWS CLI v2
- Bash
- Git et GitHub

Aucun serveur applicatif ni framework JavaScript n'est nécessaire.

## 6. Prérequis (Windows + Git Bash)

1. AWS CLI v2 : https://aws.amazon.com/cli/
2. Git Bash : https://git-scm.com/
3. Un compte AWS actif.
4. Un utilisateur IAM disposant des permissions nécessaires.

Les politiques IAM utilisées pour ce projet sont :

- `AmazonS3FullAccess`
- `CloudFrontFullAccess`

Des permissions plus limitées et des identifiants temporaires
sont recommandés lorsque cela est possible.

Vérifier les installations :

```bash
git --version
aws --version
```

Configurer AWS CLI :

```bash
aws configure
```

Informations demandées :

```text
AWS Access Key ID     : Votre identifiant IAM
AWS Secret Access Key : Votre clé secrète
Default region name   : eu-north-1
Default output format : json
```

Vérifier la connexion :

```bash
aws sts get-caller-identity
aws configure get region
```

Ne jamais partager les clés AWS ni les publier sur GitHub.

## 7. Installation du projet

```bash
git clone https://github.com/nassimatk/cdn-cloudfront.git
cd cdn-cloudfront
git checkout dev
```

Pour récupérer les dernières modifications :

```bash
git pull --ff-only origin dev
```

## 8. Configuration AWS

| Paramètre | Valeur |
|---|---|
| Région AWS | eu-north-1 |
| Localisation | Stockholm, Suède |
| Stockage | Amazon S3 privé |
| CDN | Amazon CloudFront |
| Sécurité | Origin Access Control (OAC) |
| Politique de cache | Managed-CachingOptimized |
| Price Class | PriceClass_100 |
| Protocole | HTTPS |

La région initiale `eu-west-1` a été remplacée par `eu-north-1`
en raison des restrictions régionales du compte AWS utilisé.

Le nom du bucket est généré automatiquement :

```text
cours-library-fsiz-<ID_DU_COMPTE_AWS>
```

La configuration est définie dans `scripts/config.sh`.

## 9. Déploiement

Ouvrir Git Bash dans le dossier du projet.

Pour une nouvelle infrastructure :

```bash
bash scripts/deploy.sh
```

Le script réalise automatiquement les étapes suivantes :

1. Création du bucket S3 privé.
2. Chargement des PDF et de la page HTML.
3. Création de l'Origin Access Control.
4. Création de la distribution CloudFront.
5. Application de la Bucket Policy.
6. Attente de l'activation de CloudFront.
7. Affichage de l'URL du site.

Les informations de déploiement sont sauvegardées localement
dans le fichier `.state`.

**Attention :** ne pas relancer le déploiement si l'infrastructure
existe déjà.

En cas d'échec partiel, vérifier les ressources existantes avant
de reprendre le déploiement.

## 10. Tests et validation

Exécuter les tests automatisés :

```bash
bash scripts/test.sh
```

### Résultats obtenus

| Test | Résultat | Statut |
|---|---|---|
| Accès au site CloudFront | HTTP 200 | Réussi |
| Téléchargement du PDF via CloudFront | HTTP 200 | Réussi |
| Accès public direct à S3 | HTTP 403 | Réussi |
| Première requête | Miss from cloudfront | Réussi |
| Deuxième requête | Hit from cloudfront | Réussi |

**Bilan : 5 tests réussis, 0 échec.**

Les résultats détaillés sont enregistrés dans :

```text
preuves/resultats-tests.txt
```

## 11. Mise à jour de l'interface

Le nouveau design CoursCloud est intégré dans :

```text
contenu/index.html
```

Pour publier une modification de l'interface sans recréer
l'infrastructure AWS :

```bash
source scripts/config.sh
source .state

mkdir -p .build

sed "s|__S3_DOMAIN__|${S3_DOMAIN}|g" contenu/index.html > .build/index.html

aws s3 cp ".build/index.html" "s3://${BUCKET}/index.html" \
  --content-type "text/html; charset=utf-8"
```

Actualiser le cache CloudFront :

```bash
aws cloudfront create-invalidation \
  --distribution-id "$DIST_ID" \
  --paths "/" "/index.html"
```

Après la fin de l'invalidation, actualiser le navigateur.

Cette procédure conserve le bucket S3, la distribution CloudFront,
l'OAC et l'URL du site.

## 12. Structure du projet

```text
cdn-cloudfront/
├── README.md
├── .gitignore
├── architecture/
│   └── diagramme.png
├── contenu/
│   ├── index.html
│   └── cours/
│       ├── cloud-intro.pdf
│       ├── reseaux.pdf
│       └── bases-de-donnees.pdf
├── scripts/
│   ├── config.sh
│   ├── deploy.sh
│   ├── test.sh
│   └── cleanup.sh
├── preuves/
│   ├── LISEZ-MOI.md
│   └── resultats-tests.txt
└── rapport/
    └── rapport.docx
```

## 13. Sécurité

Le bucket Amazon S3 est configuré avec les quatre paramètres
de blocage de l'accès public :

- BlockPublicAcls
- IgnorePublicAcls
- BlockPublicPolicy
- RestrictPublicBuckets

CloudFront est autorisé à récupérer les documents grâce à OAC
et à une Bucket Policy limitée à la distribution du projet.

Les fichiers locaux suivants ne doivent pas être publiés :

```text
.state
.build/
```

Ne jamais publier les clés d'accès AWS, les mots de passe
ou les informations bancaires.

## 14. Problèmes fréquents

| Symptôme | Cause / solution |
|---|---|
| `Unable to locate credentials` | Vérifier la configuration AWS CLI. |
| `AccessDenied` avec explicit deny SCP | Vérifier la région autorisée par le compte AWS. |
| `The user-provided path does not exist` | Utiliser le chemin relatif `.build/index.html` sous Git Bash. |
| HTTP 403 sur CloudFront | Vérifier le statut de la distribution, l'OAC et la Bucket Policy. |
| HTTP 403 sur S3 | Comportement attendu : le bucket est privé. |
| Hit dès la première requête | Ressource déjà présente dans le cache. Utiliser une nouvelle ressource de test. |
| `BucketAlreadyOwnedByYou` | Vérifier les ressources existantes avant de relancer le déploiement. |
| Ancien design encore affiché | Effectuer une invalidation CloudFront. |
| `cleanup.sh` est long | CloudFront doit être désactivé avant sa suppression. |

## 15. Travail en équipe

La branche de développement principale est `dev`.

Les membres de l'équipe peuvent consulter et tester le site
directement depuis son URL CloudFront, sans posséder de compte AWS.

Pour modifier le code, utiliser des branches dédiées et intégrer
les changements dans `dev` après validation.

Les clés d'accès AWS ne doivent jamais être partagées entre
les membres.

## 16. Gestion des coûts

Le projet utilise un compte AWS Free Plan disposant initialement
de 100 USD de crédits offerts.

Afin de limiter les risques de facturation :

- Conserver le plan gratuit.
- Ne pas passer au Paid Plan.
- Surveiller les crédits disponibles.
- Éviter les déploiements inutiles.
- Protéger les identifiants AWS.
- Supprimer les ressources après la soutenance.

Les conditions du plan gratuit sont disponibles sur :

https://aws.amazon.com/free/

## 17. Nettoyage des ressources

Cette opération doit être effectuée uniquement après
la démonstration et la soutenance.

```bash
bash scripts/cleanup.sh
```

Le script permet de supprimer les ressources AWS du projet.

Vérifier ensuite dans la console AWS que la distribution CloudFront,
l'OAC et le bucket S3 ont bien été supprimés.

Supprimer également les clés IAM devenues inutiles.


**CoursCloud — Projet 2 Cloud Computing**

Faculté des Sciences Ibn Zohr — Centre d'Excellence  
Ingénierie logicielle (M3)