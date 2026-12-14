bindkey -e
KEYTIMEOUT=1
HISTFILE="$ZDOTDIR/.zhistory"
HISTSIZE=1000000
SAVEHIST=$HISTSIZE
setopt correct auto_cd prompt_subst

autoload -Uz add-zsh-hook vcs_info
add-zsh-hook precmd vcs_info
zstyle ':vcs_info:git:*' formats       ' (%b%u%c) '
zstyle ':vcs_info:git:*' actionformats ' (%b|%a%u%c) '
PROMPT='%F{35}%n%f:%F{35}%~%f%F{135}${vcs_info_msg_0_}%f$ '

[[ -r "$ZDOTDIR/private_env" ]] && source "$ZDOTDIR/private_env"
if [[ -z $EDITOR ]]; then
  export EDITOR=${commands[nvim]:-vi}
fi
if (( $+commands[bat] && $+commands[col] )); then
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
fi

# Keep completion working even on a minimal install.
autoload -Uz compinit
compinit -d "$ZDOTDIR/.zcompdump"
zmodload zsh/complist
zstyle ':completion:*' menu select
_comp_options+=(globdots)

if (( $+commands[pyenv] )); then
  eval "$(pyenv init - zsh)"
fi
[[ -d "$HOME/.rvm/bin" ]] && path+=("$HOME/.rvm/bin")

# Prefer the bootstrap installation; also support the previous SDK location.
for sdk in "$HOME/google-cloud-sdk" "$HOME/.config/gcloud/components/google-cloud-sdk"; do
  [[ -r "$sdk/path.zsh.inc" ]] || continue
  source "$sdk/path.zsh.inc"
  [[ -r "$sdk/completion.zsh.inc" ]] && source "$sdk/completion.zsh.inc"
  break
done
unset sdk

[[ -r "$ZDOTDIR/aliases" ]] && source "$ZDOTDIR/aliases"
alias sudo='sudo '
alias orphans='sudo pacman -R $(pacman -Qdtq)'
bindkey "\e[1;3D" backward-word
bindkey "\e[1;3C" forward-word

if [[ -t 0 && -o zle ]] && (( $+commands[fzf] )); then
  (( $+commands[bat] )) && export FZF_DEFAULT_OPTS='--preview="bat --style=numbers --color=always {}"'
  if (( $+commands[rg] )); then
    export FZF_DEFAULT_COMMAND='rg --files --hidden --no-ignore-vcs'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  fi
  [[ -r /usr/share/fzf/completion.zsh ]] && source /usr/share/fzf/completion.zsh
  [[ -r /usr/share/fzf/key-bindings.zsh ]] && source /usr/share/fzf/key-bindings.zsh
fi

if [[ -r /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  ZSH_AUTOSUGGEST_USE_ASYNC=1
  ZSH_AUTOSUGGEST_HISTORY_IGNORE='kill*'
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
  bindkey '^K' autosuggest-accept
fi

# Highlighting must load after all other widgets.
if [[ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
