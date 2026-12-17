# Alias condivisi (repo dotfiles/shell/.aliases → ~/.aliases)
[ -f "$HOME/.aliases" ] && source "$HOME/.aliases"


case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin${PATH:+:$PATH}";;
esac

autoload -Uz compinit && compinit
# Includi i file nascosti (dotfile) nel completamento con Tab
_comp_options+=(globdots)

# direnv: variabili d'ambiente per repo (.envrc)
command -v direnv >/dev/null && eval "$(direnv hook zsh)"
# Completamenti per repo da .zsh_completions/ (vedi il file)
source "$HOME/.zsh/repo-completions.zsh"
# Claude Code con modelli locali e gestione del servizio Ollama
source "$HOME/.zsh/claude-locale.zsh"
source "$HOME/.zsh/ollama.zsh"

# Spazi -> _ nei nomi dei file della cartella corrente. Con -n mostra solo
# l'anteprima; zmv non sovrascrive file esistenti.
autoload -Uz zmv
rename_spaces() { zmv "$@" '(* *)' '${1// /_}' }

# Aggiunge le man page utente (~/.local/share/man) al MANPATH, se la
# directory esiste e non è già presente. Usa 'manpath' per non perdere
# i percorsi di sistema quando MANPATH non è ancora impostato.
if [ -d "$HOME/.local/share/man" ]; then
    case ":$MANPATH:" in
        *":$HOME/.local/share/man:"*) ;;  # già presente, non fare nulla
        *)
            if [ -z "${MANPATH:-}" ] && command -v manpath >/dev/null 2>&1; then
                export MANPATH="$HOME/.local/share/man:$(manpath)"
            else
                export MANPATH="$HOME/.local/share/man:${MANPATH:-}"
            fi
            ;;
    esac
fi

# 1. Configura il PATH per dare la precedenza ai binari Linux GNU di MacPorts
if [ -d "/opt/local/libexec/gnubin" ]; then
    # Carica ls, cp, mv, date, find, xargs ecc. in versione Linux
    export PATH="/opt/local/libexec/gnubin:$PATH"
fi
# Stessa cosa per Homebrew, dove ogni pacchetto GNU ha la sua cartella gnubin.
for _prefix in /opt/homebrew /usr/local; do
    for _pkg in coreutils findutils grep gnu-sed make; do
        if [ -d "$_prefix/opt/$_pkg/libexec/gnubin" ]; then
            export PATH="$_prefix/opt/$_pkg/libexec/gnubin:$PATH"
        fi
    done
done
unset _prefix _pkg
# Forza Vim a usare un TERM compatibile per aggiornare il titolo
vim() {
    TERM=xterm-256color command vim "$@"
}
# Forza Neovim a usare un TERM compatibile per il titolo
nvim() {
    TERM=xterm-256color command nvim "$@"
}
