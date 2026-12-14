# shellcheck shell=bash
github_url="git@github.com:Michael-Gallo/Dotfiles.git"
current_origin_url=$(yadm remote get-url origin 2>/dev/null || true)

if [[ "$current_origin_url" != "$github_url" ]]; then
    # Probe the repository without prompting or changing branch tracking.
    if GIT_SSH_COMMAND='ssh -o BatchMode=yes -o ConnectTimeout=10' \
        yadm ls-remote "$github_url" HEAD >/dev/null; then
        if [[ -n "$current_origin_url" ]]; then
            yadm remote set-url origin "$github_url"
        else
            yadm remote add origin "$github_url"
        fi
    else
        echo "GitHub SSH access unavailable. Leaving origin unchanged and continuing." >&2
    fi
fi

if compgen -G '/sys/class/power_supply/BAT*' >/dev/null; then
    echo "Setting laptop class"
    yadm config local.class laptop

fi

hooks_dir="$HOME/.local/share/yadm/repo.git/hooks"
mkdir -p "$hooks_dir"
ln -sf "$XDG_CONFIG_HOME/yadm/hooks/pre-commit" "$hooks_dir/pre-commit"

yadm alt
# Needed for previews
mkdir -p $HOME/.cache/lf/thumbnail

echo "Installing fish plugins"
(
    # Fisher can delete or shorten the manifest when a plugin fails to install.
    manifest="$XDG_CONFIG_HOME/fish/fish_plugins"
    [[ -f "$manifest" ]] || { echo "Missing $manifest" >&2; exit 1; }
    backup=$(mktemp "$manifest.XXXXXXXX")
    cp -p "$manifest" "$backup"
    if ! fish -c 'fisher update' || ! cmp -s "$manifest" "$backup"; then
        mv -f "$backup" "$manifest"
        echo "Fish plugin setup incomplete. Restored $manifest." >&2
        exit 1
    fi
    rm -f "$backup"
)
fish "$HOME/.config/fish/fish_setup.fish"

# Check the account, since $SHELL can still reflect an earlier login.
login_user=$(id -un)
login_shell=$(getent passwd "$login_user" | cut -d: -f7)
if [[ ! "$login_shell" -ef /usr/bin/fish ]]; then
    echo "Setting Fish as the login shell for $login_user"
    sudo chsh -s /usr/bin/fish "$login_user"
fi
