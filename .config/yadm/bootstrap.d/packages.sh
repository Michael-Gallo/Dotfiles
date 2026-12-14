# shellcheck shell=bash
pacman_list_path=$XDG_CONFIG_HOME/yadm/pacman.txt
aur_list_path=$XDG_CONFIG_HOME/yadm/aur.txt

if [ ! -f "$pacman_list_path" ]; then
  echo "$pacman_list_path not found"
  exit 1
fi

if [ ! -f "$aur_list_path" ]; then
  echo "$aur_list_path not found"
  exit 1
fi

flatpak_list_path=$XDG_CONFIG_HOME/yadm/flatpaks.txt

if [ ! -f "$flatpak_list_path" ]; then
  echo "$flatpak_list_path not found"
  exit 1
fi

wallpaper_location=$pictures_dir/wallpapers
# Ensure that wallpaper is set
if [ ! -f "$wallpaper_location/wallpaper" ]; then
  echo "setting wallpaper"
  mkdir -p "$wallpaper_location"
  cp "$XDG_CONFIG_HOME/yadm/wallpaper.png" "$wallpaper_location/wallpaper"
fi

sudo pacman -S --noconfirm --needed git base-devel pacutils

install_paru(){
    tmpdir=$(mktemp -d)
    trap 'rm -rf "$tmpdir"' EXIT INT TERM
    git clone https://aur.archlinux.org/paru.git "$tmpdir/paru"
    cd "$tmpdir/paru"
    makepkg -si --noconfirm
}
# Install Paru
if ! command -v paru >/dev/null 2>&1; then
    echo "Installing Paru AUR helper"
    (install_paru)
fi

# Pacman's --noconfirm declines the jack2 removal prompt on a fresh CachyOS install.
if pacman -Qq jack2 >/dev/null 2>&1; then
    sudo pactrans --no-confirm --remove jack2 --install pipewire-jack
fi

pacman_packages=$(< "$pacman_list_path")
if [[ "$machine_class" != laptop ]]; then
  pacman_packages+=" $(< "$script_dir/pacman-desktop.txt")"
fi

echo "Updating the system and installing required pacman packages"
sudo pacman -Syu --noconfirm --needed $pacman_packages 2>&1 | sed '/warning:/Id'

echo "Updating installed AUR packages"
paru -Sua --noconfirm

echo "Installing needed AUR packages"
paru -S --noconfirm --needed --quiet $(< "$aur_list_path") 2>&1 | sed '/warning:/Id'

echo "Installing needed flatpaks"
flatpak install -y $(< "$flatpak_list_path") 2>&1 | sed '/warning:/Id'

# Override for Discord so link opening works
flatpak override --user com.discordapp.Discord \
  --talk-name=org.freedesktop.portal.Desktop \
  --talk-name=org.freedesktop.portal.Documents

# Sync AppImages (manifest: appimages.txt) and integrate with GearLever
if [ -f "$XDG_CONFIG_HOME/yadm/appimages.txt" ]; then
  "$HOME/.bin/appimage-sync.sh" || echo "AppImage sync failed; re-run ~/.bin/appimage-sync.sh later"
fi
