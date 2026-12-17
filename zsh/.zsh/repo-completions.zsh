# Completamenti per repository, agnostici rispetto al progetto.
# Quando si cambia cartella, risale fino alla prima .zsh_completions/ e
# fa source dei suoi file _*. Un file che si chiama _make* diventa il
# completamento di make; fuori dal repo make torna al completamento di zsh.
# Va caricato dopo compinit.
_repo_completions_last=""
_repo_completions_chpwd() {
    local d=$PWD f
    while [[ $d != / && ! -d $d/.zsh_completions ]]; do d=${d:h}; done
    [[ -d $d/.zsh_completions ]] || d=""
    [[ $d == "$_repo_completions_last" ]] && return
    _repo_completions_last=$d
    if [[ -z $d ]]; then
        compdef _make make
        return
    fi
    for f in $d/.zsh_completions/_*(N); do
        source $f
        [[ ${f:t} == _make* ]] && compdef ${f:t} make
    done
}
autoload -Uz add-zsh-hook
add-zsh-hook chpwd _repo_completions_chpwd
_repo_completions_chpwd
