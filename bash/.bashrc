# ~/.bashrc — bash, al pari di ~/.zprofile + ~/.zshrc.

# PATH dei gestori di pacchetti. Sta prima del controllo qui sotto perché serve
# anche a 'bash -lc comando', e prima di .aliases, che cerca bat nel PATH.
#
# Una cartella già nel PATH va comunque spostata davanti: in una shell di login
# /etc/profile lancia path_helper, che mette quelle di sistema prima di quelle
# ereditate (per esempio aprendo bash da zsh).
_path_front() {
    [ -d "$1" ] || return 0
    local rest=":$PATH:"
    rest="${rest//:$1:/:}"
    rest="${rest#:}"
    rest="${rest%:}"
    export PATH="$1${rest:+:$rest}"
}

_path_front /opt/local/sbin
_path_front /opt/local/bin

# Homebrew, se presente: /opt/homebrew su Apple Silicon, /usr/local su Intel.
if [ -z "${HOMEBREW_PREFIX:-}" ]; then
    for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
        if [ -x "$_brew" ]; then
            eval "$("$_brew" shellenv)"
            break
        fi
    done
    unset _brew
fi
if [ -n "${HOMEBREW_PREFIX:-}" ]; then
    _path_front "$HOMEBREW_PREFIX/sbin"
    _path_front "$HOMEBREW_PREFIX/bin"
fi

# Se non interattivo, esci subito (evita effetti su script/cron).
case $- in
    *i*) ;;
    *) unset -f _path_front; return 0 ;;
esac

# Alias condivisi (repo dotfiles/shell/.aliases → ~/.aliases)
[ -f "$HOME/.aliases" ] && . "$HOME/.aliases"

_path_front "$HOME/.local/bin"

# Precedenza ai binari GNU di MacPorts e di Homebrew (ls, find, grep, sed, make…).
for _dir in /opt/local/libexec/gnubin \
    {/opt/homebrew,/usr/local}/opt/{coreutils,findutils,grep,gnu-sed,make}/libexec/gnubin; do
    _path_front "$_dir"
done
unset _dir
unset -f _path_front

# MANPATH per le man page utente.
if [ -d "$HOME/.local/share/man" ]; then
    case ":$MANPATH:" in
        *":$HOME/.local/share/man:"*) ;;
        *)
            if [ -z "${MANPATH:-}" ] && command -v manpath >/dev/null 2>&1; then
                export MANPATH="$HOME/.local/share/man:$(manpath)"
            else
                export MANPATH="$HOME/.local/share/man:${MANPATH:-}"
            fi
            ;;
    esac
fi

# Prompt uguale a quello predefinito di zsh: utente@host cartella $
PS1='\u@\h \W \$ '

# ** cerca a qualsiasi profondità, come in zsh (da bash 4).
if [ "${BASH_VERSINFO[0]}" -ge 4 ]; then
    shopt -s globstar
fi

# Completamento con Tab, l'equivalente di compinit in .zshrc.
# Il pacchetto bash-completion (in tools.txt) richiede bash 4 o superiore.
if [ "${BASH_VERSINFO[0]}" -ge 4 ]; then
    for _file in /opt/local/etc/profile.d/bash_completion.sh \
        /opt/homebrew/etc/profile.d/bash_completion.sh \
        /usr/local/etc/profile.d/bash_completion.sh \
        /etc/profile.d/bash_completion.sh; do
        if [ -r "$_file" ]; then
            # shellcheck disable=SC1090
            . "$_file"
            break
        fi
    done
    unset _file
fi

# Completamento di git, compresi gli alias di .aliases (zsh li risolve da solo).
if [ -r /Library/Developer/CommandLineTools/usr/share/git-core/git-completion.bash ]; then
    . /Library/Developer/CommandLineTools/usr/share/git-core/git-completion.bash
    __git_complete gs _git_status
    __git_complete ga _git_add
    __git_complete gc _git_commit
    __git_complete gp _git_push
    __git_complete gl _git_log
    __git_complete gd _git_diff
    __git_complete gb _git_branch
fi

# Tab come in zsh: il primo elenca le alternative, i successivi le scorrono.
if [ -t 0 ]; then
    bind 'set show-all-if-ambiguous on'
    bind 'set menu-complete-display-prefix on'
    bind 'TAB:menu-complete'
fi

# Forza Vim a usare un TERM compatibile per aggiornare il titolo
vim() {
    TERM=xterm-256color command vim "$@"
}
# Forza Neovim a usare un TERM compatibile per il titolo
nvim() {
    TERM=xterm-256color command nvim "$@"
}

# History
HISTCONTROL=ignoreboth
HISTSIZE=10000
HISTFILESIZE=20000
shopt -s histappend

# All'apertura del terminale entra nella sessione tmux predefinita,
# solo se non ha gia' un client collegato: le altre tab restano bash normali.
# Senza tmux installato si salta: list-clients fallirebbe con output vuoto
# e la condizione sui client risulterebbe vera.
if [ -z "$TMUX" ] && [ -t 0 ] && [ -t 1 ] && command -v tmux >/dev/null 2>&1 \
   && [ -x "$HOME/.local/bin/tmux-main" ] \
   && [ -z "$(tmux list-clients -t "=main" 2>/dev/null)" ]; then
    "$HOME/.local/bin/tmux-main"
fi
