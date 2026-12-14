#!/usr/bin/env bash
set -euo pipefail

# Bitwarden has a punycode issue that results in warnings that break jq
export NODE_NO_WARNINGS=1

RCLONE_DIR="$HOME/.config/rclone"
BW_ITEM_NAME="rclone-backblaze-secrets"

echo "Filling Rclone config"

mkdir -p "$RCLONE_DIR"
chmod 700 "$RCLONE_DIR"

if [[ "$(bw status | jq -r .status)" == "unauthenticated" ]]; then
  echo "Logging into Bitwarden to fetch rclone secrets..."
  bw login
fi
BW_SESSION=$(bw unlock --raw)
export BW_SESSION
trap 'bw lock' EXIT
echo "BitWarden Unlocked"
eval "$(bw get item $BW_ITEM_NAME | jq -r '.notes')"
echo "Item Retrieved"


for var in B2_ACCOUNT_ID B2_APPLICATION_KEY B2_CRYPT_PASSWORD B2_CRYPT_SALT; do
 if [[ -z "${!var:-}" ]]; then
   echo "Error: $var not set. Check Bitwarden item '$BW_ITEM_NAME'." >&2
   exit 1
 fi
 export "$var"
done


echo "generating config..."
# Create the replacement privately on the same filesystem for an atomic rename.
tmp=$(mktemp "$RCLONE_DIR/.rclone.conf.XXXXXXXX")
trap 'rm -f -- "$tmp"; bw lock' EXIT
envsubst < "$RCLONE_DIR/rclone.conf.template" > "$tmp"
remotes=$(rclone --config "$tmp" listremotes)
for remote in backblaze: b2crypt:; do
  if ! grep -Fxq "$remote" <<< "$remotes"; then
    echo "Missing $remote in generated Rclone configuration" >&2
    exit 1
  fi
done
mv -T -- "$tmp" "$RCLONE_DIR/rclone.conf"
