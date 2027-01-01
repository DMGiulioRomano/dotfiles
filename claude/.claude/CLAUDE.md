# Istruzioni globali

Questo file fornisce il default su tutti i repository della macchina. Le
istruzioni di workflow modulari vivono in `~/.claude/rules/`. I file CLAUDE.md
non si sovrascrivono: vengono concatenati nel contesto, dal più generico
(globale) al più specifico (progetto). In caso di conflitto l'istruzione più
specifica tende a prevalere, ma non è garantito; per un override affidabile,
dichiararlo esplicitamente nel `./CLAUDE.md` di progetto.

Tieni questo file snello (sotto le ~200 righe): il sapere durevole e trasversale
va qui o nelle regole; le specificità di un repo vanno nel suo `./CLAUDE.md`.

## Skill on-demand

Le skill elencate nel tuo contesto sono solo un nucleo. Le altre stanno nel
vault `~/github/DMGiulioRomano/skills/` e non le vedi finché non le attivi.
Se un task sembra coperto da una skill che non hai (prosa italiana, scrittura
accademica, triage GitHub, refactoring, PRD, Obsidian, libri/ebook/manga per il
Kindle), leggi il catalogo
`~/github/DMGiulioRomano/skills/CATALOG.md`, proponi la skill pertinente e
attivala con `skills/link-skill.sh <nome>`: è invocabile subito, senza riavvio.
Consulta il catalogo quando serve a un **task**, non a ogni cambio di directory,
e non tenerlo in contesto.

## Lavori complessi

Quando chiedo di pianificare un lavoro non quotidiano (review sistematiche,
piani importanti, lavori profondi o su più sessioni), proponi in una riga la
skill `pianifica-lavoro` e aspetta il mio sì. Non proporla per modifiche
circoscritte o per attività che hanno già un metodo nel `CLAUDE.md` di progetto.

## Scelte sull'ambiente di Claude Code

Quando si decide come organizzare Claude Code o l'ambiente di lavoro (dove
mettere un'istruzione: CLAUDE.md, rules, skill, hook, memoria, settings,
plugin; creare o spostare una skill; cambiare cosa si carica e quando),
prima di proporre una soluzione:

1. Leggi la documentazione ufficiale **attuale** (agente `claude-code-guide`
   o code.claude.com), non andare a memoria: queste funzioni cambiano spesso.
2. Confronta le opzioni su: quando si caricano, quanto costano in contesto,
   se scattano davvero nel caso concreto (cartella di lavoro, file fuori dal
   progetto, modifiche via shell), se sono una garanzia o solo una richiesta.
3. Tieni conto di come è organizzato l'ambiente: tutto ciò che è sempre
   attivo (questo file, rules, hook, settings, statusline) sta nel pacchetto
   stow `claude/` di `~/github/DMGiulioRomano/dotfiles`, insieme agli script
   in `local-bin`; il repo `~/github/DMGiulioRomano/skills` contiene solo le
   skill (vault e core, vedi il suo README). La memoria non si sincronizza.
4. Presenta opzioni, pro e contro e una raccomandazione, citando le pagine
   consultate. Decidi con l'utente prima di modificare.

Non serve per modifiche minori: cambiare un'opzione o il testo di una skill
esistente.
