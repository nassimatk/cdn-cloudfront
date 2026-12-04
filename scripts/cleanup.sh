#!/usr/bin/env bash
# Supprime TOUT : distribution CloudFront, OAC, bucket S3
set -uo pipefail
source "$(dirname "$0")/config.sh"
cd "$ROOT_DIR"
mkdir -p "$BUILD_DIR"
[ -f "$STATE_FILE" ] || { echo "Pas de .state : rien à nettoyer."; exit 0; }
source "$STATE_FILE"

echo "[1/5] Désactivation de la distribution $DIST_ID..."
ETAG="$(aws cloudfront get-distribution-config --id "$DIST_ID" --query ETag --output text | tr -d '\r')"
aws cloudfront get-distribution-config --id "$DIST_ID" --query DistributionConfig --output json \
  | sed 's/"Enabled": true/"Enabled": false/' > "$BUILD_DIR/dist-disabled.json"
aws cloudfront update-distribution --id "$DIST_ID" --if-match "$ETAG" \
  --distribution-config "file://.build/dist-disabled.json" >/dev/null

echo "[2/5] Attente du statut Deployed (désactivée), 5 à 15 min..."
aws cloudfront wait distribution-deployed --id "$DIST_ID"

echo "[3/5] Suppression de la distribution..."
ETAG="$(aws cloudfront get-distribution-config --id "$DIST_ID" --query ETag --output text | tr -d '\r')"
aws cloudfront delete-distribution --id "$DIST_ID" --if-match "$ETAG"

echo "[4/5] Suppression de l'OAC..."
OAC_ETAG="$(aws cloudfront get-origin-access-control --id "$OAC_ID" --query ETag --output text | tr -d '\r')"
aws cloudfront delete-origin-access-control --id "$OAC_ID" --if-match "$OAC_ETAG"

echo "[5/5] Vidage et suppression du bucket S3..."
aws s3 rb "s3://${BUCKET}" --force

rm -rf "$STATE_FILE" "$BUILD_DIR"
echo "Nettoyage terminé. Vérifiez dans la console AWS (S3 et CloudFront) qu'il ne reste rien."
