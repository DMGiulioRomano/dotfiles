# Claude Code con modelli locali (Ollama, claude-code-router).
# Caricato da ~/.zshrc. Le funzioni non fanno niente finché non le lanci.

claude-gemma() {
  ANTHROPIC_BASE_URL="http://localhost:11434" \
  ANTHROPIC_AUTH_TOKEN="ollama" \
  ANTHROPIC_API_KEY="" \
  ANTHROPIC_MODEL="gemma4-128k" \
  claude "$@"
}

claude-qwen() {
  ANTHROPIC_BASE_URL="http://localhost:11434" \
  ANTHROPIC_AUTH_TOKEN="ollama" \
  ANTHROPIC_API_KEY="" \
  ANTHROPIC_MODEL="qwen3-coder-128k" \
  claude "$@"
}


claude-gemma12b() {
  ANTHROPIC_BASE_URL="http://localhost:11434" \
  ANTHROPIC_AUTH_TOKEN="ollama" \
  ANTHROPIC_API_KEY="" \
  ANTHROPIC_MODEL="gemma4-12b-128k" \
  claude "$@"
}

# Passa da claude-code-router invece che dall'endpoint Anthropic-compat di
# Ollama: la conversione dei tool_use/tool_result e' piu' affidabile. Modello e
# routing stanno in ~/.claude-code-router/config.json (default: glm47-48k-f16).
claude-glm() {
  ccr code "$@"
}

