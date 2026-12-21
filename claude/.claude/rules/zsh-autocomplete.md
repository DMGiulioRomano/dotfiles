# zsh-autocomplete (rule)

## Quando si crea un Makefile

Ogni volta che crei o scrivi un `Makefile` in un repository che non ne aveva
uno, al termine chiedi all'utente:

> "Vuoi configurare la tab-completion zsh dinamica per questo Makefile?
> Creo `.zsh_completions/` nel repo: target e variabili make si completano
> con Tab appena entri nella cartella, grazie al loader dei dotfiles."

Se l'utente dice sì, usa la skill `zsh-autocomplete`.

Non chiedere se il repo ha già `.zsh_completions/`: significa che è già
configurato.
