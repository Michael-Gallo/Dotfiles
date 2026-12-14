#!/usr/bin/env bash
set -euo pipefail

# Bitwarden has a punycode issue that results in warnings that break jq
export NODE_NO_WARNINGS=1

RCLONE_DIR="$HOME/.config/rclone"
BW_ITEM_NAME="rclone-backblaze-secrets"

echo "Filling Rclone config"

mkdir -p "$RCLONE_DIR"
chmod 700 "$RCLONE_DIR"

status=$(bw status | jq -er .status)
if [[ "$status" == "unauthenticated" ]]; then
  echo "Logging into Bitwarden to fetch rclone secrets..."
  bw login
fi
# Keep the vault session local to the lookup. Never interpret notes as shell code.
fields=$(
  set -e
  BW_SESSION=$(bw unlock --raw)
  trap 'BW_SESSION="$BW_SESSION" bw lock >/dev/null' EXIT
  BW_SESSION="$BW_SESSION" bw get item "$BW_ITEM_NAME" | jq -ec '.fields // []'
)

# Create the replacement privately on the same filesystem for an atomic rename.
tmp=$(mktemp "$RCLONE_DIR/.rclone.conf.XXXXXXXX")
trap 'rm -f -- "$tmp"' EXIT
(
  for name in B2_ACCOUNT_ID B2_APPLICATION_KEY B2_CRYPT_PASSWORD B2_CRYPT_SALT; do
    value=$(jq -er --arg name "$name" '
      map(select(.name == $name))
      | select(length == 1)
      | .[0].value
      | strings
      | select(test("[^[:space:]]") and (test("[\r\n\u0000]") | not))
    ' <<< "$fields") || {
      echo "Expected one nonempty, single-line custom field named $name in $BW_ITEM_NAME" >&2
      exit 1
    }
    export "$name=$value"
  done
  envsubst < "$RCLONE_DIR/rclone.conf.template" > "$tmp"
)
unset fields
remotes=$(rclone --config "$tmp" listremotes)
for remote in backblaze: b2crypt:; do
  if ! grep -Fxq "$remote" <<< "$remotes"; then
    echo "Missing $remote in generated Rclone configuration" >&2
    exit 1
  fi
done
mv -T -- "$tmp" "$RCLONE_DIR/rclone.conf"
