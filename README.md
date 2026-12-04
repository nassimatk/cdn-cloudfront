# Projet 2 : Distribuer une bibliothèque de supports de cours via un CDN

**Services AWS** : S3, CloudFront
**Groupe** : Taikouk Nassima, Khadija Oubaha, Safa Belhoufrt, Noura Chninif
**Établissement** : Faculté des Sciences Ibn Zohr, Centre d'Excellence, Ingénierie logicielle (M3)

## Objectif

Démontrer que :
1. Un PDF est téléchargeable via **CloudFront** (HTTP 200).
2. L'accès direct au bucket **S3** est refusé (HTTP 403).
3. Deux requêtes successives montrent la mise en cache : `X-Cache: Miss from cloudfront` puis `X-Cache: Hit from cloudfront`.

## Architecture

![architecture](architecture/diagramme.png)

## Prérequis (Windows + Git Bash)

1. **AWS CLI v2** installé : https://aws.amazon.com/cli/ (vérifier : `aws --version`)
2. **Git Bash** (fourni avec Git for Windows). `curl` y est déjà inclus.
3. Un **utilisateur IAM** avec une clé d'accès (éviter le compte root). Droits suffisants pour ce projet : `AdministratorAccess` sur un compte d'étude, ou au minimum S3 + CloudFront.
4. Configurer les identifiants **sur votre machine** (ne jamais les partager ni les publier sur GitHub) :
   ```bash
   aws configure          # Access Key, Secret Key, région eu-west-1, format json
   aws sts get-caller-identity
   ```

## Exécution pas à pas

Ouvrir **Git Bash** dans le dossier du projet, puis :

```bash
# 1. Déployer (S3 privé + OAC + CloudFront + bucket policy). Dure 5 à 15 min.
bash scripts/deploy.sh

# 2. Lancer les 3 tests (résultats dans preuves/resultats-tests.txt)
bash scripts/test.sh

# 3. Ouvrir le site de démonstration
#    L'URL https://xxxx.cloudfront.net/ est affichée à la fin de deploy.sh

# 4. Faire les captures d'écran (voir preuves/LISEZ-MOI.md)

# 5. IMPORTANT : tout supprimer à la fin
bash scripts/cleanup.sh
```

Le nom du bucket est généré automatiquement : `cours-library-fsiz-<ID_DU_COMPTE_AWS>` (donc unique).
La région par défaut est `eu-west-1` (modifiable dans `scripts/config.sh`).

## Contenu du dossier

```
projet2-cdn-cloudfront/
├── README.md
├── architecture/diagramme.png
├── contenu/            PDF de démonstration + index.html
├── scripts/            config.sh, deploy.sh, test.sh, cleanup.sh
├── preuves/            captures d'écran + resultats-tests.txt (généré)
└── rapport/rapport.docx
```

## Problèmes fréquents

| Symptôme | Cause / solution |
|---|---|
| `Unable to locate credentials` | Refaire `aws configure` |
| `403` aussi sur l'URL CloudFront | Distribution pas encore `Deployed`, ou bucket policy absente. Attendre quelques minutes. |
| Test 3 : `Hit` dès la 1re requête | Fichier déjà demandé auparavant. `test.sh` utilise un fichier neuf à chaque exécution, relancez-le. |
| `BucketAlreadyOwnedByYou` | Un déploiement précédent existe. Lancer `cleanup.sh` (ou supprimer manuellement). |
| `.sh` : `\r: command not found` | Fichiers convertis en CRLF. Exécuter `sed -i 's/\r$//' scripts/*.sh` |
| `cleanup.sh` est long | Normal : CloudFront doit se désactiver (5 à 15 min) avant suppression. |

## Coûts

Dans les limites du Free Tier AWS (S3 : quelques Mo ; CloudFront : 1 To de sortie/mois, 10 M requêtes), ce projet est gratuit ou quasi gratuit. Lancez tout de même `cleanup.sh` après la démonstration.
