#!/usr/bin/env bash
set -euo pipefail

sudo pacman -S --needed calibre rclone curl jq unzip

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

api="https://api.github.com/repos"

deacsm_url="$(
  curl -fsSL "$api/Leseratte10/acsm-calibre-plugin/releases/latest" |
    jq -r '
      .assets[]
      | select(.name | endswith(".zip") and (contains("migration") | not))
      | .browser_download_url
    ' | head -n1
)"
curl -fsSL "$deacsm_url" -o "$tmp/deacsm.zip"
calibre-customize -a "$tmp/deacsm.zip"

dedrm_url="$(
  curl -fsSL "$api/noDRM/DeDRM_tools/releases" |
    jq -r '
      [.[] | select(.tag_name != "autorelease")][0].assets[]
      | select(.name | endswith(".zip"))
      | .browser_download_url
    ' | head -n1
)"
curl -fsSL "$dedrm_url" -o "$tmp/dedrm_tools.zip"
unzip -qo "$tmp/dedrm_tools.zip" -d "$tmp/dedrm"
dedrm_plugin="$(find "$tmp/dedrm" -name 'DeDRM_plugin.zip' -print -quit)"
calibre-customize -a "$dedrm_plugin"
