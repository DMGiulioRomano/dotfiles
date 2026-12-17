# Alias per gestire il servizio Ollama. Caricato da ~/.zshrc.

# Ollama gira da ~/Library/LaunchAgents/com.local.ollama.plist, non da brew
# services (la cui formula forza OLLAMA_KV_CACHE_TYPE=q8_0 e lo rimette a ogni
# restart, facendo crollare GLM-4.7 da ~21 a ~2,9 tok/s). Non usare
# `brew services start ollama`: si contenderebbe la porta 11434.
alias ollama-restart='launchctl kickstart -k gui/$(id -u)/com.local.ollama'
alias ollama-stop='launchctl bootout gui/$(id -u)/com.local.ollama'
alias ollama-start='launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.local.ollama.plist'
alias ollama-status='launchctl print gui/$(id -u)/com.local.ollama | grep -aE "state =|OLLAMA_"'
