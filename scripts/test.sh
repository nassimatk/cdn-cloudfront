#!/usr/bin/env bash
# Exécute les 3 tests et enregistre le résultat dans preuves/resultats-tests.txt
set -uo pipefail
source "$(dirname "$0")/config.sh"
cd "$ROOT_DIR"
[ -f "$STATE_FILE" ] || { echo "Pas de .state : lancez d'abord deploy.sh"; exit 1; }
source "$STATE_FILE"

OUT="preuves/resultats-tests.txt"
mkdir -p preuves
: > "$OUT"
log() { echo "$@" | tee -a "$OUT"; }
hdr() { grep -i "^$1:" | head -1 | tr -d '\r'; }
PASS=0; FAIL=0
check() { if [ "$1" = "ok" ]; then log "   --> RÉUSSI : $2"; PASS=$((PASS+1)); else log "   --> ÉCHEC  : $2"; FAIL=$((FAIL+1)); fi; }

log "Date : $(date)"
log "CloudFront : https://${DIST_DOMAIN}"
log "Bucket S3  : ${BUCKET}"
log ""

# ---------- TEST 1 ----------
URL="https://${DIST_DOMAIN}/cours/cloud-intro.pdf"
log "=== TEST 1 : téléchargement via CloudFront ==="
log "\$ curl -I $URL"
R1="$(curl -sI "$URL" | tr -d '\r')"
log "$R1"
if echo "$R1" | head -1 | grep -q " 200"; then
  check ok "HTTP 200 via CloudFront"
else check ko "HTTP 200 attendu"; fi
echo "$R1" | grep -qi "content-type: application/pdf" && check ok "Content-Type = application/pdf" || check ko "Content-Type PDF attendu"
log ""

# ---------- TEST 2 ----------
S3URL="https://${S3_DOMAIN}/cours/cloud-intro.pdf"
log "=== TEST 2 : accès direct au bucket S3 ==="
log "\$ curl -I $S3URL"
R2="$(curl -sI "$S3URL" | tr -d '\r')"
log "$R2"
if echo "$R2" | head -1 | grep -q " 403"; then
  check ok "HTTP 403 : accès direct refusé"
else check ko "HTTP 403 attendu"; fi
log ""

# ---------- TEST 3 ----------
# Fichier neuf pour garantir un premier passage en Miss
TS="$(date +%s)"
KEY="cours/test-cache-${TS}.pdf"
aws s3 cp contenu/cours/cloud-intro.pdf "s3://${BUCKET}/${KEY}" --content-type application/pdf >/dev/null
CURL3="https://${DIST_DOMAIN}/${KEY}"
log "=== TEST 3 : mise en cache (Miss puis Hit) ==="
log "\$ curl -I $CURL3   (requête 1)"
R3A="$(curl -sI "$CURL3" | tr -d '\r')"
log "$R3A"
sleep 2
log "\$ curl -I $CURL3   (requête 2)"
R3B="$(curl -sI "$CURL3" | tr -d '\r')"
log "$R3B"
X1="$(echo "$R3A" | hdr x-cache)"; X2="$(echo "$R3B" | hdr x-cache)"
echo "$X1" | grep -qi "Miss from cloudfront" && check ok "Requête 1 : Miss" || check ko "Miss attendu à la requête 1 ($X1)"
echo "$X2" | grep -qi "Hit from cloudfront"  && check ok "Requête 2 : Hit (cache)" || check ko "Hit attendu à la requête 2 ($X2)"
log "   $(echo "$R3B" | hdr age)"
aws s3 rm "s3://${BUCKET}/${KEY}" >/dev/null

log ""
log "=== BILAN : ${PASS} réussis, ${FAIL} échecs ==="
log "Résultats enregistrés dans $OUT"
[ "$FAIL" -eq 0 ]
