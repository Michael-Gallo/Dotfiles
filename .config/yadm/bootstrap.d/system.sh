# shellcheck shell=bash
# Load sg module at boot (for scanners)
write_if_different "sg" /etc/modules-load.d/scanner.conf

# Disable the annoying pcspkr module/beep sound
write_if_different "blacklist pcspkr"  /etc/modprobe.d/nobeep.conf

# Silence Readline applications without replacing the system's key bindings.
if ! grep -qx 'set bell-style none' /etc/inputrc; then
  printf '\nset bell-style none\n' | sudo tee -a /etc/inputrc >/dev/null
fi
