# shellcheck shell=bash
# Configure Noctalia Greeter and greetd. Keep this safe to re-run.
greeter_user=greeter
greeter_setup=/usr/share/noctalia-greeter/setup_greeter_system.sh
if [[ ! -x "$greeter_setup" || ! -x /usr/bin/noctalia-greeter-session ]]; then
  echo "Noctalia Greeter is not installed; ensure noctalia-greeter is in pacman.txt." >&2
  exit 1
fi
if ! getent passwd "$greeter_user" >/dev/null; then
  echo "Missing greetd account: $greeter_user" >&2
  exit 1
fi

sudo env GREETER_USER="$greeter_user" "$greeter_setup"
greetd_config="$(cat <<'EOF'
[terminal]
vt = 1

[default_session]
command = "/usr/bin/noctalia-greeter-session"
user = "greeter"
EOF
)"
write_if_different "$greetd_config" /etc/greetd/config.toml

# PAM uses the login password to unlock the GNOME Keyring.
greetd_pam=/etc/pam.d/greetd
keyring_auth='auth optional pam_gnome_keyring.so'
keyring_session='session optional pam_gnome_keyring.so auto_start'
has_pam_entry() {
  sudo awk -v entry="$1" '{$1=$1; if ($0 == entry) found=1} END {exit !found}' "$greetd_pam"
}

if ! has_pam_entry "$keyring_auth" || ! has_pam_entry "$keyring_session"; then
  sudo cp -a "$greetd_pam" "$greetd_pam.bak.bootstrap.$(date +%Y%m%d-%H%M%S)"
fi
has_pam_entry "$keyring_auth" || printf '%s\n' "$keyring_auth" | sudo tee -a "$greetd_pam" >/dev/null
has_pam_entry "$keyring_session" || printf '%s\n' "$keyring_session" | sudo tee -a "$greetd_pam" >/dev/null

# Let systemd create or replace the display-manager.service alias for next boot.
sudo systemctl enable --force greetd.service

# Set the failed-login limit without replacing local policy or comments.
faillock_file=/etc/security/faillock.conf
deny_limit=10
if [[ -e "$faillock_file" ]]; then
  deny_key='^[[:blank:]]*deny[[:blank:]]*=[[:blank:]]*'
  entries=$(sudo sed -nE "/$deny_key/p" "$faillock_file")
  if [[ -z "$entries" ]]; then
    printf '\ndeny = %s\n' "$deny_limit" | sudo tee -a "$faillock_file" >/dev/null
  elif grep -Evq "${deny_key}${deny_limit}[[:blank:]]*(#.*)?$" <<< "$entries"; then
    sudo sed -Ei "s/(${deny_key})[^#[:space:]]*/\\1${deny_limit}/" "$faillock_file"
  fi
else
  write_if_different "deny = $deny_limit" "$faillock_file"
fi
