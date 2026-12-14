# shellcheck shell=bash
# Stop Zen reopening old windows after an unclean shutdown (crash recovery +
# window sync) and disable address autofill; prefs live in each profile's user.js.
"$HOME/.bin/zen-session-fix.sh" || echo "Zen session fix failed; re-run ~/.bin/zen-session-fix.sh after first Zen launch"

# Use Google's standalone SDK for components unavailable through pacman.
install_gcloud() {
    tmpdir=$(mktemp -d)
    trap 'rm -rf "$tmpdir"' EXIT INT TERM
    curl -fsSLO https://dl.google.com/dl/cloudsdk/channels/rapid/downloads/google-cloud-cli-linux-x86_64.tar.gz \
      --output-dir "$tmpdir"
    tar -xf "$tmpdir/google-cloud-cli-linux-x86_64.tar.gz" -C "$HOME"
    "$HOME/google-cloud-sdk/install.sh" --quiet --path-update false
    rm -f "$tmpdir/google-cloud-cli-linux-x86_64.tar.gz"
}

if [[ ! -x "$HOME/google-cloud-sdk/bin/gcloud" ]] && ! command -v gcloud >/dev/null 2>&1; then
    echo "gcloud CLI not found. Would you like to install it?"
    read -r -p "[y/N] " response || response=n
    case "$response" in
        [yY][eE][sS]|[yY])
            echo "Installing Google Cloud SDK"
            (install_gcloud)
            ;;
        *)
            echo "Skipping gcloud CLI installation"
            ;;
    esac
fi

echo "Restoring Neovim plugins from lazy-lock.json"
nvim --headless "+Lazy! restore" +qa

echo "Installing Mason tools (language servers, formatters)"
nvim --headless "+MasonToolsInstallSync" +qa

echo "Setting groups"

sudo usermod -a -G storage $USER
sudo usermod -a -G scanner $USER
sudo usermod -a -G docker $USER


git config --global pull.rebase true
git config --global rerere.enabled true
