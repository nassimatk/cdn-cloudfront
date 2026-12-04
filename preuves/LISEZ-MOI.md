# Captures d'écran à faire (à placer dans ce dossier)

| Fichier suggéré | Contenu |
|---|---|
| `01-test1-cloudfront-200.png` | Terminal Git Bash : `curl -I` sur CloudFront → 200 OK + application/pdf |
| `02-test2-s3-403.png` | Terminal : `curl -I` sur S3 direct → 403 Forbidden |
| `03-test3-miss.png` | Terminal : 1re requête → `X-Cache: Miss from cloudfront` |
| `04-test3-hit.png` | Terminal : 2e requête → `X-Cache: Hit from cloudfront` + `Age` |
| `05-console-s3.png` | Console AWS : bucket avec « Bloquer tout l'accès public » activé |
| `06-console-cloudfront.png` | Console AWS : distribution au statut Deployed + OAC |
| `07-site-demo.png` | Navigateur : page index.html servie par CloudFront |
| `08-cleanup.png` | Console AWS vide après cleanup.sh |

Le fichier `resultats-tests.txt` est généré automatiquement par `scripts/test.sh`.
Conseil : incluez la date/heure et l'URL dans chaque capture.
