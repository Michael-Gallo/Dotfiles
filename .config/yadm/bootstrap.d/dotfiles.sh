# shellcheck shell=bash
github_url="git@github.com:Michael-Gallo/Dotfiles.git"
remote_name="origin"
current_origin_url=$(yadm remote get-url "$remote_name" 2>/dev/null || echo "")

if [ "$current_origin_url" != "$github_url" ]; then
    if ls ~/.ssh/id_* >/dev/null 2>&1; then
        echo "Setting GitHub remote structure"
        yadm remote remove $remote_name 2>/dev/null || true
        yadm remote add $remote_name $github_url
        yadm fetch --all
        # Detached checkouts have no branch to track; keep bootstrap moving.
        if current_branch=$(yadm symbolic-ref --quiet --short HEAD); then
            yadm branch --set-upstream-to="$remote_name/$current_branch" "$current_branch"
        else
            echo "Detached HEAD; skipping upstream branch setup."
        fi
    else
        echo "No SSH key found; skipping GitHub remote setup. Generate/add a key, then re-run bootstrap."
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

# Have fish set universal variables
echo "Installing fish plugins"
# yadm used to track this fisher-owned file; a stale checkout blocks fisher. fisher update restores it.
rm -f ~/.config/fish/conf.d/fzf.fish
fish -c 'fisher update'
fish $HOME/.config/fish/fish_setup.fish
