#!/usr/bin/env bash
# Configuration commune. Modifiez REGION si besoin.
export MSYS_NO_PATHCONV=1          # évite la conversion de chemins par Git Bash (Windows)
export AWS_PAGER=""                # pas de pager interactif

REGION="eu-north-1"                 # Stockholm (Suède)
export AWS_DEFAULT_REGION="$REGION"

ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text | tr -d '\r')"
# Nom de bucket unique : préfixe + ID du compte AWS
BUCKET="cours-library-fsiz-${ACCOUNT_ID}"
S3_DOMAIN="${BUCKET}.s3.${REGION}.amazonaws.com"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="${ROOT_DIR}/.build"
STATE_FILE="${ROOT_DIR}/.state"
CACHE_POLICY_ID="658327ea-f89d-4fab-a63d-7e88639e58f6"   # Managed-CachingOptimized
