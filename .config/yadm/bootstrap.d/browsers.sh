# shellcheck shell=bash
# Force-install extensions from the Chrome Web Store in Chromium.
# Bitwarden: nngceckbapebfimnlniiiahkandclblb
# Migaku Early Access: dmeppfcidcpcocleneopiblmpnbokhep
chromium_policy_dir=/etc/chromium/policies/managed
sudo mkdir -p "$chromium_policy_dir"
write_if_different '{
  "ExtensionInstallForcelist": [
    "nngceckbapebfimnlniiiahkandclblb;https://clients2.google.com/service/update2/crx",
    "dmeppfcidcpcocleneopiblmpnbokhep;https://clients2.google.com/service/update2/crx"
  ]
}' "$chromium_policy_dir/extensions.json"

# Stop Chromium and Chrome from offering to save passwords, addresses, and cards.
# The Chrome Flatpak also reads host policies from /etc/opt/chrome/policies.
for policy_dir in "$chromium_policy_dir" /etc/opt/chrome/policies/managed; do
  sudo mkdir -p "$policy_dir"
  write_if_different '{
  "PasswordManagerEnabled": false,
  "AutofillAddressEnabled": false,
  "AutofillCreditCardEnabled": false
}' "$policy_dir/autofill.json"
done

# Force-install Bitwarden in Zen via Flatpak's per-user Firefox policy extension.
zen_policy_dir="$XDG_DATA_HOME/flatpak/extension/app.zen_browser.zen.systemconfig/x86_64/stable/policies"
mkdir -p "$zen_policy_dir"
cat > "$zen_policy_dir/policies.json" <<'EOF'
{
  "policies": {
    "ExtensionSettings": {
      "{446900e4-71c2-419f-a6a7-df9c091e268b}": {
        "installation_mode": "force_installed",
        "install_url": "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi"
      }
    }
  }
}
EOF
