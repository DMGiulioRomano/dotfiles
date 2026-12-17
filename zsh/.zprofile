# MacPorts, se installato.
if [ -d /opt/local/bin ]; then
    export PATH="/opt/local/bin:/opt/local/sbin:$PATH"
fi
# Homebrew, se presente: /opt/homebrew su Apple Silicon, /usr/local su Intel.
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [ -x "$_brew" ]; then
        eval "$("$_brew" shellenv)"
        break
    fi
done
unset _brew
# Header e librerie di Homebrew per compilare dai sorgenti (es. estensioni C di pip).
if [ -n "${HOMEBREW_PREFIX:-}" ]; then
    case ":${CPATH:-}:" in *":$HOMEBREW_PREFIX/include:"*) ;; *) export CPATH="$HOMEBREW_PREFIX/include${CPATH:+:$CPATH}";; esac
    case ":${LIBRARY_PATH:-}:" in *":$HOMEBREW_PREFIX/lib:"*) ;; *) export LIBRARY_PATH="$HOMEBREW_PREFIX/lib${LIBRARY_PATH:+:$LIBRARY_PATH}";; esac
fi
launchctl setenv WEZTERM_CONFIG_FILE "$HOME/.config/wezterm/wezterm.lua"
