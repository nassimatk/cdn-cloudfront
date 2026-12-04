#!/usr/bin/env bash
# Déploie : S3 privé + OAC + CloudFront + bucket policy
set -euo pipefail
source "$(dirname "$0")/config.sh"
cd "$ROOT_DIR"
mkdir -p "$BUILD_DIR"

echo "== Compte : $ACCOUNT_ID | Région : $REGION | Bucket : $BUCKET =="

if [ -f "$STATE_FILE" ]; then
  echo "Un déploiement existe déjà (.state). Lancez d'abord scripts/cleanup.sh."; exit 1
fi

# ---------- Étape 1 : bucket S3 privé ----------
echo "[1/7] Création du bucket S3 privé..."
if [ "$REGION" = "us-east-1" ]; then
  aws s3api create-bucket --bucket "$BUCKET" >/dev/null
else
  aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" \
    --create-bucket-configuration LocationConstraint="$REGION" >/dev/null
fi
aws s3api put-public-access-block --bucket "$BUCKET" \
  --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

# ---------- Étape 2 : upload du contenu ----------
echo "[2/7] Upload des PDF et de index.html..."
aws s3 cp contenu/cours "s3://${BUCKET}/cours/" --recursive --content-type application/pdf >/dev/null
sed "s|__S3_DOMAIN__|${S3_DOMAIN}|g" contenu/index.html > "$BUILD_DIR/index.html"
aws s3 cp "$BUILD_DIR/index.html" "s3://${BUCKET}/index.html" --content-type "text/html; charset=utf-8" >/dev/null

# ---------- Étape 3 : OAC ----------
echo "[3/7] Création de l'Origin Access Control (OAC)..."
OAC_ID="$(aws cloudfront create-origin-access-control \
  --origin-access-control-config "Name=oac-${BUCKET},Description=OAC projet2,SigningProtocol=sigv4,SigningBehavior=always,OriginAccessControlOriginType=s3" \
  --query 'OriginAccessControl.Id' --output text | tr -d '\r')"
echo "      OAC_ID = $OAC_ID"

# ---------- Étape 4 : distribution CloudFront ----------
echo "[4/7] Création de la distribution CloudFront..."
cat > "$BUILD_DIR/dist-config.json" <<JSON
{
  "CallerReference": "projet2-$(date +%s)",
  "Comment": "Projet 2 - Bibliotheque de cours via CDN",
  "Enabled": true,
  "DefaultRootObject": "index.html",
  "PriceClass": "PriceClass_100",
  "Origins": {
    "Quantity": 1,
    "Items": [{
      "Id": "s3-origin",
      "DomainName": "${S3_DOMAIN}",
      "OriginAccessControlId": "${OAC_ID}",
      "S3OriginConfig": { "OriginAccessIdentity": "" }
    }]
  },
  "DefaultCacheBehavior": {
    "TargetOriginId": "s3-origin",
    "ViewerProtocolPolicy": "redirect-to-https",
    "CachePolicyId": "${CACHE_POLICY_ID}",
    "Compress": true,
    "AllowedMethods": { "Quantity": 2, "Items": ["GET", "HEAD"] }
  }
}
JSON
DIST_ID="$(aws cloudfront create-distribution --distribution-config "file://.build/dist-config.json" \
  --query 'Distribution.Id' --output text | tr -d '\r')"
DIST_DOMAIN="$(aws cloudfront get-distribution --id "$DIST_ID" \
  --query 'Distribution.DomainName' --output text | tr -d '\r')"
DIST_ARN="$(aws cloudfront get-distribution --id "$DIST_ID" \
  --query 'Distribution.ARN' --output text | tr -d '\r')"
echo "      DIST_ID = $DIST_ID | $DIST_DOMAIN"

# Sauvegarde immédiate de l'état (utile pour cleanup même en cas d'erreur plus loin)
cat > "$STATE_FILE" <<STATE
BUCKET=${BUCKET}
REGION=${REGION}
OAC_ID=${OAC_ID}
DIST_ID=${DIST_ID}
DIST_DOMAIN=${DIST_DOMAIN}
STATE

# ---------- Étape 5 : bucket policy ----------
echo "[5/7] Application de la bucket policy (accès réservé à CloudFront)..."
cat > "$BUILD_DIR/policy.json" <<JSON
{
  "Version": "2012-10-17",
  "Statement": [{
    "Sid": "AllowCloudFrontServicePrincipalReadOnly",
    "Effect": "Allow",
    "Principal": { "Service": "cloudfront.amazonaws.com" },
    "Action": "s3:GetObject",
    "Resource": "arn:aws:s3:::${BUCKET}/*",
    "Condition": { "StringEquals": { "AWS:SourceArn": "${DIST_ARN}" } }
  }]
}
JSON
aws s3api put-bucket-policy --bucket "$BUCKET" --policy "file://.build/policy.json"

# ---------- Étape 6 : attente ----------
echo "[6/7] Attente du déploiement CloudFront (5 à 15 minutes)..."
aws cloudfront wait distribution-deployed --id "$DIST_ID"

echo "[7/7] Terminé."
echo "URL du site : https://${DIST_DOMAIN}/"
echo "Lancez maintenant : bash scripts/test.sh"
