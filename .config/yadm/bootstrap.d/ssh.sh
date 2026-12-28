#!/bin/bash
# Keep this machine reachable by SSH from the home network. Safe to re-run,
# and works on its own: bash ~/.config/yadm/bootstrap.d/ssh.sh
set -euo pipefail

home_ipv4=192.168.1.0/24

fail() {
  echo "SSH SETUP FAILED: $1. This machine may not be reachable by SSH." >&2
  exit 1
}

if ! pacman -Qq openssh >/dev/null 2>&1; then
  sudo pacman -S --noconfirm --needed openssh || fail "could not install openssh"
fi

# ufw saves these rules even while it is off, and this never turns it on.
# The ISP can change the global IPv6 prefix, so don't match on it. Link-local
# addresses never change prefix and never leave the network. Refusing other IPv6
# connections, instead of dropping them, makes clients retry over IPv4 at once.
if command -v ufw >/dev/null 2>&1; then
  {
    sudo ufw prepend allow proto tcp from "$home_ipv4" to any port 22 &&
      sudo ufw prepend allow proto tcp from fe80::/10 to any port 22 &&
      sudo ufw reject proto tcp from ::/0 to any port 22
  } || fail "could not add ufw rules"
fi

sudo systemctl enable --now sshd.service || fail "could not enable sshd"
systemctl is-enabled --quiet sshd.service || fail "sshd will not start at boot"
systemctl is-active --quiet sshd.service || fail "sshd is not running"
ss -Hltn 'sport = :22' | awk '$4 !~ /^(127\.|\[::1\])/ {found=1} END {exit !found}' ||
  fail "nothing is listening on port 22"
echo "SSH ready: sshd is enabled, running and listening on port 22"
